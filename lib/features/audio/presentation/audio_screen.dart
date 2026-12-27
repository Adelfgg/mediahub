import 'package:collection/collection.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/services/permission_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/empty_state_view.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../domain/audio_track.dart';
import 'audio_providers.dart';

class AudioScreen extends ConsumerStatefulWidget {
  const AudioScreen({super.key});

  @override
  ConsumerState<AudioScreen> createState() => _AudioScreenState();
}

class _AudioScreenState extends ConsumerState<AudioScreen> {
  int _sourceIndex = 0; // 0 = My Audio, 1 = Music Library
  int _musicBrowseTab = 0; // 0 = Songs, 1 = Albums, 2 = Artists, 3 = Playlists
  String _searchQuery = '';
  AudioSortField _sortField = AudioSortField.date;
  String? _expandedGroupKey;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = CupertinoTheme.of(context);

    return CupertinoPageScaffold(
      backgroundColor: CupertinoColors.systemGroupedBackground.resolveFrom(context),
      child: CustomScrollView(
        physics: const BouncingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
        slivers: [
          CupertinoSliverNavigationBar(
            largeTitle: Text(l10n.navAudio),
            backgroundColor: theme.barBackgroundColor,
            trailing: _sourceIndex == 0
                ? Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CupertinoButton(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        onPressed: () async {
                          await ref
                              .read(audioLibraryRepositoryProvider)
                              .importAudioFiles();
                          ref.invalidate(myAudioFilesProvider);
                        },
                        child: const Icon(
                          CupertinoIcons.folder_badge_plus,
                          size: 22,
                        ),
                      ),
                      CupertinoButton(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        onPressed: () => _showSortSheet(context),
                        child: const Icon(
                          CupertinoIcons.arrow_up_arrow_down,
                          size: 21,
                        ),
                      ),
                    ],
                  )
                : null,
          ),
          CupertinoSliverRefreshControl(
            onRefresh: () async {
              if (_sourceIndex == 0) {
                ref.invalidate(myAudioFilesProvider);
              } else {
                ref.invalidate(musicLibraryProvider);
              }
            },
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
              child: CupertinoSlidingSegmentedControl<int>(
                groupValue: _sourceIndex,
                children: {
                  0: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Text(l10n.myAudioTab),
                  ),
                  1: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Text(l10n.musicLibraryTab),
                  ),
                },
                onValueChanged: (sel) {
                  if (sel != null) {
                    HapticFeedback.selectionClick();
                    setState(() {
                      _sourceIndex = sel;
                      _expandedGroupKey = null;
                    });
                  }
                },
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 2, 16, 8),
              child: CupertinoSearchTextField(
                placeholder: l10n.searchHint,
                onChanged: (v) => setState(() => _searchQuery = v),
              ),
            ),
          ),
          if (_sourceIndex == 1)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: CupertinoSlidingSegmentedControl<int>(
                  groupValue: _musicBrowseTab,
                  children: {
                    0: Text(l10n.songsTab, style: const TextStyle(fontSize: 13)),
                    1: Text(l10n.albumsTab, style: const TextStyle(fontSize: 13)),
                    2: Text(l10n.artistsTab, style: const TextStyle(fontSize: 13)),
                    3: Text(
                      l10n.playlistsTab,
                      style: const TextStyle(fontSize: 13),
                    ),
                  },
                  onValueChanged: (v) {
                    if (v != null) {
                      HapticFeedback.selectionClick();
                      setState(() {
                        _musicBrowseTab = v;
                        _expandedGroupKey = null;
                      });
                    }
                  },
                ),
              ),
            ),
          ...(_sourceIndex == 0
              ? _buildMyAudioSlivers(context)
              : _buildMusicLibrarySlivers(context)),
          const SliverToBoxAdapter(child: SizedBox(height: 92)),
        ],
      ),
    );
  }

  Future<void> _showSortSheet(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    await showCupertinoModalPopup<void>(
      context: context,
      builder: (ctx) => CupertinoActionSheet(
        title: Text(l10n.myAudioTab),
        actions: [
          for (final entry in [
            (AudioSortField.date, l10n.sortDate),
            (AudioSortField.title, l10n.sortName),
            (AudioSortField.size, l10n.sortSize),
          ])
            CupertinoActionSheetAction(
              onPressed: () {
                Navigator.pop(ctx);
                setState(() => _sortField = entry.$1);
              },
              child: Text(
                _sortField == entry.$1 ? '✓ ${entry.$2}' : entry.$2,
              ),
            ),
        ],
        cancelButton: CupertinoActionSheetAction(
          isDefaultAction: true,
          onPressed: () => Navigator.pop(ctx),
          child: Text(l10n.cancel),
        ),
      ),
    );
  }

  List<Widget> _buildMyAudioSlivers(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final asyncTracks = ref.watch(myAudioFilesProvider);

    return asyncTracks.when(
      loading: () => const [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Center(child: CupertinoActivityIndicator(radius: 14)),
        ),
      ],
      error: (err, _) => [
        SliverFillRemaining(
          hasScrollBody: false,
          child: EmptyStateView(
            icon: CupertinoIcons.exclamationmark_triangle,
            title: l10n.navAudio,
            body: err.toString(),
            actionLabel: l10n.retry,
            onAction: () => ref.invalidate(myAudioFilesProvider),
          ),
        ),
      ],
      data: (tracks) {
        final q = _searchQuery.trim().toLowerCase();
        final filtered = q.isEmpty
            ? List<AudioTrack>.from(tracks)
            : tracks
                .where((t) => t.title.toLowerCase().contains(q))
                .toList();

        filtered.sort((a, b) => switch (_sortField) {
              AudioSortField.date => (b.modifiedAt ?? DateTime(1970))
                  .compareTo(a.modifiedAt ?? DateTime(1970)),
              AudioSortField.title =>
                a.title.toLowerCase().compareTo(b.title.toLowerCase()),
              AudioSortField.size => b.sizeBytes.compareTo(a.sizeBytes),
            });

        if (filtered.isEmpty) {
          return [
            SliverFillRemaining(
              hasScrollBody: false,
              child: EmptyStateView(
                icon: CupertinoIcons.music_note_2,
                title: l10n.noAudioTitle,
                body: l10n.noAudioBody,
                actionLabel: l10n.importFromFiles,
                onAction: () async {
                  await ref
                      .read(audioLibraryRepositoryProvider)
                      .importAudioFiles();
                  ref.invalidate(myAudioFilesProvider);
                },
              ),
            ),
          ];
        }

        return [
          SliverToBoxAdapter(
            child: CupertinoListSection.insetGrouped(
              children: [
                for (var i = 0; i < filtered.length; i++)
                  CupertinoListTile.notched(
                    leadingSize: 40,
                    leading: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: CupertinoTheme.of(context)
                            .primaryColor
                            .withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        CupertinoIcons.music_note,
                        size: 20,
                        color: CupertinoTheme.of(context).primaryColor,
                      ),
                    ),
                    title: Text(
                      filtered[i].title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: Text(
                      '${filtered[i].album} · ${Formatters.bytes(filtered[i].sizeBytes)}',
                    ),
                    onTap: () => ref
                        .read(audioHandlerProvider)
                        .playTracks(filtered, initialIndex: i),
                    trailing: CupertinoButton(
                      padding: EdgeInsets.zero,
                      onPressed: () =>
                          _showFileActionSheet(context, filtered[i]),
                      child: Icon(
                        CupertinoIcons.ellipsis,
                        color: AppTheme.secondaryLabel(context),
                        size: 20,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ];
      },
    );
  }

  Future<void> _showFileActionSheet(
    BuildContext context,
    AudioTrack track,
  ) async {
    final path = track.filePath;
    if (path == null) return;
    final repo = ref.read(audioLibraryRepositoryProvider);
    final l10n = AppLocalizations.of(context);
    HapticFeedback.selectionClick();

    await showCupertinoModalPopup<void>(
      context: context,
      builder: (ctx) => CupertinoActionSheet(
        title: Text(track.title, maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: [
          CupertinoActionSheetAction(
            onPressed: () {
              Navigator.pop(ctx);
              _showRenameDialog(context, track);
            },
            child: Text(l10n.rename),
          ),
          CupertinoActionSheetAction(
            onPressed: () async {
              Navigator.pop(ctx);
              await Share.shareXFiles([XFile(path)], text: track.title);
            },
            child: Text(l10n.share),
          ),
          CupertinoActionSheetAction(
            isDestructiveAction: true,
            onPressed: () async {
              Navigator.pop(ctx);
              await repo.deleteAudioFile(path);
              ref.invalidate(myAudioFilesProvider);
            },
            child: Text(l10n.delete),
          ),
        ],
        cancelButton: CupertinoActionSheetAction(
          isDefaultAction: true,
          onPressed: () => Navigator.pop(ctx),
          child: Text(l10n.cancel),
        ),
      ),
    );
  }

  Future<void> _showRenameDialog(BuildContext context, AudioTrack track) async {
    final path = track.filePath;
    if (path == null) return;
    final l10n = AppLocalizations.of(context);
    final controller = TextEditingController(text: track.title);
    final newName = await showCupertinoDialog<String>(
      context: context,
      builder: (ctx) => CupertinoAlertDialog(
        title: Text(l10n.rename),
        content: Padding(
          padding: const EdgeInsets.only(top: 12),
          child: CupertinoTextField(
            controller: controller,
            autofocus: true,
          ),
        ),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.cancel),
          ),
          CupertinoDialogAction(
            isDefaultAction: true,
            onPressed: () => Navigator.pop(ctx, controller.text.trim()),
            child: Text(l10n.save),
          ),
        ],
      ),
    );
    controller.dispose();
    if (newName != null && newName.isNotEmpty) {
      await ref
          .read(audioLibraryRepositoryProvider)
          .renameAudioFile(path, newName);
      ref.invalidate(myAudioFilesProvider);
    }
  }

  List<Widget> _buildMusicLibrarySlivers(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final asyncMusic = ref.watch(musicLibraryProvider);

    return asyncMusic.when(
      loading: () => const [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Center(child: CupertinoActivityIndicator(radius: 14)),
        ),
      ],
      error: (err, _) => [
        SliverFillRemaining(
          hasScrollBody: false,
          child: EmptyStateView(
            icon: CupertinoIcons.music_albums,
            title: l10n.musicLibraryTab,
            body: err.toString(),
            actionLabel: l10n.retry,
            onAction: () => ref.invalidate(musicLibraryProvider),
          ),
        ),
      ],
      data: (snapshot) {
        if (!snapshot.authorized) {
          return [
            SliverFillRemaining(
              hasScrollBody: false,
              child: EmptyStateView(
                icon: CupertinoIcons.lock_shield,
                title: l10n.permissionMusicTitle,
                body: l10n.permissionMusicBody,
                actionLabel: l10n.openSettings,
                onAction: PermissionService.openIosAppSettings,
              ),
            ),
          ];
        }

        final q = _searchQuery.trim().toLowerCase();
        final songs = q.isEmpty
            ? snapshot.songs
            : snapshot.songs
                .where(
                  (s) =>
                      s.title.toLowerCase().contains(q) ||
                      s.artist.toLowerCase().contains(q) ||
                      s.album.toLowerCase().contains(q),
                )
                .toList();

        if (_musicBrowseTab == 0) {
          return [
            SliverToBoxAdapter(
              child: CupertinoListSection.insetGrouped(
                children: songs.map((s) => _songTile(s, songs)).toList(),
              ),
            ),
          ];
        }

        if (_musicBrowseTab == 1 || _musicBrowseTab == 2) {
          final grouped = groupBy(
            songs,
            (AudioTrack s) => _musicBrowseTab == 1 ? s.album : s.artist,
          );
          final entries = grouped.entries.toList();
          return [
            SliverToBoxAdapter(
              child: CupertinoListSection.insetGrouped(
                children: [
                  for (final entry in entries) ...[
                    CupertinoListTile.notched(
                      title: Text(entry.key),
                      subtitle: Text('${entry.value.length} songs'),
                      trailing: Icon(
                        _expandedGroupKey == entry.key
                            ? CupertinoIcons.chevron_down
                            : CupertinoIcons.chevron_forward,
                        size: 16,
                        color: AppTheme.secondaryLabel(context),
                      ),
                      onTap: () => setState(() {
                        _expandedGroupKey = _expandedGroupKey == entry.key
                            ? null
                            : entry.key;
                      }),
                    ),
                    if (_expandedGroupKey == entry.key)
                      ...entry.value.map((t) => _songTile(t, entry.value)),
                  ],
                ],
              ),
            ),
          ];
        }

        final playlists = snapshot.playlists;
        return [
          SliverToBoxAdapter(
            child: CupertinoListSection.insetGrouped(
              children: [
                for (final pl in playlists) ...[
                  CupertinoListTile.notched(
                    leading: Icon(
                      CupertinoIcons.music_note_list,
                      color: CupertinoTheme.of(context).primaryColor,
                    ),
                    title: Text(pl.name),
                    subtitle: Text('${pl.songCount} songs'),
                    trailing: Icon(
                      _expandedGroupKey == pl.id
                          ? CupertinoIcons.chevron_down
                          : CupertinoIcons.chevron_forward,
                      size: 16,
                      color: AppTheme.secondaryLabel(context),
                    ),
                    onTap: () => setState(() {
                      _expandedGroupKey =
                          _expandedGroupKey == pl.id ? null : pl.id;
                    }),
                  ),
                  if (_expandedGroupKey == pl.id)
                    ...snapshot.songs
                        .where((s) => pl.songIds.contains(s.id))
                        .map(
                          (t) => _songTile(
                            t,
                            snapshot.songs
                                .where((s) => pl.songIds.contains(s.id))
                                .toList(),
                          ),
                        ),
                ],
              ],
            ),
          ),
        ];
      },
    );
  }

  Widget _songTile(AudioTrack track, List<AudioTrack> contextQueue) {
    final l10n = AppLocalizations.of(context);
    return Opacity(
      opacity: track.isAvailable ? 1.0 : 0.48,
      child: CupertinoListTile.notched(
        leadingSize: 44,
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: SizedBox(
            width: 44,
            height: 44,
            child: track.artworkBytes != null
                ? Image.memory(track.artworkBytes!, fit: BoxFit.cover)
                : Container(
                    color: AppTheme.tertiaryFill(context),
                    child: Icon(
                      CupertinoIcons.music_albums,
                      size: 20,
                      color: AppTheme.secondaryLabel(context),
                    ),
                  ),
          ),
        ),
        title: Text(
          track.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text(
          track.isAvailable
              ? '${track.artist} · ${Formatters.duration(track.duration)}'
              : '${track.artist} · ${l10n.unavailableDrm}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: track.isAvailable
            ? null
            : Icon(
                CupertinoIcons.cloud,
                size: 18,
                color: AppTheme.secondaryLabel(context),
              ),
        onTap: track.isAvailable
            ? () {
                final playable =
                    contextQueue.where((t) => t.isAvailable).toList();
                final idx = playable.indexWhere((t) => t.id == track.id);
                ref.read(audioHandlerProvider).playTracks(
                      playable,
                      initialIndex: idx < 0 ? 0 : idx,
                    );
              }
            : null,
      ),
    );
  }
}
