import 'dart:typed_data';
import 'dart:ui' show FontFeature;

import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/services/permission_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/empty_state_view.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../converter/presentation/convert_sheet.dart';
import '../../player/domain/playback_request.dart';
import '../domain/video_item.dart';
import 'videos_provider.dart';

class VideosScreen extends ConsumerWidget {
  const VideosScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(videosControllerProvider);
    final controller = ref.read(videosControllerProvider.notifier);
    final items = state.visibleVideos;
    final theme = CupertinoTheme.of(context);

    return CupertinoPageScaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      child: CustomScrollView(
        physics: const BouncingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
        slivers: [
          CupertinoSliverNavigationBar(
            largeTitle: Text(l10n.navVideos),
            backgroundColor: theme.barBackgroundColor,
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                CupertinoButton(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  onPressed: controller.importFromFiles,
                  child: const Icon(CupertinoIcons.folder_badge_plus, size: 22),
                ),
                CupertinoButton(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  onPressed: () => _showSortSheet(context, controller, state),
                  child: const Icon(CupertinoIcons.arrow_up_arrow_down, size: 21),
                ),
              ],
            ),
          ),
          CupertinoSliverRefreshControl(
            onRefresh: controller.refresh,
          ),
          if (state.access == PhotoLibraryAccess.limited)
            SliverToBoxAdapter(
              child: Container(
                margin: const EdgeInsets.fromLTRB(16, 10, 16, 2),
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: AppTheme.groupedSurface(context),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(
                      CupertinoIcons.photo_on_rectangle,
                      size: 20,
                      color: theme.primaryColor,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        l10n.limitedAccessBanner,
                        style: TextStyle(
                          fontSize: 13,
                          color: AppTheme.secondaryLabel(context),
                        ),
                      ),
                    ),
                    CupertinoButton(
                      padding: const EdgeInsets.only(left: 8),
                      minimumSize: Size.zero,
                      onPressed: controller.manageLimitedSelection,
                      child: Text(
                        l10n.manageSelection,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
              child: CupertinoSearchTextField(
                placeholder: l10n.searchHint,
                onChanged: controller.setSearchQuery,
              ),
            ),
          ),
          if (state.albums.isNotEmpty)
            SliverToBoxAdapter(
              child: SizedBox(
                height: 36,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: state.albums.length + 1,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    if (index == 0) {
                      return _IosCapsuleFilter(
                        label: l10n.allAlbums,
                        selected: state.selectedAlbumId == null,
                        onTap: () => controller.selectAlbum(null),
                      );
                    }
                    final album = state.albums[index - 1];
                    return _IosCapsuleFilter(
                      label: '${album.name} (${album.videoCount})',
                      selected: state.selectedAlbumId == album.id,
                      onTap: () => controller.selectAlbum(album.id),
                    );
                  },
                ),
              ),
            ),
          const SliverToBoxAdapter(child: SizedBox(height: 10)),
          ..._buildBodySlivers(context, ref, state, items),
          const SliverToBoxAdapter(child: SizedBox(height: 88)),
        ],
      ),
    );
  }

  List<Widget> _buildBodySlivers(
    BuildContext context,
    WidgetRef ref,
    VideosState state,
    List<VideoItem> items,
  ) {
    final l10n = AppLocalizations.of(context);
    if (state.isLoading) {
      return const [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Center(child: CupertinoActivityIndicator(radius: 14)),
        ),
      ];
    }
    if (state.access == PhotoLibraryAccess.denied && items.isEmpty) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: EmptyStateView(
            icon: CupertinoIcons.photo_on_rectangle,
            title: l10n.permissionPhotosTitle,
            body: l10n.permissionPhotosBody,
            actionLabel: l10n.openSettings,
            onAction: PermissionService.openIosAppSettings,
            secondaryLabel: l10n.importFromFiles,
            onSecondary:
                ref.read(videosControllerProvider.notifier).importFromFiles,
          ),
        ),
      ];
    }
    if (items.isEmpty) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: EmptyStateView(
            icon: CupertinoIcons.film,
            title: l10n.noVideosTitle,
            body: l10n.noVideosBody,
            actionLabel: l10n.importFromFiles,
            onAction:
                ref.read(videosControllerProvider.notifier).importFromFiles,
          ),
        ),
      ];
    }

    return [
      SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        sliver: SliverGrid(
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            childAspectRatio: 0.78,
          ),
          delegate: SliverChildBuilderDelegate(
            (context, index) {
              final video = items[index];
              return _IosVideoTile(
                item: video,
                onTap: () => _openVideo(context, ref, video),
                onLongPress: () => _showContextMenu(context, ref, video),
              );
            },
            childCount: items.length,
          ),
        ),
      ),
    ];
  }

  Future<void> _showSortSheet(
    BuildContext context,
    VideosController controller,
    VideosState state,
  ) async {
    final l10n = AppLocalizations.of(context);
    HapticFeedback.selectionClick();
    await showCupertinoModalPopup<void>(
      context: context,
      builder: (ctx) => CupertinoActionSheet(
        title: Text(l10n.navVideos),
        actions: [
          for (final entry in [
            (VideoSortField.date, l10n.sortDate),
            (VideoSortField.name, l10n.sortName),
            (VideoSortField.size, l10n.sortSize),
            (VideoSortField.duration, l10n.sortDuration),
          ])
            CupertinoActionSheetAction(
              onPressed: () {
                Navigator.pop(ctx);
                controller.setSort(entry.$1);
              },
              child: Text(
                state.sortField == entry.$1 ? '✓ ${entry.$2}' : entry.$2,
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

  Future<String?> _ensureDownloaded(
    BuildContext context,
    WidgetRef ref,
    VideoItem video,
  ) async {
    final repo = ref.read(videoRepositoryProvider);
    if (!video.isIcloudOnly && video.filePath != null) {
      return video.filePath;
    }

    final progressNotifier = ValueNotifier<double>(0);
    if (video.isIcloudOnly && context.mounted) {
      showCupertinoDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => CupertinoAlertDialog(
          title: Text(AppLocalizations.of(ctx).icloudDownloading),
          content: Padding(
            padding: const EdgeInsets.only(top: 14),
            child: ValueListenableBuilder<double>(
              valueListenable: progressNotifier,
              builder: (_, value, __) => Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: SizedBox(
                      height: 6,
                      child: Stack(
                        children: [
                          Container(
                            color: CupertinoColors.systemGrey4.resolveFrom(ctx),
                          ),
                          FractionallySizedBox(
                            widthFactor: value.clamp(0.04, 1.0),
                            child: Container(
                              color: CupertinoTheme.of(ctx).primaryColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    '${(value * 100).round()}%',
                    style: const TextStyle(
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    try {
      final file = await repo.resolveLocalFile(
        video,
        onProgress: (p) => progressNotifier.value = p,
      );
      return file?.path;
    } finally {
      progressNotifier.dispose();
      if (video.isIcloudOnly && context.mounted) {
        Navigator.of(context, rootNavigator: true).pop();
      }
    }
  }

  Future<void> _openVideo(
    BuildContext context,
    WidgetRef ref,
    VideoItem video,
  ) async {
    final path = await _ensureDownloaded(context, ref, video);
    if (path == null || !context.mounted) return;
    await context.push(
      '/player',
      extra: PlaybackRequest.localFile(
        filePath: path,
        title: video.title,
        mediaKey: video.id,
      ),
    );
  }

  Future<void> _showContextMenu(
    BuildContext context,
    WidgetRef ref,
    VideoItem video,
  ) async {
    HapticFeedback.mediumImpact();
    final l10n = AppLocalizations.of(context);
    await showCupertinoModalPopup<void>(
      context: context,
      builder: (ctx) => CupertinoActionSheet(
        title: Text(video.title, maxLines: 1, overflow: TextOverflow.ellipsis),
        message: Text(
          '${Formatters.duration(video.duration)} · ${Formatters.bytes(video.sizeBytes)}',
        ),
        actions: [
          CupertinoActionSheetAction(
            onPressed: () async {
              Navigator.pop(ctx);
              final path = await _ensureDownloaded(context, ref, video);
              if (path == null || !context.mounted) return;
              await ConvertVideoSheet.show(
                context,
                sourcePath: path,
                sourceName: video.title,
                totalDuration: video.duration,
              );
            },
            child: Text(l10n.convertToAudio),
          ),
          CupertinoActionSheetAction(
            onPressed: () async {
              Navigator.pop(ctx);
              final path = await _ensureDownloaded(context, ref, video);
              if (path == null) return;
              await Share.shareXFiles([XFile(path)], text: video.title);
            },
            child: Text(l10n.share),
          ),
          CupertinoActionSheetAction(
            onPressed: () {
              Navigator.pop(ctx);
              showCupertinoDialog<void>(
                context: context,
                builder: (dCtx) => CupertinoAlertDialog(
                  title: Text(video.title),
                  content: Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '${l10n.sortDuration}: ${Formatters.duration(video.duration)}',
                        ),
                        Text(
                          '${l10n.sortSize}: ${Formatters.bytes(video.sizeBytes)}',
                        ),
                        Text(
                          '${l10n.sortDate}: ${Formatters.shortDate(video.createdAt)}',
                        ),
                        if (video.width != null && video.height != null)
                          Text('Resolution: ${video.width} × ${video.height}'),
                        Text(
                          'iCloud Only: ${video.isIcloudOnly ? "Yes" : "No"}',
                        ),
                      ],
                    ),
                  ),
                  actions: [
                    CupertinoDialogAction(
                      isDefaultAction: true,
                      onPressed: () => Navigator.pop(dCtx),
                      child: Text(l10n.close),
                    ),
                  ],
                ),
              );
            },
            child: Text(l10n.info),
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
}

class _IosCapsuleFilter extends StatelessWidget {
  const _IosCapsuleFilter({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final primary = CupertinoTheme.of(context).primaryColor;
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? primary : AppTheme.tertiaryFill(context),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: selected ? CupertinoColors.white : AppTheme.label(context),
            ),
          ),
        ),
      ),
    );
  }
}

class _IosVideoTile extends StatelessWidget {
  const _IosVideoTile({
    required this.item,
    required this.onTap,
    required this.onLongPress,
  });

  final VideoItem item;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      onLongPress: onLongPress,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  _VideoThumb(asset: item.asset),
                  if (item.isIcloudOnly)
                    Positioned(
                      top: 6,
                      right: 6,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: CupertinoColors.black.withValues(alpha: 0.68),
                          borderRadius: BorderRadius.circular(7),
                        ),
                        child: const Icon(
                          CupertinoIcons.icloud_and_arrow_down,
                          size: 14,
                          color: CupertinoColors.white,
                        ),
                      ),
                    ),
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    height: 30,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            CupertinoColors.black.withValues(alpha: 0.0),
                            CupertinoColors.black.withValues(alpha: 0.72),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 5,
                    right: 6,
                    child: Text(
                      Formatters.duration(item.duration),
                      style: const TextStyle(
                        color: CupertinoColors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            item.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: AppTheme.label(context),
            ),
          ),
          Text(
            Formatters.bytes(item.sizeBytes),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11,
              color: AppTheme.secondaryLabel(context),
            ),
          ),
        ],
      ),
    );
  }
}

class _VideoThumb extends StatefulWidget {
  const _VideoThumb({required this.asset});

  final AssetEntity? asset;

  @override
  State<_VideoThumb> createState() => _VideoThumbState();
}

class _VideoThumbState extends State<_VideoThumb> {
  Future<Uint8List?>? _thumbFuture;

  @override
  void initState() {
    super.initState();
    _thumbFuture = widget.asset?.thumbnailDataWithSize(
      const ThumbnailSize(320, 320),
      quality: 80,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_thumbFuture == null) {
      return Container(
        color: AppTheme.groupedSurface(context),
        child: Center(
          child: Icon(
            CupertinoIcons.film,
            size: 28,
            color: AppTheme.secondaryLabel(context),
          ),
        ),
      );
    }
    return FutureBuilder<Uint8List?>(
      future: _thumbFuture,
      builder: (context, snapshot) {
        final bytes = snapshot.data;
        if (bytes == null) {
          return Container(
            color: AppTheme.groupedSurface(context),
            child: Center(
              child: Icon(
                CupertinoIcons.film,
                size: 26,
                color: AppTheme.secondaryLabel(context),
              ),
            ),
          );
        }
        return Image.memory(bytes, fit: BoxFit.cover);
      },
    );
  }
}
