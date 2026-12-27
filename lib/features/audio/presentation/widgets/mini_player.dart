import 'dart:io';

import 'package:audio_service/audio_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/utils/context_ext.dart';
import '../../data/audio_handler.dart';

/// Persistent mini-player bar shown directly above the bottom navigation.
class MiniPlayer extends ConsumerWidget {
  const MiniPlayer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final handler = ref.watch(audioHandlerProvider);

    return StreamBuilder<MediaItem?>(
      stream: handler.mediaItem,
      builder: (context, itemSnap) {
        final item = itemSnap.data;
        if (item == null) return const SizedBox.shrink();

        return StreamBuilder<PlaybackState>(
          stream: handler.playbackState,
          builder: (context, stateSnap) {
            final playing = stateSnap.data?.playing ?? false;
            final artFile = item.artUri?.isScheme('file') == true
                ? File(item.artUri!.toFilePath())
                : null;

            return Material(
              color: context.colors.surfaceContainerHighest,
              elevation: 4,
              child: InkWell(
                onTap: () => context.push(Routes.nowPlaying),
                child: SizedBox(
                  height: AppConstants.miniPlayerHeight,
                  child: Column(
                    children: [
                      StreamBuilder<Duration>(
                        stream: handler.player.positionStream,
                        builder: (_, posSnap) {
                          final pos = posSnap.data?.inMilliseconds ?? 0;
                          final dur = item.duration?.inMilliseconds ?? 0;
                          final progress = dur > 0 ? (pos / dur).clamp(0.0, 1.0) : 0.0;
                          return LinearProgressIndicator(
                            value: progress,
                            minHeight: 2.5,
                            backgroundColor: context.colors.surfaceContainerLow,
                          );
                        },
                      ),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Row(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: artFile != null && artFile.existsSync()
                                    ? Image.file(artFile, width: 42, height: 42, fit: BoxFit.cover)
                                    : Container(
                                        width: 42,
                                        height: 42,
                                        color: context.colors.primaryContainer,
                                        child: Icon(
                                          Icons.music_note_rounded,
                                          color: context.colors.onPrimaryContainer,
                                        ),
                                      ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.title,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: context.textTheme.bodyMedium?.copyWith(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    if (item.artist != null && item.artist!.isNotEmpty)
                                      Text(
                                        item.artist!,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: context.textTheme.bodySmall?.copyWith(
                                          color: context.colors.onSurfaceVariant,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              IconButton(
                                icon: Icon(
                                  playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
                                ),
                                onPressed: playing ? handler.pause : handler.play,
                              ),
                              IconButton(
                                icon: const Icon(Icons.skip_next_rounded),
                                onPressed: handler.skipToNext,
                              ),
                              IconButton(
                                icon: const Icon(Icons.close_rounded, size: 20),
                                onPressed: handler.stop,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
