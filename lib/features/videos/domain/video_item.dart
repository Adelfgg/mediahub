import 'package:photo_manager/photo_manager.dart';

enum VideoSource { photos, importedFile }

enum VideoSortField { date, name, size, duration }

class VideoAlbum {
  const VideoAlbum({
    required this.id,
    required this.name,
    required this.videoCount,
    this.pathEntity,
  });

  final String id;
  final String name;
  final int videoCount;
  final AssetPathEntity? pathEntity;
}

class VideoItem {
  const VideoItem({
    required this.id,
    required this.title,
    required this.duration,
    required this.sizeBytes,
    required this.createdAt,
    required this.source,
    required this.isIcloudOnly,
    this.asset,
    this.filePath,
    this.width,
    this.height,
  });

  final String id;
  final String title;
  final Duration duration;
  final int sizeBytes;
  final DateTime createdAt;
  final VideoSource source;
  final bool isIcloudOnly;
  final AssetEntity? asset;
  final String? filePath;
  final int? width;
  final int? height;

  VideoItem copyWith({
    bool? isIcloudOnly,
    String? filePath,
    int? sizeBytes,
  }) {
    return VideoItem(
      id: id,
      title: title,
      duration: duration,
      sizeBytes: sizeBytes ?? this.sizeBytes,
      createdAt: createdAt,
      source: source,
      isIcloudOnly: isIcloudOnly ?? this.isIcloudOnly,
      asset: asset,
      filePath: filePath ?? this.filePath,
      width: width,
      height: height,
    );
  }
}
