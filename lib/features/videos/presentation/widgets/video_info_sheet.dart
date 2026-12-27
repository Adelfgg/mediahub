import 'package:flutter/material.dart';

import '../../../../core/utils/context_ext.dart';
import '../../../../core/utils/formatters.dart';
import '../../domain/video_item.dart';

class VideoInfoSheet extends StatelessWidget {
  const VideoInfoSheet({
    super.key,
    required this.item,
    required this.onPlay,
    required this.onConvert,
    required this.onShare,
  });

  final VideoItem item;
  final VoidCallback onPlay;
  final VoidCallback onConvert;
  final VoidCallback onShare;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              item.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: context.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 16),
            _InfoRow(
              label: l10n.videoSource,
              value: item.isImported ? l10n.videoSourceImported : l10n.videoSourcePhotos,
            ),
            if (item.duration > Duration.zero)
              _InfoRow(label: l10n.videoDuration, value: Formatters.duration(item.duration)),
            if (item.resolutionLabel.isNotEmpty)
              _InfoRow(label: l10n.videoResolution, value: item.resolutionLabel),
            if (item.sizeBytes > 0)
              _InfoRow(label: l10n.videoSize, value: Formatters.bytes(item.sizeBytes)),
            _InfoRow(
              label: l10n.videoDate,
              value: Formatters.dateTime(item.createdAt, context.localeName),
            ),
            if (item.isInCloud != null)
              _InfoRow(
                label: l10n.videoAvailability,
                value: item.isInCloud! ? l10n.availableInCloud : l10n.availableLocally,
              ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      onPlay();
                    },
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: Text(l10n.play),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: FilledButton.tonalIcon(
                    onPressed: () {
                      Navigator.pop(context);
                      onConvert();
                    },
                    icon: const Icon(Icons.audiotrack_rounded),
                    label: Text(l10n.convertToAudio),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filledTonal(
                  tooltip: l10n.share,
                  onPressed: () {
                    Navigator.pop(context);
                    onShare();
                  },
                  icon: const Icon(Icons.share_rounded),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: context.textTheme.bodyMedium?.copyWith(color: context.colors.onSurfaceVariant),
          ),
          const SizedBox(width: 16),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: context.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
