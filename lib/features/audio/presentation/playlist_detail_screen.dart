import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/db/app_database.dart';
import '../../../core/router/app_router.dart';
import '../../../core/utils/context_ext.dart';
import '../../../core/utils/file_utils.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/state_views.dart';
import '../data/audio_handler.dart';
import '../data/audio_library_repository.dart';
import '../domain/audio_track.dart';
import 'audio_controller.dart';

class PlaylistDetailScreen extends ConsumerWidget {
  const PlaylistDetailScreen({super.key, required this.playlistId});
  final int playlistId;

  Future<List<AudioTrack>> _resolveTracks(WidgetRef ref, List<AudioPlaylistEntryRow> entries) async {
    final musicSongs = ref.read(musicLibraryControllerProvider).songs;
    final musicById = {for (final s in musicSongs) s.id: s};

    final tracks = <AudioTrack>[];
    for (final e in entries) {
      if (e.trackUri.startsWith('file:')) {
        final rel = e.trackUri.substring(5);
        final abs = FileUtils.resolve(rel);
        final exists = File(abs).existsSync();
        tracks.add(
          AudioTrack(
            id: e.trackUri,
            uri: Uri.file(abs).toString(),
            title: e.title,
            artist: e.artist,
            duration: Duration(milliseconds: e.durationMs),
            format: FileUtils.extensionOf(abs),
            source: AudioTrackSource.imported,
            isAvailable: exists,
            localPath: abs,
          ),
        );
      } else if (musicById.containsKey(e.trackUri)) {
        tracks.add(musicById[e.trackUri]!);
      }
    }
    return tracks;
  }

  void _showAddTracksSheet(BuildContext context, WidgetRef ref) {
    final local = ref.read(myAudioLibraryProvider).value ?? const [];
    final music = ref.read(musicLibraryControllerProvider).songs.where((s) => s.isAvailable).toList();
    final all = [...local, ...music];
    final repo = ref.read(audioLibraryRepositoryProvider);

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.7,
        maxChildSize: 0.95,
        builder: (_, ctrl) => Column(
          children: [
            ListTile(
              title: Text(ctx.l10n.addTracks, style: const TextStyle(fontWeight: FontWeight.w700)),
            ),
            const Divider(height: 1),
            Expanded(
              child: ListView.builder(
                controller: ctrl,
                itemCount: all.length,
                itemBuilder: (_, i) {
                  final t = all[i];
                  return ListTile(
                    leading: Icon(
                      t.source == AudioTrackSource.musicLibrary
                          ? Icons.album_rounded
                          : Icons.music_note_rounded,
                    ),
                    title: Text(t.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                    subtitle: Text(t.artist ?? t.format.toUpperCase()),
                    trailing: const Icon(Icons.add_rounded),
                    onTap: () async {
                      await repo.addTrackToPlaylist(playlistId, t);
                      if (ctx.mounted) ctx.showSnack(ctx.l10n.addedToQueue);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final playlists = ref.watch(userAudioPlaylistsProvider).value ?? const [];
    final playlist = playlists.where((p) => p.id == playlistId).firstOrNull;
    final entriesAsync = ref.watch(playlistEntriesProvider(playlistId));
    final repo = ref.read(audioLibraryRepositoryProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(playlist?.name ?? l10n.tabPlaylists),
        actions: [
          IconButton(
            tooltip: l10n.addTracks,
            icon: const Icon(Icons.add_rounded),
            onPressed: () => _showAddTracksSheet(context, ref),
          ),
        ],
      ),
      body: entriesAsync.when(
        loading: () => const LoadingView(),
        error: (e, _) => ErrorView(error: e),
        data: (entries) {
          if (entries.isEmpty) {
            return EmptyState(
              icon: Icons.queue_music_outlined,
              title: l10n.emptyPlaylist,
              actionLabel: l10n.addTracks,
              onAction: () => _showAddTracksSheet(context, ref),
            );
          }

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: () async {
                          final tracks = await _resolveTracks(ref, entries);
                          await ref.read(audioHandlerProvider).playQueue(tracks);
                          if (context.mounted) context.push(Routes.nowPlaying);
                        },
                        icon: const Icon(Icons.play_arrow_rounded),
                        label: Text(l10n.playAll),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton.tonalIcon(
                        onPressed: () async {
                          final tracks = await _resolveTracks(ref, entries);
                          await ref.read(audioHandlerProvider).playQueue(tracks, shuffle: true);
                          if (context.mounted) context.push(Routes.nowPlaying);
                        },
                        icon: const Icon(Icons.shuffle_rounded),
                        label: Text(l10n.shuffle),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ReorderableListView.builder(
                  itemCount: entries.length,
                  onReorder: (oldIdx, newIdx) async {
                    final list = List<AudioPlaylistEntryRow>.from(entries);
                    if (newIdx > oldIdx) newIdx--;
                    final item = list.removeAt(oldIdx);
                    list.insert(newIdx, item);
                    await repo.reorderPlaylistEntries(playlistId, list);
                  },
                  itemBuilder: (_, i) {
                    final e = entries[i];
                    return ListTile(
                      key: ValueKey(e.id),
                      leading: const Icon(Icons.drag_handle_rounded),
                      title: Text(e.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                      subtitle: Text(
                        [
                          if (e.artist != null) e.artist!,
                          if (e.durationMs > 0) Formatters.durationMs(e.durationMs),
                        ].join(' • '),
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.close_rounded, size: 18),
                        onPressed: () => repo.removePlaylistEntry(e.id),
                      ),
                      onTap: () async {
                        final tracks = await _resolveTracks(ref, entries);
                        await ref.read(audioHandlerProvider).playQueue(tracks, initialIndex: i);
                        if (context.mounted) context.push(Routes.nowPlaying);
                      },
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
