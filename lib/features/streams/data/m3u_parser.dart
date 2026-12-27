import 'dart:isolate';

import '../domain/stream_models.dart';

abstract final class M3uParser {
  static final _attrRegex = RegExp(
    r'''([a-zA-Z0-9_-]+)\s*=\s*(?:"([^"]*)"|'([^']*)')''',
  );

  /// Parses large M3U playlists (10,000+ channels) in a background isolate so the UI never drops frames.
  static Future<List<ParsedM3uChannel>> parseInIsolate(String rawContent) {
    return Isolate.run(() => parseSync(rawContent));
  }

  /// Finds the comma separating #EXTINF attributes from the channel display name,
  /// safely ignoring commas inside quoted attribute values.
  static int _findExtinfComma(String line) {
    var inDoubleQuote = false;
    var inSingleQuote = false;
    for (var i = 0; i < line.length; i++) {
      final ch = line.codeUnitAt(i);
      if (ch == 0x22 && !inSingleQuote) {
        inDoubleQuote = !inDoubleQuote;
      } else if (ch == 0x27 && !inDoubleQuote) {
        inSingleQuote = !inSingleQuote;
      } else if (ch == 0x2C && !inDoubleQuote && !inSingleQuote) {
        return i;
      }
    }
    return -1;
  }

  static List<ParsedM3uChannel> parseSync(String rawContent) {
    final cleaned = rawContent.startsWith('\uFEFF')
        ? rawContent.substring(1)
        : rawContent;
    final lines = cleaned.split(RegExp(r'\r?\n'));
    final channels = <ParsedM3uChannel>[];

    String? currentName;
    String? tvgId;
    String? tvgName;
    String? logoUrl;
    String groupTitle = 'Uncategorized';
    String? userAgent;
    String? referer;

    for (final rawLine in lines) {
      final line = rawLine.trim();
      if (line.isEmpty) continue;

      if (line.toUpperCase().startsWith('#EXTM3U')) {
        continue;
      }

      if (line.toUpperCase().startsWith('#EXTINF:')) {
        tvgId = null;
        tvgName = null;
        logoUrl = null;
        groupTitle = 'Uncategorized';
        userAgent = null;
        referer = null;

        final commaIdx = _findExtinfComma(line);
        final metaPart =
            commaIdx >= 0 ? line.substring(8, commaIdx) : line.substring(8);
        currentName = commaIdx >= 0 ? line.substring(commaIdx + 1).trim() : '';

        for (final match in _attrRegex.allMatches(metaPart)) {
          final key = match.group(1)!.toLowerCase();
          final value = (match.group(2) ?? match.group(3) ?? '').trim();
          if (value.isEmpty) continue;
          switch (key) {
            case 'tvg-id':
              tvgId = value;
            case 'tvg-name':
              tvgName = value;
            case 'tvg-logo':
              logoUrl = value;
            case 'group-title':
              groupTitle = value;
          }
        }
        if (currentName.isEmpty) {
          currentName = tvgName ?? 'Untitled Channel';
        }
        continue;
      }

      if (line.toUpperCase().startsWith('#EXTGRP:')) {
        final grp = line.substring('#EXTGRP:'.length).trim();
        if (grp.isNotEmpty) {
          groupTitle = grp;
        }
        continue;
      }

      if (line.toUpperCase().startsWith('#EXTVLCOPT:')) {
        final opt = line.substring('#EXTVLCOPT:'.length).trim();
        final lower = opt.toLowerCase();
        if (lower.startsWith('http-user-agent=')) {
          userAgent = opt.substring('http-user-agent='.length).trim();
        } else if (lower.startsWith('http-referrer=')) {
          referer = opt.substring('http-referrer='.length).trim();
        } else if (lower.startsWith('http-referer=')) {
          referer = opt.substring('http-referer='.length).trim();
        }
        continue;
      }

      if (line.startsWith('#')) {
        continue;
      }

      // Stream URL line (supports inline |User-Agent=...&Referer=... syntax)
      var url = line;
      if (url.contains('|')) {
        final split = url.split('|');
        url = split.first.trim();
        final pipeParams = split.sublist(1).join('|').split('&');
        for (final pair in pipeParams) {
          final eq = pair.indexOf('=');
          if (eq <= 0) continue;
          final k = pair.substring(0, eq).trim().toLowerCase();
          final rawV = pair.substring(eq + 1).trim();
          String decodedV;
          try {
            decodedV = Uri.decodeComponent(rawV);
          } catch (_) {
            decodedV = rawV;
          }
          if (k == 'user-agent') userAgent ??= decodedV;
          if (k == 'referer' || k == 'referrer') referer ??= decodedV;
        }
      }

      final lowerUrl = url.toLowerCase();
      if (lowerUrl.startsWith('http://') ||
          lowerUrl.startsWith('https://') ||
          lowerUrl.startsWith('rtmp://') ||
          lowerUrl.startsWith('rtsp://') ||
          lowerUrl.startsWith('mms://') ||
          lowerUrl.startsWith('udp://')) {
        channels.add(
          ParsedM3uChannel(
            name: (currentName != null && currentName.isNotEmpty)
                ? currentName
                : (tvgName ?? url),
            streamUrl: url,
            tvgId: tvgId,
            tvgName: tvgName,
            logoUrl: logoUrl,
            groupTitle: groupTitle,
            userAgent: userAgent,
            referer: referer,
          ),
        );
      }

      currentName = null;
      userAgent = null;
      referer = null;
    }

    return channels;
  }
}
