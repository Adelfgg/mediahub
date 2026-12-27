import 'dart:io';

import 'package:audio_service/audio_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/utils/context_ext.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/haptics.dart';
import '../data/audio_handler.dart';
import '../domain/audio_track.dart';

class NowPlayingScreen extends ConsumerWidget {
  const NowPlayingScreen({super.key});

  void _showSpeedSheet(BuildContext context, MediaHubAudioHandler handler, double current) {
    const speeds = [0.5, 0.75, 1.0, 1.25, 1.5, 1.75, 2.0];
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: Text(ctx.l10n.playbackSpeed, style: const TextStyle(fontWeight: FontWeight.w700)),
            ),
            for (final s in speeds)
              ListTile(
                title: Text('${s}x'),
                trailing: s == current ? const Icon(Icons.check_rounded) : null,
                onTap: () {
                  Navigator.pop(ctx);
                  handler.setSpeed(s);
                },
              ),
          ],
        ),
      ),
    );
  }

  void _showSleepTimerSheet(BuildContext context, MediaHubAudioHandler handler) {
    final l10n = context.l10n;
    const presets = [5, 15, 30, 45, 60, 90];
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: Text(l10n.sleepTimer, style: const TextStyle(fontWeight: FontWeight.w700)),
            ),
            ListTile(
              leading: const Icon(Icons.timer_off_outlined),
              title: Text(l10n.sleepTimerOff),
              onTap: () {
                Navigator.pop(ctx);
                handler.cancelSleepTimer();
              },
            ),
            for (final min in presets)
              ListTile(
                leading: const Icon(Icons.bedtime_outlined),
                title: Text(l10n.sleepTimerMinutes(min)),
                onTap: () {
                  Navigator.pop(ctx);
                  handler.setSleepTimer(Duration(minutes: min));
                },
              ),
            ListTile(
              leading: const Icon(Icons.skip_next_rounded),
              title: Text(l10n.sleepTimerEndOfTrack),
              onTap: () {
                Navigator.pop(ctx);
                handler.setSleepEndOfTrack();
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showQueueSheet(BuildContext context, MediaHubAudioHandler handler) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.65,
        maxChildSize: 0.92,
        builder: (_, scrollCtrl) => StreamBuilder<List<AudioTrack>>(
          initialData: handler.currentTracks,
          stream: handler.tracksStream,
          builder: (_, snap) {
            final tracks = snap.data ?? const [];
            final activeId = handler.mediaItem.value?.id;
            return Column(
              children: [
                ListTile(
                  title: Text(ctx.l10n.queue, style: const TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text(ctx.l10n.tracksCount(tracks.length)),
                ),
                const Divider(height: 1),
                Expanded(
                  child: ReorderableListView.builder(
                    scrollController: scrollCtrl,
                    itemCount: tracks.length,
                    onReorder: handler.reorderQueue,
                    itemBuilder: (_, i) {
                      final t = tracks[i];
                      final isCurrent = t.id == activeId;
                      return ListTile(
                        key: ValueKey('${t.id}_$i'),
                        leading: Icon(
                          isCurrent ? Icons.equalizer_rounded : Icons.drag_handle_rounded,
                          color: isCurrent ? ctx.colors.primary : null,
                        ),
                        title: Text(
                          t.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontWeight: isCurrent ? FontWeight.w700 : FontWeight.w400,
                            color: isCurrent ? ctx.colors.primary : null,
                          ),
                        ),
                        subtitle: t.artist != null ? Text(t.artist!, maxLines: 1) : null,
                        trailing: IconButton(
                          icon: const Icon(Icons.close_rounded, size: 18),
                          onPressed: () => handler.removeQueueItemAtIndex(i),
                        ),
                        onTap: () => handler.skipToQueueItem(i),
                      );
                    },
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final handler = ref.watch(audioHandlerProvider);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 30),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(l10n.nowPlaying),
        centerTitle: true,
        actions: [
          StreamBuilder<MediaItem?>(
            stream: handler.mediaItem,
            builder: (_, snap) {
              final localPath = snap.data?.extras?['localPath'] as String?;
              if (localPath == null || !File(localPath).existsSync()) {
                return const SizedBox.shrink();
              }
              return IconButton(
                icon: const Icon(Icons.share_rounded),
                onPressed: () => SharePlus.instance.share(
                  ShareParams(files: [XFile(localPath)], subject: snap.data?.title),
                ),
              );
            },
          ),
        ],
      ),
      body: StreamBuilder<MediaItem?>(
        stream: handler.mediaItem,
        builder: (context, itemSnap) {
          final item = itemSnap.data;
          if (item == null) {
            return Center(child: Text(l10n.noAudioTitle));
          }
          final artFile = item.artUri?.isScheme('file') == true
              ? File(item.artUri!.toFilePath())
              : null;

          return StreamBuilder<PlaybackState>(
            stream: handler.playbackState,
            builder: (context, stateSnap) {
              final pb = stateSnap.data;
              final playing = pb?.playing ?? false;
              final speed = pb?.speed ?? 1.0;
              final shuffled = pb?.shuffleMode == AudioServiceShuffleMode.all;
              final repeatMode = pb?.repeatMode ?? AudioServiceRepeatMode.none;

              return SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    children: [
                      const Spacer(),
                      AspectRatio(
                        aspectRatio: 1,
                        child: Container(
                          constraints: const BoxConstraints(maxHeight: 320),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(28),
                            color: context.colors.primaryContainer.withValues(alpha: 0.5),
                            boxShadow: [
                              BoxShadow(
                                color: context.colors.primary.withValues(alpha: 0.2),
                                blurRadius: 32,
                                offset: const Offset(0, 14),
                              ),
                            ],
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: artFile != null && artFile.existsSync()
                              ? Image.file(artFile, fit: BoxFit.cover)
                              : Icon(
                                  Icons.music_note_rounded,
                                  size: 96,
                                  color: context.colors.primary,
                                ),
                        ),
                      ),
                      const Spacer(),
                      Text(
                        item.title,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: context.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        [item.artist, item.album]
                            .whereType<String>()
                            .where((s) => s.isNotEmpty)
                            .join(' • '),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.textTheme.bodyMedium?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Scrubber
                      StreamBuilder<Duration>(
                        stream: handler.player.positionStream,
                        builder: (_, posSnap) {
                          final pos = posSnap.data ?? Duration.zero;
                          final dur = item.duration ?? handler.player.duration ?? Duration.zero;
                          final maxMs = dur.inMilliseconds.toDouble();
                          final valMs = pos.inMilliseconds.toDouble().clamp(0.0, maxMs > 0 ? maxMs : 1.0);
                          return Column(
                            children: [
                              Slider(
                                min: 0,
                                max: maxMs > 0 ? maxMs : 1,
                                value: maxMs > 0 ? valMs : 0,
                                onChanged: maxMs > 0
                                    ? (v) => handler.seek(Duration(milliseconds: v.round()))
                                    : null,
                              ),
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 6),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(Formatters.duration(pos), style: context.textTheme.labelSmall),
                                    Text(Formatters.duration(dur), style: context.textTheme.labelSmall),
                                  ],
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                      const SizedBox(height: 16),

                      // Main transport controls
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          IconButton(
                            icon: Icon(
                              Icons.shuffle_rounded,
                              color: shuffled ? context.colors.primary : context.colors.onSurfaceVariant,
                            ),
                            onPressed: () {
                              Haptics.selection();
                              handler.setShuffleMode(
                                shuffled ? AudioServiceShuffleMode.none : AudioServiceShuffleMode.all,
                              );
                            },
                          ),
                          IconButton.filledTonal(
                            iconSize: 32,
                            icon: const Icon(Icons.skip_previous_rounded),
                            onPressed: handler.skipToPrevious,
                          ),
                          IconButton.filled(
                            iconSize: 44,
                            padding: const EdgeInsets.all(16),
                            icon: Icon(playing ? Icons.pause_rounded : Icons.play_arrow_rounded),
                            onPressed: () {
                              Haptics.light();
                              playing ? handler.pause() : handler.play();
                            },
                          ),
                          IconButton.filledTonal(
                            iconSize: 32,
                            icon: const Icon(Icons.skip_next_rounded),
                            onPressed: handler.skipToNext,
                          ),
                          IconButton(
                            icon: Icon(
                              repeatMode == AudioServiceRepeatMode.one
                                  ? Icons.repeat_one_rounded
                                  : Icons.repeat_rounded,
                              color: repeatMode != AudioServiceRepeatMode.none
                                  ? context.colors.primary
                                  : context.colors.onSurfaceVariant,
                            ),
                            onPressed: () {
                              Haptics.selection();
                              final next = switch (repeatMode) {
                                AudioServiceRepeatMode.none => AudioServiceRepeatMode.all,
                                AudioServiceRepeatMode.all => AudioServiceRepeatMode.one,
                                AudioServiceRepeatMode.one ||
                                AudioServiceRepeatMode.group =>
                                  AudioServiceRepeatMode.none,
                              };
                              handler.setRepeatMode(next);
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),

                      // Secondary controls: Speed, Sleep Timer, Queue
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          TextButton.icon(
                            onPressed: () => _showSpeedSheet(context, handler, speed),
                            icon: const Icon(Icons.speed_rounded, size: 18),
                            label: Text('${speed}x'),
                          ),
                          StreamBuilder<Duration?>(
                            stream: handler.sleepRemainingStream,
                            initialData: handler.sleepRemaining,
                            builder: (_, remSnap) {
                              final rem = remSnap.data;
                              final active = rem != null || handler.isSleepEndOfTrack;
                              final label = rem != null
                                  ? Formatters.duration(rem)
                                  : (handler.isSleepEndOfTrack
                                      ? l10n.sleepTimerEndOfTrack
                                      : l10n.sleepTimer);
                              return TextButton.icon(
                                onPressed: () => _showSleepTimerSheet(context, handler),
                                icon: Icon(
                                  Icons.bedtime_outlined,
                                  size: 18,
                                  color: active ? context.colors.primary : null,
                                ),
                                label: Text(
                                  label,
                                  style: TextStyle(color: active ? context.colors.primary : null),
                                ),
                              );
                            },
                          ),
                          TextButton.icon(
                            onPressed: () => _showQueueSheet(context, handler),
                            icon: const Icon(Icons.queue_music_rounded, size: 18),
                            label: Text(l10n.queue),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
