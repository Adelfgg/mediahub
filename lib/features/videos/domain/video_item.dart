import 'package:photo_manager/photo_manager.dart';

/// Unified representation of a video from either iPhone Photos or Files import.
class VideoItem {
  const VideoItem({
    required this.id,
    required this.title,
    required this.duration,
    required this.sizeBytes,
    required this.createdAt,
    required this.width,
    required this.height,
    required this.isImported,
    this.localPath,
    this.assetEntity,
    this.isInCloud,
  });

  final String id;
  final String title;
  final Duration duration;
  final int sizeBytes;
  final DateTime createdAt;
  final int width;
  final int height;
  final bool isImported;
  final String? localPath;
  final AssetEntity? assetEntity;

  /// `null` while availability has not yet been probed.
  final bool? isInCloud;

  String get resolutionLabel => width > 0 && height > 0 ? '$width×$height' : '';

  VideoItem copyWith({
    int? sizeBytes,
    String? localPath,
    bool? isInCloud,
  }) {
    return VideoItem(
      id: id,
      title: title,
      duration: duration,
      sizeBytes: sizeBytes ?? this.sizeBytes,
      createdAt: createdAt,
      width: width,
      height: height,
      isImported: isImported,
      localPath: localPath ?? this.localPath,
      assetEntity: assetEntity,
      isInCloud: isInCloud ?? this.isInCloud,
    );
  }
}
