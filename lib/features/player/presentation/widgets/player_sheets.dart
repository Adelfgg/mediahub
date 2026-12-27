import 'package:flutter/material.dart';
import 'package:media_kit/media_kit.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/context_ext.dart';

enum VideoAspectMode { fit, cover, fill, ratio16x9, ratio4x3 }

void showAudioTracksSheet(BuildContext context, Player player) {
  final tracks = player.state.tracks.audio;
  final active = player.state.track.audio;
  showModalBottomSheet<void>(
    context: context,
    builder: (ctx) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            title: Text(ctx.l10n.audioTracks, style: const TextStyle(fontWeight: FontWeight.w700)),
          ),
          if (tracks.isEmpty)
            Padding(
              padding: const EdgeInsets.all(20),
              child: Text(ctx.l10n.noTracksAvailable),
            )
          else
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: [
                  for (final t in tracks)
                    ListTile(
                      title: Text(_trackLabel(t.title, t.language, t.id)),
                      trailing: t.id == active.id ? const Icon(Icons.check_rounded) : null,
                      onTap: () {
                        Navigator.pop(ctx);
                        player.setAudioTrack(t);
                      },
                    ),
                ],
              ),
            ),
        ],
      ),
    ),
  );
}

void showSubtitleTracksSheet(
  BuildContext context,
  Player player, {
  required VoidCallback onLoadExternal,
}) {
  final tracks = player.state.tracks.subtitle;
  final active = player.state.track.subtitle;
  showModalBottomSheet<void>(
    context: context,
    builder: (ctx) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            title: Text(ctx.l10n.subtitleTracks, style: const TextStyle(fontWeight: FontWeight.w700)),
          ),
          ListTile(
            leading: const Icon(Icons.subtitles_off_outlined),
            title: Text(ctx.l10n.subtitlesOff),
            trailing: active.id == 'no' ? const Icon(Icons.check_rounded) : null,
            onTap: () {
              Navigator.pop(ctx);
              player.setSubtitleTrack(SubtitleTrack.no());
            },
          ),
          ListTile(
            leading: const Icon(Icons.file_open_outlined),
            title: Text(ctx.l10n.loadExternalSubtitle),
            onTap: () {
              Navigator.pop(ctx);
              onLoadExternal();
            },
          ),
          if (tracks.isNotEmpty) const Divider(height: 1),
          Flexible(
            child: ListView(
              shrinkWrap: true,
              children: [
                for (final t in tracks.where((t) => t.id != 'no' && t.id != 'auto'))
                  ListTile(
                    title: Text(_trackLabel(t.title, t.language, t.id)),
                    trailing: t.id == active.id ? const Icon(Icons.check_rounded) : null,
                    onTap: () {
                      Navigator.pop(ctx);
                      player.setSubtitleTrack(t);
                    },
                  ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

void showSpeedSheet(
  BuildContext context,
  double current,
  ValueChanged<double> onSelect,
) {
  showModalBottomSheet<void>(
    context: context,
    builder: (ctx) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            title: Text(ctx.l10n.playbackSpeed, style: const TextStyle(fontWeight: FontWeight.w700)),
          ),
          Flexible(
            child: ListView(
              shrinkWrap: true,
              children: [
                for (final s in AppConstants.playbackSpeeds)
                  ListTile(
                    title: Text('${s}x'),
                    trailing: s == current ? const Icon(Icons.check_rounded) : null,
                    onTap: () {
                      Navigator.pop(ctx);
                      onSelect(s);
                    },
                  ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

void showAspectRatioSheet(
  BuildContext context,
  VideoAspectMode current,
  ValueChanged<VideoAspectMode> onSelect,
) {
  final l10n = context.l10n;
  final labels = {
    VideoAspectMode.fit: l10n.fitContain,
    VideoAspectMode.cover: l10n.fitCover,
    VideoAspectMode.fill: l10n.fitFill,
    VideoAspectMode.ratio16x9: '16:9',
    VideoAspectMode.ratio4x3: '4:3',
  };
  showModalBottomSheet<void>(
    context: context,
    builder: (ctx) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            title: Text(l10n.aspectRatio, style: const TextStyle(fontWeight: FontWeight.w700)),
          ),
          for (final entry in labels.entries)
            ListTile(
              title: Text(entry.value),
              trailing: entry.key == current ? const Icon(Icons.check_rounded) : null,
              onTap: () {
                Navigator.pop(ctx);
                onSelect(entry.key);
              },
            ),
        ],
      ),
    ),
  );
}

String _trackLabel(String? title, String? language, String id) {
  final parts = <String>[];
  if (title != null && title.isNotEmpty) parts.add(title);
  if (language != null && language.isNotEmpty) parts.add(language.toUpperCase());
  if (parts.isEmpty) return 'Track $id';
  return parts.join(' • ');
}
