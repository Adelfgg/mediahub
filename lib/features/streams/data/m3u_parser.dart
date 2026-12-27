import 'dart:convert';

import '../domain/stream_models.dart';

/// Robust pure-Dart M3U / M3U8 IPTV playlist parser designed to run inside `Isolate.run`
/// for smooth handling of 10,000+ channel playlists.
///
/// Supports:
/// - `#EXTM3U` header with `url-tvg` / `x-tvg-url`
/// - `#EXTINF` attributes (`tvg-id`, `tvg-name`, `tvg-logo`, `group-title`, quoted or unquoted)
/// - `#EXTGRP` group fallback
/// - `#EXTVLCOPT:http-user-agent=...` & `#EXTVLCOPT:http-referrer=...`
/// - Pipe-suffix headers (`http://host/live.ts|User-Agent=...&Referer=...`)
ParsedM3uPlaylist parseM3uContent(String raw) {
  final lines = const LineSplitter().convert(raw.replaceFirst('\uFEFF', ''));
  final channels = <ParsedM3uChannel>[];
  String? epgUrl;

  String? pendingTitle;
  String? pendingTvgId;
  String? pendingTvgName;
  String? pendingLogo;
  String pendingGroup = '';
  String? pendingUserAgent;
  String? pendingReferrer;

  void resetPending() {
    pendingTitle = null;
    pendingTvgId = null;
    pendingTvgName = null;
    pendingLogo = null;
    pendingGroup = '';
    pendingUserAgent = null;
    pendingReferrer = null;
  }

  for (final rawLine in lines) {
    final line = rawLine.trim();
    if (line.isEmpty) continue;

    if (line.startsWith('#EXTM3U')) {
      final attrs = _parseAttributes(line);
      epgUrl ??= attrs['x-tvg-url'] ?? attrs['url-tvg'];
      continue;
    }

    if (line.startsWith('#EXTINF:')) {
      resetPending();
      final attrs = _parseAttributes(line);
      pendingTvgId = _nullIfEmpty(attrs['tvg-id']);
      pendingTvgName = _nullIfEmpty(attrs['tvg-name']);
      pendingLogo = _nullIfEmpty(attrs['tvg-logo']);
      pendingGroup = (attrs['group-title'] ?? '').trim();

      final commaIdx = _findTitleComma(line);
      final title = commaIdx >= 0 ? line.substring(commaIdx + 1).trim() : '';
      pendingTitle = title.isNotEmpty ? title : (pendingTvgName ?? pendingTvgId ?? '');
      continue;
    }

    if (line.startsWith('#EXTGRP:')) {
      final grp = line.substring(8).trim();
      if (grp.isNotEmpty) pendingGroup = grp;
      continue;
    }

    if (line.startsWith('#EXTVLCOPT:')) {
      final opt = line.substring(11).trim();
      final lower = opt.toLowerCase();
      if (lower.startsWith('http-user-agent=')) {
        pendingUserAgent = _nullIfEmpty(opt.substring(16).trim());
      } else if (lower.startsWith('http-referrer=')) {
        pendingReferrer = _nullIfEmpty(opt.substring(14).trim());
      } else if (lower.startsWith('http-referer=')) {
        pendingReferrer = _nullIfEmpty(opt.substring(13).trim());
      }
      continue;
    }

    if (line.startsWith('#')) {
      // Skip other directives (#EXT-X-..., #KODIPROP, comments).
      continue;
    }

    // Stream URL line (may contain pipe-separated headers: url|User-Agent=...&Referer=...).
    var streamUrl = line;
    var ua = pendingUserAgent;
    var ref = pendingReferrer;

    final pipeIdx = line.indexOf('|');
    if (pipeIdx > 0) {
      streamUrl = line.substring(0, pipeIdx).trim();
      final headerPart = line.substring(pipeIdx + 1);
      for (final pair in headerPart.split('&')) {
        final eq = pair.indexOf('=');
        if (eq <= 0) continue;
        final key = pair.substring(0, eq).trim().toLowerCase();
        final value = Uri.decodeComponent(pair.substring(eq + 1).trim());
        if (key == 'user-agent' && value.isNotEmpty) ua = value;
        if ((key == 'referer' || key == 'referrer') && value.isNotEmpty) ref = value;
      }
    }

    if (!_looksLikeStreamUrl(streamUrl)) {
      resetPending();
      continue;
    }

    final displayName = (pendingTitle?.isNotEmpty == true)
        ? pendingTitle!
        : (pendingTvgName?.isNotEmpty == true ? pendingTvgName! : 'Channel ${channels.length + 1}');

    channels.add(
      ParsedM3uChannel(
        name: displayName,
        url: streamUrl,
        logo: pendingLogo,
        groupTitle: pendingGroup,
        tvgId: pendingTvgId,
        tvgName: pendingTvgName,
        userAgent: ua,
        referrer: ref,
        sortIndex: channels.length,
      ),
    );
    resetPending();
  }

  return ParsedM3uPlaylist(channels: channels, epgUrl: epgUrl);
}

final _attrRegex = RegExp(r'([a-zA-Z0-9_\-]+)\s*=\s*(?:"([^"]*)"|' "'" r"([^']*)'" r'|([^\s,]+))');

Map<String, String> _parseAttributes(String line) {
  final map = <String, String>{};
  for (final m in _attrRegex.allMatches(line)) {
    final key = m.group(1)?.toLowerCase();
    final val = m.group(2) ?? m.group(3) ?? m.group(4) ?? '';
    if (key != null && key.isNotEmpty) map[key] = val;
  }
  return map;
}

/// Finds the first comma that is NOT inside double or single quotes.
int _findTitleComma(String line) {
  var inDouble = false;
  var inSingle = false;
  for (var i = 0; i < line.length; i++) {
    final ch = line[i];
    if (ch == '"' && !inSingle) {
      inDouble = !inDouble;
    } else if (ch == "'" && !inDouble) {
      inSingle = !inSingle;
    } else if (ch == ',' && !inDouble && !inSingle) {
      return i;
    }
  }
  return -1;
}

bool _looksLikeStreamUrl(String url) {
  final lower = url.toLowerCase();
  return lower.startsWith('http://') ||
      lower.startsWith('https://') ||
      lower.startsWith('rtmp://') ||
      lower.startsWith('rtsp://') ||
      lower.startsWith('udp://') ||
      lower.startsWith('rtp://');
}

String? _nullIfEmpty(String? v) => (v == null || v.trim().isEmpty) ? null : v.trim();
