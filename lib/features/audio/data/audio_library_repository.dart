import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:path/path.dart' as p;

import '../../../core/services/storage_service.dart';
import '../domain/audio_track.dart';

class AudioLibraryRepository {
  static const _supportedAudioExts = {
    '.m4a',
    '.mp3',
    '.wav',
    '.aac',
    '.flac',
    '.opus',
    '.ogg',
  };

  Future<List<AudioTrack>> listMyAudio() async {
    final convertedDir = await StorageService.convertedAudioDir;
    final importedDir = await StorageService.importedAudioDir;

    final tracks = <AudioTrack>[];
    tracks.addAll(await _scanDir(convertedDir, AudioOrigin.converted));
    tracks.addAll(await _scanDir(importedDir, AudioOrigin.imported));
    tracks.sort(
      (a, b) => (b.modifiedAt ?? DateTime(1970))
          .compareTo(a.modifiedAt ?? DateTime(1970)),
    );
    return tracks;
  }

  Future<List<AudioTrack>> _scanDir(Directory dir, AudioOrigin origin) async {
    if (!await dir.exists()) return const [];
    final list = <AudioTrack>[];
    await for (final entity in dir.list(followLinks: false)) {
      if (entity is! File) continue;
      final ext = p.extension(entity.path).toLowerCase();
      if (!_supportedAudioExts.contains(ext)) continue;
      final stat = await entity.stat();
      list.add(
        AudioTrack(
          id: entity.path,
          title: p.basenameWithoutExtension(entity.path),
          artist: origin == AudioOrigin.converted
              ? 'Converted Audio'
              : 'Imported Audio',
          album: ext.replaceFirst('.', '').toUpperCase(),
          duration: Duration.zero,
          origin: origin,
          isAvailable: true,
          filePath: entity.path,
          sizeBytes: stat.size,
          modifiedAt: stat.modified,
        ),
      );
    }
    return list;
  }

  Future<List<AudioTrack>> importAudioFiles() async {
    final picked = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['mp3', 'm4a', 'wav', 'aac', 'flac', 'opus', 'ogg'],
      allowMultiple: true,
    );
    if (picked == null || picked.files.isEmpty) return const [];

    final dir = await StorageService.importedAudioDir;
    final imported = <AudioTrack>[];
    for (final file in picked.files) {
      final src = file.path;
      if (src == null) continue;
      final ext = p.extension(src).replaceFirst('.', '');
      final destPath = await StorageService.uniqueFilePath(
        dir,
        p.basenameWithoutExtension(src),
        ext.isEmpty ? 'm4a' : ext,
      );
      final copied = await File(src).copy(destPath);
      final stat = await copied.stat();
      imported.add(
        AudioTrack(
          id: copied.path,
          title: p.basenameWithoutExtension(copied.path),
          artist: 'Imported Audio',
          album: ext.toUpperCase(),
          duration: Duration.zero,
          origin: AudioOrigin.imported,
          isAvailable: true,
          filePath: copied.path,
          sizeBytes: stat.size,
          modifiedAt: stat.modified,
        ),
      );
    }
    return imported;
  }

  Future<void> renameAudioFile(String filePath, String newBaseName) async {
    final file = File(filePath);
    if (!await file.exists()) return;
    final dir = file.parent;
    final ext = p.extension(filePath).replaceFirst('.', '');
    final targetPath = await StorageService.uniqueFilePath(dir, newBaseName, ext);
    await file.rename(targetPath);
  }

  Future<void> deleteAudioFile(String filePath) async {
    final file = File(filePath);
    if (await file.exists()) {
      await file.delete();
    }
  }
}
