import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/providers/core_providers.dart';
import '../../../core/router/app_router.dart';
import '../../../core/utils/context_ext.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/haptics.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/permission_explainer.dart';
import '../../../core/widgets/state_views.dart';
import '../data/audio_handler.dart';
import '../data/audio_library_repository.dart';
import '../data/music_library_service.dart';
import '../domain/audio_sort.dart';
import '../domain/audio_track.dart';
import 'audio_controller.dart';

class AudioScreen extends ConsumerStatefulWidget {
  const AudioScreen({super.key});

  @override
  ConsumerState<AudioScreen> createState() => _AudioScreenState();
}

class _AudioScreenState extends ConsumerState<AudioScreen> with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final _searchController = TextEditingController();
  bool _searching = false;
  String _searchQuery = '';
  AudioSortOption _sort = const AudioSortOption();
  AudioTrackSource? _sourceFilter;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _importAudio() async {
    final l10n = context.l10n;
    try {
      final count = await ref.read(audioLibraryRepositoryProvider).pickAndImport();
      if (mounted && count > 0) context.showSnack(l10n.importedAudioCount(count));
    } catch (_) {
      if (mounted) context.showSnack(l10n.importFailed);
    }
  }

  Future<void> _createPlaylist() async {
    final l10n = context.l10n;
    final ctrl = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.newPlaylist),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          decoration: InputDecoration(labelText: l10n.playlistName),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l10n.cancel)),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, ctrl.text.trim()),
            child: Text(l10n.save),
          ),
        ],
      ),
    );
    ctrl.dispose();
    if (name != null && name.isNotEmpty) {
      await ref.read(audioLibraryRepositoryProvider).createPlaylist(name);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(
        title: _searching
            ? TextField(
                controller: _searchController,
                autofocus: true,
                decoration: InputDecoration(
                  hintText: l10n.search,
                  border: InputBorder.none,
                  filled: false,
                ),
                onChanged: (v) => setState(() => _searchQuery = v),
              )
            : Text(l10n.navAudio),
        actions: [
          IconButton(
            tooltip: l10n.search,
            icon: Icon(_searching ? Icons.close_rounded : Icons.search_rounded),
            onPressed: () {
              setState(() {
                _searching = !_searching;
                if (!_searching) {
                  _searchController.clear();
                  _searchQuery = '';
                }
              });
            },
          ),
          PopupMenuButton<AudioSortField>(
            icon: const Icon(Icons.sort_rounded),
            onSelected: (field) {
              setState(() {
                _sort = _sort.field == field
                    ? _sort.copyWith(ascending: !_sort.ascending)
                    : AudioSortOption(field: field, ascending: field == AudioSortField.title);
              });
            },
            itemBuilder: (_) => [
              PopupMenuItem(value: AudioSortField.date, child: Text(l10n.sortDate)),
              PopupMenuItem(value: AudioSortField.title, child: Text(l10n.sortName)),
              PopupMenuItem(value: AudioSortField.duration, child: Text(l10n.sortDuration)),
              PopupMenuItem(value: AudioSortField.size, child: Text(l10n.sortSize)),
            ],
          ),
          IconButton(
            tooltip: l10n.importFromFiles,
            icon: const Icon(Icons.audio_file_outlined),
            onPressed: _importAudio,
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            Tab(text: l10n.tabMyAudio),
            Tab(text: l10n.tabMusicLibrary),
            Tab(text: l10n.tabPlaylists),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _MyAudioTab(
            searchQuery: _searchQuery,
            sort: _sort,
            sourceFilter: _sourceFilter,
            onFilterChanged: (f) => setState(() => _sourceFilter = f),
            onImport: _importAudio,
          ),
          _MusicLibraryTab(searchQuery: _searchQuery),
          _PlaylistsTab(onCreate: _createPlaylist),
        ],
      ),
    );
  }
}

class _MyAudioTab extends ConsumerWidget {
  const _MyAudioTab({
    required this.searchQuery,
    required this.sort,
    required this.sourceFilter,
    required this.onFilterChanged,
    required this.onImport,
  });

  final String searchQuery;
  final AudioSortOption sort;
  final AudioTrackSource? sourceFilter;
  final ValueChanged<AudioTrackSource?> onFilterChanged;
  final VoidCallback onImport;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final asyncTracks = ref.watch(myAudioLibraryProvider);

    return asyncTracks.when(
      loading: () => const LoadingView(),
      error: (e, _) => ErrorView(error: e, onRetry: () => ref.invalidate(myAudioLibraryProvider)),
      data: (tracks) {
        final q = searchQuery.trim().toLowerCase();
        final filtered = tracks.where((t) {
          if (sourceFilter != null && t.source != sourceFilter) return false;
          if (q.isEmpty) return true;
          return t.title.toLowerCase().contains(q) ||
              (t.artist?.toLowerCase().contains(q) ?? false);
        }).toList();

        filtered.sort((a, b) {
          final cmp = switch (sort.field) {
            AudioSortField.date => (a.addedAt ?? DateTime(0)).compareTo(b.addedAt ?? DateTime(0)),
            AudioSortField.title => a.title.toLowerCase().compareTo(b.title.toLowerCase()),
            AudioSortField.duration => a.duration.compareTo(b.duration),
            AudioSortField.size => a.sizeBytes.compareTo(b.sizeBytes),
          };
          return sort.ascending ? cmp : -cmp;
        });

        return RefreshIndicator(
          onRefresh: () => ref.read(audioLibraryRepositoryProvider).syncFromDisk(),
          child: Column(
            children: [
              SizedBox(
                height: 48,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  children: [
                    ChoiceChip(
                      label: Text(l10n.all),
                      selected: sourceFilter == null,
                      onSelected: (_) => onFilterChanged(null),
                    ),
                    const SizedBox(width: 8),
                    ChoiceChip(
                      label: Text(l10n.sourceConverted),
                      selected: sourceFilter == AudioTrackSource.converted,
                      onSelected: (_) => onFilterChanged(AudioTrackSource.converted),
                    ),
                    const SizedBox(width: 8),
                    ChoiceChip(
                      label: Text(l10n.sourceImported),
                      selected: sourceFilter == AudioTrackSource.imported,
                      onSelected: (_) => onFilterChanged(AudioTrackSource.imported),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: filtered.isEmpty
                    ? EmptyState(
                        icon: Icons.library_music_outlined,
                        title: l10n.noAudioTitle,
                        message: l10n.noAudioMessage,
                        actionLabel: l10n.importFromFiles,
                        onAction: onImport,
                      )
                    : ListView.builder(
                        itemCount: filtered.length,
                        itemBuilder: (_, i) {
                          final track = filtered[i];
                          return ListTile(
                            leading: CircleAvatar(
                              backgroundColor: context.colors.primaryContainer,
                              child: Icon(
                                track.source == AudioTrackSource.converted
                                    ? Icons.transform_rounded
                                    : Icons.music_note_rounded,
                                color: context.colors.onPrimaryContainer,
                              ),
                            ),
                            title: Text(track.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                            subtitle: Text(
                              [
                                track.format.toUpperCase(),
                                if (track.sizeBytes > 0) Formatters.bytes(track.sizeBytes),
                                if (track.duration > Duration.zero) Formatters.duration(track.duration),
                              ].join(' • '),
                            ),
                            onTap: () async {
                              await ref
                                  .read(audioHandlerProvider)
                                  .playQueue(filtered, initialIndex: i);
                              if (context.mounted) context.push(Routes.nowPlaying);
                            },
                            trailing: IconButton(
                              icon: const Icon(Icons.more_vert_rounded),
                              onPressed: () => _showTrackMenu(context, ref, track),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _showTrackMenu(BuildContext context, WidgetRef ref, AudioTrack track) async {
    final l10n = context.l10n;
    final repo = ref.read(audioLibraryRepositoryProvider);
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: Text(track.title, maxLines: 1, overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w700)),
            ),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.playlist_play_rounded),
              title: Text(l10n.playNext),
              onTap: () async {
                Navigator.pop(ctx);
                await ref.read(audioHandlerProvider).enqueueNext(track);
                if (context.mounted) context.showSnack(l10n.addedToQueue);
              },
            ),
            ListTile(
              leading: const Icon(Icons.playlist_add_rounded),
              title: Text(l10n.addToPlaylist),
              onTap: () {
                Navigator.pop(ctx);
                _pickPlaylistAndAdd(context, ref, track);
              },
            ),
            ListTile(
              leading: const Icon(Icons.drive_file_rename_outline_rounded),
              title: Text(l10n.rename),
              onTap: () async {
                Navigator.pop(ctx);
                final c = TextEditingController(text: track.title);
                final name = await showDialog<String>(
                  context: context,
                  builder: (d) => AlertDialog(
                    title: Text(l10n.renameTitle),
                    content: TextField(controller: c, autofocus: true,
                        decoration: InputDecoration(labelText: l10n.newName)),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(d), child: Text(l10n.cancel)),
                      FilledButton(onPressed: () => Navigator.pop(d, c.text.trim()), child: Text(l10n.save)),
                    ],
                  ),
                );
                c.dispose();
                if (name != null && name.isNotEmpty) {
                  await repo.renameTrack(track, name);
                }
              },
            ),
            ListTile(
              leading: const Icon(Icons.share_rounded),
              title: Text(l10n.share),
              onTap: () {
                Navigator.pop(ctx);
                repo.shareTrack(track);
              },
            ),
            ListTile(
              leading: Icon(Icons.delete_outline_rounded, color: ctx.colors.error),
              title: Text(l10n.delete, style: TextStyle(color: ctx.colors.error)),
              onTap: () async {
                Navigator.pop(ctx);
                final ok = await showDialog<bool>(
                  context: context,
                  builder: (d) => AlertDialog(
                    title: Text(l10n.confirmDeleteTitle),
                    content: Text(l10n.confirmDeleteBody(track.title)),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(d, false), child: Text(l10n.cancel)),
                      FilledButton(onPressed: () => Navigator.pop(d, true), child: Text(l10n.delete)),
                    ],
                  ),
                );
                if (ok == true) await repo.deleteTrack(track);
              },
            ),
          ],
        ),
      ),
    );
  }
}

Future<void> _pickPlaylistAndAdd(BuildContext context, WidgetRef ref, AudioTrack track) async {
  final l10n = context.l10n;
  final playlists = ref.read(userAudioPlaylistsProvider).value ?? const [];
  if (playlists.isEmpty) {
    final c = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (d) => AlertDialog(
        title: Text(l10n.newPlaylist),
        content: TextField(controller: c, autofocus: true, decoration: InputDecoration(labelText: l10n.playlistName)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(d), child: Text(l10n.cancel)),
          FilledButton(onPressed: () => Navigator.pop(d, c.text.trim()), child: Text(l10n.save)),
        ],
      ),
    );
    c.dispose();
    if (name != null && name.isNotEmpty) {
      final id = await ref.read(audioLibraryRepositoryProvider).createPlaylist(name);
      await ref.read(audioLibraryRepositoryProvider).addTrackToPlaylist(id, track);
      if (context.mounted) context.showSnack(l10n.addedToPlaylist(name));
    }
    return;
  }
  showModalBottomSheet<void>(
    context: context,
    builder: (ctx) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(title: Text(l10n.addToPlaylist, style: const TextStyle(fontWeight: FontWeight.w700))),
          for (final pl in playlists)
            ListTile(
              leading: const Icon(Icons.queue_music_rounded),
              title: Text(pl.name),
              onTap: () async {
                Navigator.pop(ctx);
                await ref.read(audioLibraryRepositoryProvider).addTrackToPlaylist(pl.id, track);
                if (context.mounted) context.showSnack(l10n.addedToPlaylist(pl.name));
              },
            ),
        ],
      ),
    ),
  );
}

class _MusicLibraryTab extends ConsumerStatefulWidget {
  const _MusicLibraryTab({required this.searchQuery});
  final String searchQuery;

  @override
  ConsumerState<_MusicLibraryTab> createState() => _MusicLibraryTabState();
}

class _MusicLibraryTabState extends ConsumerState<_MusicLibraryTab> {
  int _section = 0; // 0: Songs, 1: Albums, 2: Artists, 3: Playlists

  Future<void> _openGroup({
    required String title,
    String? albumId,
    String? artistId,
    String? playlistId,
  }) async {
    final songs = await ref.read(musicLibraryServiceProvider).getSongs(
          albumId: albumId,
          artistId: artistId,
          playlistId: playlistId,
        );
    if (!mounted) return;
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
              title: Text(title, style: ctx.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
              trailing: FilledButton.tonalIcon(
                onPressed: songs.any((s) => s.isAvailable)
                    ? () async {
                        Navigator.pop(ctx);
                        await ref.read(audioHandlerProvider).playQueue(songs);
                        if (mounted) context.push(Routes.nowPlaying);
                      }
                    : null,
                icon: const Icon(Icons.play_arrow_rounded),
                label: Text(ctx.l10n.playAll),
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: ListView.builder(
                controller: ctrl,
                itemCount: songs.length,
                itemBuilder: (_, i) => _MusicSongTile(
                  song: songs[i],
                  onTap: () async {
                    if (!songs[i].isAvailable) {
                      ctx.showSnack(ctx.l10n.unavailableDrmReason);
                      return;
                    }
                    Navigator.pop(ctx);
                    await ref.read(audioHandlerProvider).playQueue(songs, initialIndex: i);
                    if (mounted) context.push(Routes.nowPlaying);
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = ref.watch(musicLibraryControllerProvider);
    final controller = ref.read(musicLibraryControllerProvider.notifier);

    if (!state.hasAccess) {
      return PermissionExplainer(
        icon: Icons.music_note_rounded,
        title: l10n.musicPermissionTitle,
        message: l10n.musicPermissionMessage,
        state: state.permission,
        onRequest: controller.requestPermission,
        onOpenSettings: () => ref.read(permissionServiceProvider).openSettings(),
      );
    }

    if (state.loading && state.songs.isEmpty) return const LoadingView();
    if (state.error != null && state.songs.isEmpty) {
      return ErrorView(error: state.error!, onRetry: controller.loadAll);
    }

    final q = widget.searchQuery.trim().toLowerCase();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SegmentedButton<int>(
              segments: [
                ButtonSegment(value: 0, label: Text(l10n.musicSongs)),
                ButtonSegment(value: 1, label: Text(l10n.musicAlbums)),
                ButtonSegment(value: 2, label: Text(l10n.musicArtists)),
                ButtonSegment(value: 3, label: Text(l10n.musicPlaylists)),
              ],
              selected: {_section},
              onSelectionChanged: (s) {
                Haptics.selection();
                setState(() => _section = s.first);
              },
            ),
          ),
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: controller.loadAll,
            child: switch (_section) {
              0 => () {
                  final list = state.songs
                      .where((s) =>
                          q.isEmpty ||
                          s.title.toLowerCase().contains(q) ||
                          (s.artist?.toLowerCase().contains(q) ?? false))
                      .toList();
                  if (list.isEmpty) {
                    return EmptyState(icon: Icons.music_off_rounded, title: l10n.noMusicFound);
                  }
                  return ListView.builder(
                    itemCount: list.length,
                    itemBuilder: (_, i) {
                      final song = list[i];
                      return _MusicSongTile(
                        song: song,
                        onTap: () async {
                          if (!song.isAvailable) {
                            context.showSnack(l10n.unavailableDrmReason);
                            return;
                          }
                          await ref.read(audioHandlerProvider).playQueue(list, initialIndex: i);
                          if (context.mounted) context.push(Routes.nowPlaying);
                        },
                        onAddToPlaylist: song.isAvailable
                            ? () => _pickPlaylistAndAdd(context, ref, song)
                            : null,
                      );
                    },
                  );
                }(),
              1 => _GroupList(
                  groups: state.albums.where((g) => q.isEmpty || g.title.toLowerCase().contains(q)).toList(),
                  icon: Icons.album_rounded,
                  emptyLabel: l10n.noMusicFound,
                  onTap: (g) => _openGroup(title: g.title, albumId: g.id),
                ),
              2 => _GroupList(
                  groups: state.artists.where((g) => q.isEmpty || g.title.toLowerCase().contains(q)).toList(),
                  icon: Icons.person_rounded,
                  emptyLabel: l10n.noMusicFound,
                  onTap: (g) => _openGroup(title: g.title, artistId: g.id),
                ),
              _ => _GroupList(
                  groups: state.playlists.where((g) => q.isEmpty || g.title.toLowerCase().contains(q)).toList(),
                  icon: Icons.queue_music_rounded,
                  emptyLabel: l10n.noMusicFound,
                  onTap: (g) => _openGroup(title: g.title, playlistId: g.id),
                ),
            },
          ),
        ),
      ],
    );
  }
}

class _MusicSongTile extends StatelessWidget {
  const _MusicSongTile({required this.song, required this.onTap, this.onAddToPlaylist});
  final AudioTrack song;
  final VoidCallback onTap;
  final VoidCallback? onAddToPlaylist;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final available = song.isAvailable;
    return Opacity(
      opacity: available ? 1.0 : 0.52,
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: available
              ? context.colors.secondaryContainer
              : context.colors.surfaceContainerHighest,
          child: Icon(
            available ? Icons.music_note_rounded : Icons.cloud_off_rounded,
            color: available
                ? context.colors.onSecondaryContainer
                : context.colors.onSurfaceVariant,
          ),
        ),
        title: Text(song.title, maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Text(
          [
            if (song.artist?.isNotEmpty == true) song.artist!,
            if (song.album?.isNotEmpty == true) song.album!,
            if (song.duration > Duration.zero) Formatters.duration(song.duration),
          ].join(' • '),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: available
            ? (onAddToPlaylist != null
                ? IconButton(
                    icon: const Icon(Icons.playlist_add_rounded),
                    onPressed: onAddToPlaylist,
                  )
                : null)
            : Chip(
                label: Text(l10n.unavailableTrack, style: const TextStyle(fontSize: 11)),
                padding: EdgeInsets.zero,
                visualDensity: VisualDensity.compact,
              ),
        onTap: onTap,
      ),
    );
  }
}

class _GroupList extends StatelessWidget {
  const _GroupList({
    required this.groups,
    required this.icon,
    required this.emptyLabel,
    required this.onTap,
  });

  final List<MusicGroup> groups;
  final IconData icon;
  final String emptyLabel;
  final ValueChanged<MusicGroup> onTap;

  @override
  Widget build(BuildContext context) {
    if (groups.isEmpty) return EmptyState(icon: icon, title: emptyLabel);
    return ListView.builder(
      itemCount: groups.length,
      itemBuilder: (_, i) {
        final g = groups[i];
        return ListTile(
          leading: CircleAvatar(child: Icon(icon)),
          title: Text(g.title, maxLines: 1, overflow: TextOverflow.ellipsis),
          subtitle: Text(
            [
              if (g.subtitle?.isNotEmpty == true) g.subtitle!,
              context.l10n.tracksCount(g.trackCount),
            ].join(' • '),
          ),
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: () => onTap(g),
        );
      },
    );
  }
}

class _PlaylistsTab extends ConsumerWidget {
  const _PlaylistsTab({required this.onCreate});
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final playlistsAsync = ref.watch(userAudioPlaylistsProvider);
    final repo = ref.read(audioLibraryRepositoryProvider);

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: onCreate,
        icon: const Icon(Icons.add_rounded),
        label: Text(l10n.newPlaylist),
      ),
      body: playlistsAsync.when(
        loading: () => const LoadingView(),
        error: (e, _) => ErrorView(error: e),
        data: (list) {
          if (list.isEmpty) {
            return EmptyState(
              icon: Icons.queue_music_rounded,
              title: l10n.noPlaylistsTitle,
              message: l10n.noPlaylistsMessage,
              actionLabel: l10n.newPlaylist,
              onAction: onCreate,
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.only(bottom: 88),
            itemCount: list.length,
            itemBuilder: (_, i) {
              final pl = list[i];
              return ListTile(
                leading: CircleAvatar(
                  backgroundColor: context.colors.tertiaryContainer,
                  child: Icon(Icons.queue_music_rounded, color: context.colors.onTertiaryContainer),
                ),
                title: Text(pl.name),
                subtitle: Text(Formatters.date(pl.createdAt, context.localeName)),
                trailing: PopupMenuButton<String>(
                  onSelected: (action) async {
                    if (action == 'delete') {
                      await repo.deletePlaylist(pl.id);
                    } else if (action == 'rename') {
                      final c = TextEditingController(text: pl.name);
                      final name = await showDialog<String>(
                        context: context,
                        builder: (d) => AlertDialog(
                          title: Text(l10n.renameTitle),
                          content: TextField(controller: c, autofocus: true),
                          actions: [
                            TextButton(onPressed: () => Navigator.pop(d), child: Text(l10n.cancel)),
                            FilledButton(onPressed: () => Navigator.pop(d, c.text.trim()), child: Text(l10n.save)),
                          ],
                        ),
                      );
                      c.dispose();
                      if (name != null && name.isNotEmpty) await repo.renamePlaylist(pl.id, name);
                    }
                  },
                  itemBuilder: (_) => [
                    PopupMenuItem(value: 'rename', child: Text(l10n.rename)),
                    PopupMenuItem(value: 'delete', child: Text(l10n.delete)),
                  ],
                ),
                onTap: () => context.push(Routes.audioPlaylist(pl.id)),
              );
            },
          );
        },
      ),
    );
  }
}
