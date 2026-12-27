import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../constants/app_constants.dart';

/// File-system helpers.
///
/// IMPORTANT: on iOS the absolute path of the app container changes on every
/// reinstall / re-sign (which happens every 7 days with a free Apple ID), so we
/// always persist paths RELATIVE to the Documents directory and resolve them at
/// runtime with [FileUtils.resolve].
abstract final class FileUtils {
  static Directory? _documents;
  static Directory? _support;

  static Future<void> init() async {
    _documents = await getApplicationDocumentsDirectory();
    _support = await getApplicationSupportDirectory();
    for (final dir in [
      convertedDir,
      importedAudioDir,
      importedVideosDir,
      playlistsDir,
      subtitlesDir,
      artworkDir,
    ]) {
      if (!dir.existsSync()) dir.createSync(recursive: true);
    }
  }

  static Directory get documents {
    final d = _documents;
    if (d == null) throw StateError('FileUtils.init() was not called');
    return d;
  }

  static Directory get support {
    final d = _support;
    if (d == null) throw StateError('FileUtils.init() was not called');
    return d;
  }

  static Directory get convertedDir => Directory(p.join(documents.path, AppConstants.convertedFolder));
  static Directory get importedAudioDir =>
      Directory(p.join(documents.path, AppConstants.importedAudioFolder));
  static Directory get importedVideosDir =>
      Directory(p.join(documents.path, AppConstants.importedVideosFolder));
  static Directory get playlistsDir => Directory(p.join(documents.path, AppConstants.playlistsFolder));
  static Directory get subtitlesDir => Directory(p.join(support.path, AppConstants.subtitlesFolder));
  static Directory get artworkDir => Directory(p.join(support.path, AppConstants.artworkFolder));

  /// Absolute -> path relative to Documents (or unchanged if outside Documents).
  static String toRelative(String absolutePath) {
    final docs = documents.path;
    if (p.isWithin(docs, absolutePath)) return p.relative(absolutePath, from: docs);
    return absolutePath;
  }

  /// Relative (to Documents) -> absolute.
  static String resolve(String storedPath) {
    if (p.isAbsolute(storedPath)) return storedPath;
    return p.join(documents.path, storedPath);
  }

  static String extensionOf(String path) => p.extension(path).replaceFirst('.', '').toLowerCase();

  static String baseNameWithoutExtension(String path) => p.basenameWithoutExtension(path);

  static bool isVideo(String path) => AppConstants.videoExtensions.contains(extensionOf(path));
  static bool isAudio(String path) => AppConstants.audioExtensions.contains(extensionOf(path));
  static bool isPlaylist(String path) => AppConstants.playlistExtensions.contains(extensionOf(path));
  static bool isSubtitle(String path) => AppConstants.subtitleExtensions.contains(extensionOf(path));

  /// Removes characters that are illegal in iOS / FAT file names.
  static String sanitizeFileName(String name) {
    var cleaned = name.replaceAll(RegExp(r'[\\/:*?"<>|\x00-\x1F]'), '_').trim();
    cleaned = cleaned.replaceAll(RegExp(r'\s+'), ' ');
    if (cleaned.startsWith('.')) cleaned = cleaned.substring(1);
    if (cleaned.isEmpty) cleaned = 'file';
    if (cleaned.length > 120) cleaned = cleaned.substring(0, 120);
    return cleaned;
  }

  /// Returns a non-existing file `dir/base.ext`, `dir/base (1).ext`, ...
  static File uniqueFile(Directory dir, String baseName, String extension) {
    final base = sanitizeFileName(baseName);
    final ext = extension.startsWith('.') ? extension.substring(1) : extension;
    var candidate = File(p.join(dir.path, '$base.$ext'));
    var i = 1;
    while (candidate.existsSync()) {
      candidate = File(p.join(dir.path, '$base ($i).$ext'));
      i++;
    }
    return candidate;
  }

  /// Copies [source] into [dir] with a unique name and returns the new file.
  static Future<File> copyInto(File source, Directory dir, {String? newBaseName}) async {
    if (!dir.existsSync()) await dir.create(recursive: true);
    final target = uniqueFile(
      dir,
      newBaseName ?? p.basenameWithoutExtension(source.path),
      extensionOf(source.path).isEmpty ? 'bin' : extensionOf(source.path),
    );
    return source.copy(target.path);
  }

  /// Moves [source] into [dir] (copy+delete fallback across volumes).
  static Future<File> moveInto(File source, Directory dir, {String? newBaseName}) async {
    final target = uniqueFile(
      dir,
      newBaseName ?? p.basenameWithoutExtension(source.path),
      extensionOf(source.path),
    );
    try {
      return await source.rename(target.path);
    } on FileSystemException {
      final copied = await source.copy(target.path);
      await source.delete();
      return copied;
    }
  }

  /// Recursively computes the size of [dir] in bytes.
  static Future<int> directorySize(Directory dir) async {
    if (!dir.existsSync()) return 0;
    var total = 0;
    await for (final entity in dir.list(recursive: true, followLinks: false)) {
      if (entity is File) {
        try {
          total += await entity.length();
        } on FileSystemException {
          // File vanished while iterating – ignore.
        }
      }
    }
    return total;
  }

  /// Deletes everything inside [dir] but keeps the directory itself.
  static Future<void> clearDirectory(Directory dir) async {
    if (!dir.existsSync()) return;
    await for (final entity in dir.list(followLinks: false)) {
      try {
        await entity.delete(recursive: true);
      } on FileSystemException {
        // Ignore files in use.
      }
    }
  }
}
