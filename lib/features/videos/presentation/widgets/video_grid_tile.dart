import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:photo_manager/photo_manager.dart';

import '../../../../core/utils/context_ext.dart';
import '../../../../core/utils/formatters.dart';
import '../../domain/video_item.dart';

/// Cached thumbnail tile for a video in the Photos library or Files import.
class VideoGridTile extends StatefulWidget {
  const VideoGridTile({
    super.key,
    required this.item,
    required this.selected,
    required this.selectionMode,
    required this.onTap,
    required this.onLongPress,
    required this.onMenuTap,
  });

  final VideoItem item;
  final bool selected;
  final bool selectionMode;
  final VoidCallback onTap;
  final VoidCallback onLongPress;
  final VoidCallback onMenuTap;

  @override
  State<VideoGridTile> createState() => _VideoGridTileState();
}

class _VideoGridTileState extends State<VideoGridTile> {
  static final Map<String, Uint8List> _thumbCache = {};
  Uint8List? _thumb;

  @override
  void initState() {
    super.initState();
    _loadThumb();
  }

  @override
  void didUpdateWidget(covariant VideoGridTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.item.id != widget.item.id) {
      _thumb = null;
      _loadThumb();
    }
  }

  Future<void> _loadThumb() async {
    final asset = widget.item.assetEntity;
    if (asset == null) return;
    final cached = _thumbCache[widget.item.id];
    if (cached != null) {
      setState(() => _thumb = cached);
      return;
    }
    final data = await asset.thumbnailDataWithSize(
      const ThumbnailSize.square(360),
      quality: 80,
    );
    if (data == null || !mounted) return;
    if (_thumbCache.length > 200) {
      _thumbCache.remove(_thumbCache.keys.first);
    }
    _thumbCache[widget.item.id] = data;
    setState(() => _thumb = data);
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final metaParts = <String>[];
    if (item.sizeBytes > 0) metaParts.add(Formatters.bytes(item.sizeBytes));
    metaParts.add(Formatters.date(item.createdAt, context.localeName));

    return Card(
      color: widget.selected
          ? context.colors.primaryContainer
          : context.colors.surfaceContainerHigh,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: widget.selected
            ? BorderSide(color: context.colors.primary, width: 2)
            : BorderSide.none,
      ),
      child: InkWell(
        onTap: widget.onTap,
        onLongPress: widget.onLongPress,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (_thumb != null)
                    Image.memory(_thumb!, fit: BoxFit.cover, gaplessPlayback: true)
                  else
                    Container(
                      color: context.colors.surfaceContainerHighest,
                      child: Icon(
                        item.isImported ? Icons.video_file_rounded : Icons.movie_outlined,
                        size: 40,
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                  // Top-start badges: iCloud or Imported
                  PositionedDirectional(
                    top: 6,
                    start: 6,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (item.isInCloud == true)
                          _BadgePill(
                            icon: Icons.cloud_download_rounded,
                            color: Colors.black.withValues(alpha: 0.72),
                          ),
                        if (item.isImported)
                          _BadgePill(
                            icon: Icons.folder_rounded,
                            color: context.colors.primary.withValues(alpha: 0.85),
                          ),
                      ],
                    ),
                  ),
                  // Top-end: Selection checkmark or More menu
                  PositionedDirectional(
                    top: 2,
                    end: 2,
                    child: widget.selectionMode
                        ? Padding(
                            padding: const EdgeInsets.all(6),
                            child: Icon(
                              widget.selected
                                  ? Icons.check_circle_rounded
                                  : Icons.radio_button_unchecked_rounded,
                              color: widget.selected ? context.colors.primary : Colors.white,
                            ),
                          )
                        : Material(
                            color: Colors.transparent,
                            child: InkWell(
                              borderRadius: BorderRadius.circular(20),
                              onTap: widget.onMenuTap,
                              child: Container(
                                margin: const EdgeInsets.all(4),
                                padding: const EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  color: Colors.black.withValues(alpha: 0.5),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.more_vert_rounded,
                                  color: Colors.white,
                                  size: 18,
                                ),
                              ),
                            ),
                          ),
                  ),
                  // Bottom-end: Duration badge
                  if (item.duration > Duration.zero)
                    PositionedDirectional(
                      bottom: 6,
                      end: 6,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.74),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          Formatters.duration(item.duration),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    metaParts.join(' • '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.textTheme.labelSmall?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BadgePill extends StatelessWidget {
  const _BadgePill({required this.icon, required this.color});
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsetsDirectional.only(end: 4),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(8)),
      child: Icon(icon, size: 14, color: Colors.white),
    );
  }
}
