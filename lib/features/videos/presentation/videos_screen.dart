import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/permissions/permission_service.dart';
import '../../../core/providers/core_providers.dart';
import '../../../core/router/app_router.dart';
import '../../../core/utils/context_ext.dart';
import '../../../core/utils/haptics.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/permission_explainer.dart';
import '../../../core/widgets/state_views.dart';
import '../../converter/domain/conversion_source.dart';
import '../../converter/presentation/conversion_queue_controller.dart';
import '../../player/domain/player_media.dart';
import '../data/video_repository.dart';
import '../domain/video_item.dart';
import '../domain/video_sort.dart';
import 'videos_controller.dart';
import 'widgets/video_grid_tile.dart';
import 'widgets/video_info_sheet.dart';

class VideosScreen extends ConsumerStatefulWidget {
  const VideosScreen({super.key});

  @override
  ConsumerState<VideosScreen> createState() => _VideosScreenState();
}

class _VideosScreenState extends ConsumerState<VideosScreen> {
  bool _searching = false;
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<String?> _ensureFileWithProgress(VideoItem item) async {
    final repo = ref.read(videoRepositoryProvider);
    final local = item.isImported || await repo.isLocallyAvailable(item);
    if (local) {
      final f = await repo.ensureLocalFile(item);
      return f?.path;
    }

    if (!mounted) return null;
    final progressNotifier = ValueNotifier<double>(0);
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: Text(ctx.l10n.icloudDownloadTitle),
        content: ValueListenableBuilder<double>(
          valueListenable: progressNotifier,
          builder: (_, value, _) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              LinearProgressIndicator(value: value > 0 ? value : null),
              const SizedBox(height: 12),
              Text('${(value * 100).round()}%'),
            ],
          ),
        ),
      ),
    );

    try {
      final file = await repo.ensureLocalFile(
        item,
        onProgress: (p) => progressNotifier.value = p,
      );
      return file?.path;
    } finally {
      progressNotifier.dispose();
      if (mounted) Navigator.of(context, rootNavigator: true).pop();
    }
  }

  Future<void> _playVideo(VideoItem item) async {
    final path = await _ensureFileWithProgress(item);
    if (!mounted) return;
    if (path == null) {
      context.showSnack(context.l10n.failedToLoadVideo);
      return;
    }
    context.push(
      Routes.player,
      extra: PlayerMedia.localFile(path, title: item.title),
    );
  }

  void _convertVideos(List<VideoItem> items) {
    final sources = items
        .map(
          (v) => ConversionSource(
            id: v.id,
            title: v.title,
            localPath: v.localPath,
            assetEntity: v.assetEntity,
            duration: v.duration,
          ),
        )
        .toList();
    ref.read(videosControllerProvider.notifier).clearSelection();
    context.push(Routes.converter, extra: sources);
  }

  Future<void> _shareVideo(VideoItem item) async {
    final path = await _ensureFileWithProgress(item);
    if (!mounted) return;
    if (path == null) {
      context.showSnack(context.l10n.failedToLoadVideo);
      return;
    }
    await SharePlus.instance.share(
      ShareParams(files: [XFile(path)], subject: item.title),
    );
  }

  Future<void> _confirmDeleteImported(VideoItem item) async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.confirmDeleteTitle),
        content: Text(l10n.confirmDeleteBody(item.title)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l10n.cancel)),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l10n.delete)),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(videosControllerProvider.notifier).deleteImported(item);
    }
  }

  void _showVideoMenu(VideoItem item) {
    Haptics.medium();
    final l10n = context.l10n;
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: Text(
                item.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: ctx.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.play_arrow_rounded),
              title: Text(l10n.play),
              onTap: () {
                Navigator.pop(ctx);
                _playVideo(item);
              },
            ),
            ListTile(
              leading: const Icon(Icons.audiotrack_rounded),
              title: Text(l10n.convertToAudio),
              onTap: () {
                Navigator.pop(ctx);
                _convertVideos([item]);
              },
            ),
            ListTile(
              leading: const Icon(Icons.share_rounded),
              title: Text(l10n.share),
              onTap: () {
                Navigator.pop(ctx);
                _shareVideo(item);
              },
            ),
            ListTile(
              leading: const Icon(Icons.info_outline_rounded),
              title: Text(l10n.info),
              onTap: () {
                Navigator.pop(ctx);
                showModalBottomSheet<void>(
                  context: context,
                  builder: (_) => VideoInfoSheet(
                    item: item,
                    onPlay: () => _playVideo(item),
                    onConvert: () => _convertVideos([item]),
                    onShare: () => _shareVideo(item),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.checklist_rounded),
              title: Text(l10n.select),
              onTap: () {
                Navigator.pop(ctx);
                ref.read(videosControllerProvider.notifier).toggleSelection(item.id);
              },
            ),
            if (item.isImported)
              ListTile(
                leading: Icon(Icons.delete_outline_rounded, color: ctx.colors.error),
                title: Text(l10n.delete, style: TextStyle(color: ctx.colors.error)),
                onTap: () {
                  Navigator.pop(ctx);
                  _confirmDeleteImported(item);
                },
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _importFromFiles() async {
    final l10n = context.l10n;
    try {
      final count = await ref.read(videosControllerProvider.notifier).importFromFiles();
      if (mounted && count > 0) {
        context.showSnack(l10n.importedVideosCount(count));
      }
    } catch (e) {
      if (mounted) context.showSnack(l10n.importFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = ref.watch(videosControllerProvider);
    final controller = ref.read(videosControllerProvider.notifier);
    controller.setLabels(allLabel: l10n.allVideos, importedLabel: l10n.importedVideos);

    final activeQueueCount = ref.watch(
      conversionQueueControllerProvider.select((s) => s.activeCount),
    );
    final filtered = state.filteredVideos;

    return Scaffold(
      appBar: state.isSelectionMode
          ? AppBar(
              leading: IconButton(
                icon: const Icon(Icons.close_rounded),
                onPressed: controller.clearSelection,
              ),
              title: Text(l10n.selectedCount(state.selectedIds.length)),
              actions: [
                FilledButton.icon(
                  onPressed: () {
                    final selected =
                        state.videos.where((v) => state.selectedIds.contains(v.id)).toList();
                    if (selected.isNotEmpty) _convertVideos(selected);
                  },
                  icon: const Icon(Icons.audiotrack_rounded, size: 18),
                  label: Text(l10n.batchConvert(state.selectedIds.length)),
                ),
                const SizedBox(width: 8),
              ],
            )
          : AppBar(
              title: _searching
                  ? TextField(
                      controller: _searchController,
                      autofocus: true,
                      decoration: InputDecoration(
                        hintText: l10n.search,
                        border: InputBorder.none,
                        filled: false,
                      ),
                      onChanged: controller.setSearchQuery,
                    )
                  : Text(l10n.navVideos),
              actions: [
                IconButton(
                  tooltip: l10n.search,
                  icon: Icon(_searching ? Icons.close_rounded : Icons.search_rounded),
                  onPressed: () {
                    setState(() => _searching = !_searching);
                    if (!_searching) {
                      _searchController.clear();
                      controller.setSearchQuery('');
                    }
                  },
                ),
                PopupMenuButton<VideoSortField>(
                  tooltip: l10n.sortDate,
                  icon: const Icon(Icons.sort_rounded),
                  onSelected: (field) {
                    final current = state.sort;
                    controller.setSort(
                      field == current.field
                          ? current.copyWith(ascending: !current.ascending)
                          : VideoSortOption(field: field, ascending: field == VideoSortField.name),
                    );
                  },
                  itemBuilder: (_) => [
                    _sortItem(VideoSortField.date, l10n.sortDate, state.sort),
                    _sortItem(VideoSortField.name, l10n.sortName, state.sort),
                    _sortItem(VideoSortField.size, l10n.sortSize, state.sort),
                    _sortItem(VideoSortField.duration, l10n.sortDuration, state.sort),
                  ],
                ),
                IconButton(
                  tooltip: l10n.importFromFiles,
                  icon: const Icon(Icons.add_to_photos_outlined),
                  onPressed: _importFromFiles,
                ),
                IconButton(
                  tooltip: l10n.conversionQueue,
                  icon: Badge(
                    isLabelVisible: activeQueueCount > 0,
                    label: Text('$activeQueueCount'),
                    child: const Icon(Icons.queue_music_rounded),
                  ),
                  onPressed: () => context.push(Routes.conversionQueue),
                ),
              ],
            ),
      body: _buildBody(context, state, filtered, controller),
    );
  }

  PopupMenuItem<VideoSortField> _sortItem(
    VideoSortField field,
    String label,
    VideoSortOption current,
  ) {
    final selected = current.field == field;
    return PopupMenuItem(
      value: field,
      child: Row(
        children: [
          Icon(
            selected
                ? (current.ascending ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded)
                : Icons.circle_outlined,
            size: 16,
          ),
          const SizedBox(width: 10),
          Text(label),
        ],
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    VideosState state,
    List<VideoItem> filtered,
    VideosController controller,
  ) {
    final l10n = context.l10n;
    if (!state.hasPhotosAccess && state.videos.isEmpty) {
      return PermissionExplainer(
        icon: Icons.video_library_rounded,
        title: l10n.photosPermissionTitle,
        message: l10n.photosPermissionMessage,
        state: state.permission,
        onRequest: controller.requestPermission,
        onOpenSettings: () => ref.read(permissionServiceProvider).openSettings(),
      );
    }

    if (state.error != null && state.videos.isEmpty) {
      return ErrorView(error: state.error!, onRetry: controller.loadLibrary);
    }

    return RefreshIndicator(
      onRefresh: controller.loadLibrary,
      child: CustomScrollView(
        slivers: [
          if (state.permission == AppPermissionState.limited)
            SliverToBoxAdapter(
              child: Container(
                margin: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: context.colors.secondaryContainer,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    Icon(Icons.photo_library_outlined,
                        color: context.colors.onSecondaryContainer, size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        l10n.limitedAccessBanner,
                        style: context.textTheme.bodySmall?.copyWith(
                          color: context.colors.onSecondaryContainer,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: controller.changeLimitedSelection,
                      child: Text(l10n.changeSelection),
                    ),
                  ],
                ),
              ),
            ),
          if (state.albums.length > 1)
            SliverToBoxAdapter(
              child: SizedBox(
                height: 48,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  scrollDirection: Axis.horizontal,
                  itemCount: state.albums.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (_, i) {
                    final album = state.albums[i];
                    final selected = album.id == state.selectedAlbumId;
                    return ChoiceChip(
                      label: Text('${album.name} (${album.videoCount})'),
                      selected: selected,
                      onSelected: (_) {
                        Haptics.selection();
                        controller.selectAlbum(album.id);
                      },
                    );
                  },
                ),
              ),
            ),
          if (state.loading && state.videos.isEmpty)
            const SliverFillRemaining(child: LoadingView())
          else if (filtered.isEmpty)
            SliverFillRemaining(
              child: EmptyState(
                icon: Icons.videocam_off_outlined,
                title: l10n.noVideosTitle,
                message: l10n.noVideosMessage,
                actionLabel: l10n.importFromFiles,
                onAction: _importFromFiles,
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.all(12),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 220,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 0.9,
                ),
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final item = filtered[index];
                    final selected = state.selectedIds.contains(item.id);
                    return VideoGridTile(
                      item: item,
                      selected: selected,
                      selectionMode: state.isSelectionMode,
                      onTap: () {
                        if (state.isSelectionMode) {
                          Haptics.selection();
                          controller.toggleSelection(item.id);
                        } else {
                          _playVideo(item);
                        }
                      },
                      onLongPress: () => _showVideoMenu(item),
                      onMenuTap: () => _showVideoMenu(item),
                    );
                  },
                  childCount: filtered.length,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
