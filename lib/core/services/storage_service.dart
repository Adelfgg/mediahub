import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

abstract final class StorageService {
  static Future<Directory> get convertedAudioDir async {
    final docs = await getApplicationDocumentsDirectory();
    final dir = Directory(p.join(docs.path, 'Converted'));
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  static Future<Directory> get importedAudioDir async {
    final docs = await getApplicationDocumentsDirectory();
    final dir = Directory(p.join(docs.path, 'ImportedAudio'));
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  static Future<Directory> get importedVideoDir async {
    final docs = await getApplicationDocumentsDirectory();
    final dir = Directory(p.join(docs.path, 'ImportedVideos'));
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  static Future<Directory> get subtitlesDir async {
    final docs = await getApplicationDocumentsDirectory();
    final dir = Directory(p.join(docs.path, 'Subtitles'));
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  static Future<void> ensureDirectories() async {
    await Future.wait([
      convertedAudioDir,
      importedAudioDir,
      importedVideoDir,
      subtitlesDir,
    ]);
  }

  static Future<String> uniqueFilePath(
    Directory dir,
    String baseName,
    String extension,
  ) async {
    final sanitized = baseName
        .replaceAll(RegExp(r'[^a-zA-Z0-9\u0600-\u06FF _\-.]'), '_')
        .trim();
    final cleanBase = sanitized.isEmpty ? 'mediahub_audio' : sanitized;
    var candidate = p.join(dir.path, '$cleanBase.$extension');
    var index = 1;
    while (await File(candidate).exists()) {
      candidate = p.join(dir.path, '${cleanBase}_$index.$extension');
      index++;
    }
    return candidate;
  }

  static Future<int> calculateDirectoryBytes(Directory dir) async {
    if (!await dir.exists()) return 0;
    var total = 0;
    await for (final entity in dir.list(recursive: true, followLinks: false)) {
      if (entity is File) {
        total += await entity.length();
      }
    }
    return total;
  }

  static Future<StorageUsageSnapshot> getStorageUsage() async {
    final converted = await calculateDirectoryBytes(await convertedAudioDir);
    final importedAudio = await calculateDirectoryBytes(await importedAudioDir);
    final importedVideos = await calculateDirectoryBytes(await importedVideoDir);
    final temp = await calculateDirectoryBytes(await getTemporaryDirectory());
    return StorageUsageSnapshot(
      convertedAudioBytes: converted,
      importedAudioBytes: importedAudio,
      importedVideosBytes: importedVideos,
      cacheBytes: temp,
    );
  }

  static Future<void> clearTempCache() async {
    final tempDir = await getTemporaryDirectory();
    if (!await tempDir.exists()) return;
    await for (final entity in tempDir.list(followLinks: false)) {
      try {
        await entity.delete(recursive: true);
      } catch (_) {
        // Ignore locked temporary files currently in use by iOS.
      }
    }
  }
}

class StorageUsageSnapshot {
  const StorageUsageSnapshot({
    required this.convertedAudioBytes,
    required this.importedAudioBytes,
    required this.importedVideosBytes,
    required this.cacheBytes,
  });

  final int convertedAudioBytes;
  final int importedAudioBytes;
  final int importedVideosBytes;
  final int cacheBytes;

  int get totalBytes =>
      convertedAudioBytes + importedAudioBytes + importedVideosBytes + cacheBytes;
}
