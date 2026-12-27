import 'dart:io';

import 'package:drift/drift.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path/path.dart' as p;
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/db/app_database.dart';
import '../../../core/logging/app_logger.dart';
import '../../../core/providers/core_providers.dart';
import '../../../core/utils/file_utils.dart';
import '../domain/audio_track.dart';

part 'audio_library_repository.g.dart';

@Riverpod(keepAlive: true)
AudioLibraryRepository audioLibraryRepository(Ref ref) =>
    AudioLibraryRepository(ref.watch(appDatabaseProvider));

class AudioLibraryRepository {
  AudioLibraryRepository(this._db);
  final AppDatabase _db;

  /// Watches all app-owned audio files (converted + imported).
  Stream<List<AudioTrack>> watchLibrary() {
    return (_db.select(_db.audioLibraryItems)
          ..orderBy([(t) => OrderingTerm.desc(t.addedAt)]))
        .watch()
        .map((rows) => rows.map(_rowToTrack).toList());
  }

  AudioTrack _rowToTrack(AudioLibraryRow row) {
    final absPath = FileUtils.resolve(row.relativePath);
    return AudioTrack(
      id: 'file:${row.relativePath}',
      uri: Uri.file(absPath).toString(),
      title: row.title,
      artist: row.artist,
      album: row.album,
      duration: Duration(milliseconds: row.durationMs),
      sizeBytes: row.sizeBytes,
      format: row.format,
      source: row.source == 'converted' ? AudioTrackSource.converted : AudioTrackSource.imported,
      isAvailable: File(absPath).existsSync(),
      localPath: absPath,
      addedAt: row.addedAt,
      dbId: row.id,
    );
  }

  /// Syncs `Documents/Converted` and `Documents/Imported Audio` with the database
  /// so files dropped in via the iOS Files app show up automatically.
  Future<void> syncFromDisk() async {
    final existingRows = await _db.select(_db.audioLibraryItems).get();
    final existingByPath = {for (final r in existingRows) r.relativePath: r};
    final foundPaths = <String>{};

    Future<void> scan(Directory dir, String source) async {
      if (!dir.existsSync()) return;
      await for (final entity in dir.list(followLinks: false)) {
        if (entity is! File || !FileUtils.isAudio(entity.path)) continue;
        final rel = FileUtils.toRelative(entity.path);
        foundPaths.add(rel);
        if (existingByPath.containsKey(rel)) continue;
        try {
          final stat = await entity.stat();
          await _db.into(_db.audioLibraryItems).insertOnConflictUpdate(
                AudioLibraryItemsCompanion.insert(
                  relativePath: rel,
                  title: p.basenameWithoutExtension(entity.path),
                  sizeBytes: Value(stat.size),
                  format: FileUtils.extensionOf(entity.path),
                  source: source,
                  addedAt: stat.modified,
                ),
              );
        } catch (e) {
          AppLogger.w('Failed to index audio file $rel', e);
        }
      }
    }

    await scan(FileUtils.convertedDir, 'converted');
    await scan(FileUtils.importedAudioDir, 'imported');

    // Prune DB rows whose files were deleted from the Files app.
    for (final row in existingRows) {
      if (!foundPaths.contains(row.relativePath)) {
        await (_db.delete(_db.audioLibraryItems)..where((t) => t.id.equals(row.id))).go();
      }
    }
  }

  Future<int> pickAndImport() async {
    final files = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: AppConstants.audioExtensions.toList(),
    );
    final paths = files.map((f) => f.path).whereType<String>().toList();
    return importFiles(paths);
  }

  Future<int> importFiles(List<String> paths) async {
    var count = 0;
    for (final rawPath in paths) {
      final src = File(rawPath);
      if (!src.existsSync() || !FileUtils.isAudio(rawPath)) continue;
      final copied = await FileUtils.copyInto(src, FileUtils.importedAudioDir);
      final stat = await copied.stat();
      final rel = FileUtils.toRelative(copied.path);
      await _db.into(_db.audioLibraryItems).insertOnConflictUpdate(
            AudioLibraryItemsCompanion.insert(
              relativePath: rel,
              title: p.basenameWithoutExtension(copied.path),
              sizeBytes: Value(stat.size),
              format: FileUtils.extensionOf(copied.path),
              source: 'imported',
              addedAt: DateTime.now(),
            ),
          );
      count++;
    }
    return count;
  }

  Future<void> renameTrack(AudioTrack track, String newName) async {
    final path = track.localPath;
    if (path == null) return;
    final file = File(path);
    if (!file.existsSync()) return;
    final ext = FileUtils.extensionOf(path);
    final target = FileUtils.uniqueFile(file.parent, newName, ext);
    final renamed = await file.rename(target.path);
    final newRel = FileUtils.toRelative(renamed.path);
    if (track.dbId != null) {
      await (_db.update(_db.audioLibraryItems)..where((t) => t.id.equals(track.dbId!))).write(
        AudioLibraryItemsCompanion(
          relativePath: Value(newRel),
          title: Value(p.basenameWithoutExtension(renamed.path)),
        ),
      );
    }
  }

  Future<void> deleteTrack(AudioTrack track) async {
    final path = track.localPath;
    if (path != null) {
      final file = File(path);
      if (file.existsSync()) await file.delete();
    }
    if (track.dbId != null) {
      await (_db.delete(_db.audioLibraryItems)..where((t) => t.id.equals(track.dbId!))).go();
    }
  }

  Future<void> shareTrack(AudioTrack track) async {
    if (track.localPath == null) return;
    await SharePlus.instance.share(
      ShareParams(files: [XFile(track.localPath!)], subject: track.title),
    );
  }

  // ----- User Playlists ------------------------------------------------------

  Stream<List<AudioPlaylistRow>> watchPlaylists() {
    return (_db.select(_db.audioPlaylists)
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
        .watch();
  }

  Future<int> createPlaylist(String name) {
    return _db.into(_db.audioPlaylists).insert(
          AudioPlaylistsCompanion.insert(
            name: name.trim(),
            createdAt: DateTime.now(),
          ),
        );
  }

  Future<void> renamePlaylist(int id, String newName) {
    return (_db.update(_db.audioPlaylists)..where((t) => t.id.equals(id))).write(
      AudioPlaylistsCompanion(name: Value(newName.trim())),
    );
  }

  Future<void> deletePlaylist(int id) {
    return (_db.delete(_db.audioPlaylists)..where((t) => t.id.equals(id))).go();
  }

  Stream<List<AudioPlaylistEntryRow>> watchPlaylistEntries(int playlistId) {
    return (_db.select(_db.audioPlaylistEntries)
          ..where((t) => t.playlistId.equals(playlistId))
          ..orderBy([(t) => OrderingTerm.asc(t.sortIndex)]))
        .watch();
  }

  Future<void> addTrackToPlaylist(int playlistId, AudioTrack track) async {
    final existing = await (_db.select(_db.audioPlaylistEntries)
          ..where((t) => t.playlistId.equals(playlistId)))
        .get();
    final nextIndex = existing.isEmpty
        ? 0
        : existing.map((e) => e.sortIndex).reduce((a, b) => a > b ? a : b) + 1;
    await _db.into(_db.audioPlaylistEntries).insert(
          AudioPlaylistEntriesCompanion.insert(
            playlistId: playlistId,
            trackUri: track.id,
            title: track.title,
            artist: Value(track.artist),
            durationMs: Value(track.duration.inMilliseconds),
            sortIndex: nextIndex,
          ),
        );
  }

  Future<void> removePlaylistEntry(int entryId) {
    return (_db.delete(_db.audioPlaylistEntries)..where((t) => t.id.equals(entryId))).go();
  }

  Future<void> reorderPlaylistEntries(int playlistId, List<AudioPlaylistEntryRow> entries) async {
    await _db.transaction(() async {
      for (var i = 0; i < entries.length; i++) {
        await (_db.update(_db.audioPlaylistEntries)..where((t) => t.id.equals(entries[i].id)))
            .write(AudioPlaylistEntriesCompanion(sortIndex: Value(i)));
      }
    });
  }
}
