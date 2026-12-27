import 'dart:async';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:path/path.dart' as p;
import 'package:photo_manager/photo_manager.dart';

import '../../../core/services/logger_service.dart';
import '../../../core/services/storage_service.dart';
import '../domain/video_item.dart';

class VideoRepository {
  static const _supportedVideoExts = {
    '.mp4',
    '.mov',
    '.m4v',
    '.mkv',
    '.ts',
    '.avi',
    '.webm',
  };

  Future<List<VideoAlbum>> loadAlbums() async {
    final paths = await PhotoManager.getAssetPathList(
      type: RequestType.video,
      filterOption: FilterOptionGroup(
        orders: [
          const OrderOption(type: OrderOptionType.createDate, asc: false),
        ],
      ),
    );
    final albums = <VideoAlbum>[];
    for (final path in paths) {
      final count = await path.assetCountAsync;
      if (count > 0) {
        albums.add(
          VideoAlbum(
            id: path.id,
            name: path.isAll ? 'All Photos' : path.name,
            videoCount: count,
            pathEntity: path,
          ),
        );
      }
    }
    return albums;
  }

  Future<List<VideoItem>> loadVideos({
    AssetPathEntity? album,
    int page = 0,
    int pageSize = 80,
  }) async {
    final items = <VideoItem>[];

    // Include imported Files videos when viewing "All" on first page
    if (album == null && page == 0) {
      items.addAll(await loadImportedFiles());
    }

    AssetPathEntity? target = album;
    if (target == null) {
      final allPaths = await PhotoManager.getAssetPathList(
        type: RequestType.video,
        onlyAll: true,
      );
      if (allPaths.isNotEmpty) {
        target = allPaths.first;
      }
    }

    if (target != null) {
      final entities = await target.getAssetListPaged(
        page: page,
        size: pageSize,
      );
      for (final entity in entities) {
        final isLocal = await entity.isLocallyAvailable();
        int sizeBytes = 0;
        String? localPath;
        if (isLocal) {
          final file = await entity.originFile;
          if (file != null && await file.exists()) {
            sizeBytes = await file.length();
            localPath = file.path;
          }
        }
        items.add(
          VideoItem(
            id: entity.id,
            title: entity.title ?? 'Video_${entity.id.substring(0, 6)}.mov',
            duration: entity.videoDuration,
            sizeBytes: sizeBytes,
            createdAt: entity.createDateTime,
            source: VideoSource.photos,
            isIcloudOnly: !isLocal,
            asset: entity,
            filePath: localPath,
            width: entity.width,
            height: entity.height,
          ),
        );
      }
    }

    return items;
  }

  Future<List<VideoItem>> loadImportedFiles() async {
    final dir = await StorageService.importedVideoDir;
    if (!await dir.exists()) return const [];
    final results = <VideoItem>[];
    await for (final entity in dir.list(followLinks: false)) {
      if (entity is! File) continue;
      final ext = p.extension(entity.path).toLowerCase();
      if (!_supportedVideoExts.contains(ext)) continue;
      final stat = await entity.stat();
      results.add(
        VideoItem(
          id: 'file:${entity.path}',
          title: p.basename(entity.path),
          duration: Duration.zero,
          sizeBytes: stat.size,
          createdAt: stat.modified,
          source: VideoSource.importedFile,
          isIcloudOnly: false,
          filePath: entity.path,
        ),
      );
    }
    return results;
  }

  Future<VideoItem?> importVideoFromFiles() async {
    final picked = await FilePicker.platform.pickFiles(
      type: FileType.video,
      allowMultiple: false,
    );
    if (picked == null || picked.files.isEmpty) return null;
    final srcPath = picked.files.single.path;
    if (srcPath == null) return null;

    final dir = await StorageService.importedVideoDir;
    final baseName = p.basenameWithoutExtension(srcPath);
    final ext = p.extension(srcPath).replaceFirst('.', '');
    final destPath = await StorageService.uniqueFilePath(
      dir,
      baseName,
      ext.isEmpty ? 'mp4' : ext,
    );
    final copied = await File(srcPath).copy(destPath);
    final stat = await copied.stat();
    return VideoItem(
      id: 'file:${copied.path}',
      title: p.basename(copied.path),
      duration: Duration.zero,
      sizeBytes: stat.size,
      createdAt: stat.modified,
      source: VideoSource.importedFile,
      isIcloudOnly: false,
      filePath: copied.path,
    );
  }

  /// Ensures a video (including iCloud-only assets) is downloaded locally before playback or conversion.
  Future<File?> resolveLocalFile(
    VideoItem item, {
    void Function(double progress)? onProgress,
  }) async {
    if (item.filePath != null && await File(item.filePath!).exists()) {
      onProgress?.call(1.0);
      return File(item.filePath!);
    }

    final asset = item.asset;
    if (asset == null) return null;

    final progressHandler = PMProgressHandler();
    StreamSubscription<PMProgressState>? sub;
    if (onProgress != null) {
      sub = progressHandler.stream.listen((state) {
        onProgress(state.progress.clamp(0.0, 1.0));
      });
    }

    try {
      final file = await asset.loadFile(
        isOrigin: true,
        withSubtype: true,
        progressHandler: progressHandler,
      );
      onProgress?.call(1.0);
      return file;
    } catch (e, st) {
      AppLogger.error('Failed downloading iCloud video ${item.id}', e, st);
      rethrow;
    } finally {
      await sub?.cancel();
    }
  }
}
