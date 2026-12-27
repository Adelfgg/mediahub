import 'dart:async';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:path/path.dart' as p;
import 'package:photo_manager/photo_manager.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/logging/app_logger.dart';
import '../../../core/utils/file_utils.dart';
import '../domain/video_album.dart';
import '../domain/video_item.dart';

part 'video_repository.g.dart';

@Riverpod(keepAlive: true)
VideoRepository videoRepository(Ref ref) => const VideoRepository();

class VideoRepository {
  const VideoRepository();

  Future<List<VideoAlbum>> loadAlbums({
    required String allLabel,
    required String importedLabel,
  }) async {
    final albums = <VideoAlbum>[];

    final imported = await loadImportedVideos();
    final filter = FilterOptionGroup(
      orders: [
        const OrderOption(type: OrderOptionType.createDate, asc: false),
      ],
    );

    final paths = await PhotoManager.getAssetPathList(
      type: RequestType.video,
      hasAll: true,
      filterOption: filter,
    );

    var allCount = imported.length;
    AssetPathEntity? allPath;
    for (final path in paths) {
      final count = await path.assetCountAsync;
      if (path.isAll) {
        allPath = path;
        allCount += count;
        continue;
      }
      if (count == 0) continue;
      albums.add(
        VideoAlbum(
          id: path.id,
          name: path.name,
          videoCount: count,
          assetPath: path,
        ),
      );
    }

    return [
      VideoAlbum(
        id: VideoAlbum.allId,
        name: allLabel,
        videoCount: allCount,
        isAll: true,
        assetPath: allPath,
      ),
      if (imported.isNotEmpty)
        VideoAlbum(
          id: VideoAlbum.importedId,
          name: importedLabel,
          videoCount: imported.length,
          isImported: true,
        ),
      ...albums,
    ];
  }

  Future<List<VideoItem>> loadVideosForAlbum(VideoAlbum album) async {
    if (album.isImported) return loadImportedVideos();

    final result = <VideoItem>[];
    if (album.isAll) {
      result.addAll(await loadImportedVideos());
    }

    final assetPath = album.assetPath;
    if (assetPath != null) {
      final count = await assetPath.assetCountAsync;
      if (count > 0) {
        final entities = await assetPath.getAssetListRange(start: 0, end: count);
        for (final entity in entities) {
          result.add(_fromAsset(entity));
        }
      }
    }
    return result;
  }

  Future<List<VideoItem>> loadImportedVideos() async {
    final dir = FileUtils.importedVideosDir;
    if (!dir.existsSync()) return const [];
    final items = <VideoItem>[];
    await for (final entity in dir.list(followLinks: false)) {
      if (entity is! File) continue;
      if (!FileUtils.isVideo(entity.path)) continue;
      try {
        final stat = await entity.stat();
        items.add(
          VideoItem(
            id: 'file:${FileUtils.toRelative(entity.path)}',
            title: p.basename(entity.path),
            duration: Duration.zero,
            sizeBytes: stat.size,
            createdAt: stat.modified,
            width: 0,
            height: 0,
            isImported: true,
            localPath: entity.path,
            isInCloud: false,
          ),
        );
      } on FileSystemException catch (e) {
        AppLogger.w('Failed to stat imported video ${entity.path}', e);
      }
    }
    return items;
  }

  VideoItem _fromAsset(AssetEntity entity) {
    final title = (entity.title?.trim().isNotEmpty ?? false)
        ? entity.title!.trim()
        : 'Video_${entity.id.substring(0, entity.id.length.clamp(0, 8))}';
    return VideoItem(
      id: 'asset:${entity.id}',
      title: title,
      duration: Duration(seconds: entity.duration),
      sizeBytes: 0,
      createdAt: entity.createDateTime,
      width: entity.width,
      height: entity.height,
      isImported: false,
      assetEntity: entity,
      isInCloud: null,
    );
  }

  /// Checks whether a Photos asset is already downloaded locally on the iPhone.
  Future<bool> isLocallyAvailable(VideoItem item) async {
    if (item.isImported) return true;
    final asset = item.assetEntity;
    if (asset == null) return false;
    try {
      return await asset.isLocallyAvailable(isOrigin: true);
    } catch (e) {
      AppLogger.w('isLocallyAvailable failed for ${item.id}', e);
      return true;
    }
  }

  /// Resolves a local filesystem path for playback or conversion.
  /// If the asset lives in iCloud, downloads it while emitting progress (0..1).
  Future<File?> ensureLocalFile(
    VideoItem item, {
    void Function(double progress)? onProgress,
  }) async {
    if (item.isImported && item.localPath != null) {
      final f = File(item.localPath!);
      return f.existsSync() ? f : null;
    }
    final asset = item.assetEntity;
    if (asset == null) return null;

    final handler = PMProgressHandler();
    StreamSubscription<PMProgressState>? sub;
    if (onProgress != null) {
      sub = handler.stream.listen((state) {
        onProgress(state.progress.clamp(0.0, 1.0));
      });
    }
    try {
      final file = await asset.loadFile(
        isOrigin: true,
        withSubtype: true,
        progressHandler: handler,
      );
      return file;
    } catch (e, st) {
      AppLogger.e('Failed to load file for ${item.id}', e, st);
      return null;
    } finally {
      await sub?.cancel();
    }
  }

  /// Imports videos from the iOS Files app into `Documents/Imported Videos`.
  Future<int> importFromFiles() async {
    final files = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: AppConstants.videoExtensions.toList(),
    );
    var count = 0;
    for (final picked in files) {
      final path = picked.path;
      if (path == null) continue;
      final source = File(path);
      if (!source.existsSync()) continue;
      await FileUtils.copyInto(
        source,
        FileUtils.importedVideosDir,
        newBaseName: p.basenameWithoutExtension(picked.name),
      );
      count++;
    }
    return count;
  }

  Future<void> deleteImported(VideoItem item) async {
    if (!item.isImported || item.localPath == null) return;
    final file = File(item.localPath!);
    if (file.existsSync()) {
      await file.delete();
    }
  }
}
