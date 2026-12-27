import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:path_provider/path_provider.dart';

import '../constants/app_constants.dart';
import 'tables.dart';

part 'app_database.drift.dart';

@DriftDatabase(
  tables: [
    WatchProgressEntries,
    UrlHistoryEntries,
    M3uPlaylists,
    M3uChannels,
    FavoriteChannels,
    RecentChannels,
    AudioLibraryItems,
    AudioPlaylists,
    AudioPlaylistEntries,
    ConversionRecords,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  @override
  int get schemaVersion => 1;

  static QueryExecutor _openConnection() {
    return driftDatabase(
      name: AppConstants.databaseName,
      // Application Support is NOT visible in the Files app (Documents is).
      native: const DriftNativeOptions(databaseDirectory: getApplicationSupportDirectory),
    );
  }

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) => m.createAll(),
        onUpgrade: (m, from, to) async {
          // Future schema migrations go here.
        },
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON');
          await customStatement('PRAGMA journal_mode = WAL');
        },
      );

  // ---------------------------------------------------------------------------
  // Watch progress (resume playback)
  // ---------------------------------------------------------------------------

  Future<WatchProgressRow?> progressFor(String key) =>
      (select(watchProgressEntries)..where((t) => t.mediaKey.equals(key))).getSingleOrNull();

  Future<void> saveProgress(String key, Duration position, Duration duration) {
    return into(watchProgressEntries).insertOnConflictUpdate(
      WatchProgressEntriesCompanion.insert(
        mediaKey: key,
        positionMs: position.inMilliseconds,
        durationMs: Value(duration.inMilliseconds),
        updatedAt: DateTime.now(),
      ),
    );
  }

  Future<void> clearProgress(String key) =>
      (delete(watchProgressEntries)..where((t) => t.mediaKey.equals(key))).go();
}
