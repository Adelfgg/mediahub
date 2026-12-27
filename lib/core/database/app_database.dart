import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

part 'app_database.g.dart';

class M3uPlaylists extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  TextColumn get source => text()(); // URL or local file path
  BoolColumn get isLocalFile => boolean().withDefault(const Constant(false))();
  IntColumn get channelCount => integer().withDefault(const Constant(0))();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
}

class StreamChannels extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get playlistId =>
      integer().references(M3uPlaylists, #id, onDelete: KeyAction.cascade)();
  TextColumn get tvgId => text().nullable()();
  TextColumn get tvgName => text().nullable()();
  TextColumn get name => text()();
  TextColumn get logoUrl => text().nullable()();
  TextColumn get groupTitle => text().withDefault(const Constant('Uncategorized'))();
  TextColumn get streamUrl => text()();
  TextColumn get userAgent => text().nullable()();
  TextColumn get referer => text().nullable()();
  BoolColumn get isFavorite => boolean().withDefault(const Constant(false))();
  DateTimeColumn get lastWatchedAt => dateTime().nullable()();
}

class StreamUrlHistory extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get url => text().unique()();
  TextColumn get title => text().nullable()();
  TextColumn get userAgent => text().nullable()();
  TextColumn get referer => text().nullable()();
  DateTimeColumn get playedAt => dateTime().withDefault(currentDateAndTime)();
}

class XtreamAccountRecords extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get label => text()();
  TextColumn get serverUrl => text()();
  TextColumn get username => text()();
  TextColumn get secretKeyRef => text()(); // Points to password in FlutterSecureStorage
  TextColumn get status => text().nullable()();
  DateTimeColumn get expiresAt => dateTime().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

class ConversionRecords extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get sourceName => text()();
  TextColumn get outputPath => text()();
  TextColumn get format => text()();
  IntColumn get bitrateKbps => integer()();
  IntColumn get sampleRateHz => integer()();
  IntColumn get fileSizeBytes => integer().withDefault(const Constant(0))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

class PlaybackPositions extends Table {
  TextColumn get mediaKey => text()();
  IntColumn get positionMs => integer()();
  IntColumn get durationMs => integer()();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {mediaKey};
}

@DriftDatabase(
  tables: [
    M3uPlaylists,
    StreamChannels,
    StreamUrlHistory,
    XtreamAccountRecords,
    ConversionRecords,
    PlaybackPositions,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 1;

  static QueryExecutor _openConnection() {
    return driftDatabase(name: 'mediahub_db');
  }

  // --- Playback Resume Positions ---
  Future<void> savePlaybackPosition({
    required String mediaKey,
    required int positionMs,
    required int durationMs,
  }) async {
    await into(playbackPositions).insertOnConflictUpdate(
      PlaybackPositionsCompanion.insert(
        mediaKey: mediaKey,
        positionMs: positionMs,
        durationMs: durationMs,
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  Future<PlaybackPosition?> getPlaybackPosition(String mediaKey) {
    return (select(playbackPositions)
          ..where((t) => t.mediaKey.equals(mediaKey)))
        .getSingleOrNull();
  }

  // --- Direct Stream URL History ---
  Stream<List<StreamUrlHistoryData>> watchUrlHistory() {
    return (select(streamUrlHistory)
          ..orderBy([(t) => OrderingTerm.desc(t.playedAt)])
          ..limit(40))
        .watch();
  }

  Future<void> upsertUrlHistory({
    required String url,
    String? title,
    String? userAgent,
    String? referer,
  }) async {
    await into(streamUrlHistory).insertOnConflictUpdate(
      StreamUrlHistoryCompanion.insert(
        url: url,
        title: Value(title),
        userAgent: Value(userAgent),
        referer: Value(referer),
        playedAt: Value(DateTime.now()),
      ),
    );
  }

  Future<void> deleteUrlHistory(int id) async {
    await (delete(streamUrlHistory)..where((t) => t.id.equals(id))).go();
  }

  // --- M3U Playlists & Channels (Batch insert for 10,000+ channels) ---
  Stream<List<M3uPlaylist>> watchPlaylists() {
    return (select(m3uPlaylists)
          ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)]))
        .watch();
  }

  Future<int> savePlaylistWithChannels({
    required String name,
    required String source,
    required bool isLocalFile,
    required List<StreamChannelsCompanion> channels,
  }) async {
    return transaction(() async {
      final playlistId = await into(m3uPlaylists).insert(
        M3uPlaylistsCompanion.insert(
          name: name,
          source: source,
          isLocalFile: Value(isLocalFile),
          channelCount: Value(channels.length),
        ),
      );
      await batch((b) {
        b.insertAll(
          streamChannels,
          channels
              .map((c) => c.copyWith(playlistId: Value(playlistId)))
              .toList(),
        );
      });
      return playlistId;
    });
  }

  Future<void> replacePlaylistChannels({
    required int playlistId,
    required List<StreamChannelsCompanion> channels,
  }) async {
    await transaction(() async {
      await (delete(streamChannels)
            ..where((t) => t.playlistId.equals(playlistId)))
          .go();
      await batch((b) {
        b.insertAll(
          streamChannels,
          channels
              .map((c) => c.copyWith(playlistId: Value(playlistId)))
              .toList(),
        );
      });
      await (update(m3uPlaylists)..where((t) => t.id.equals(playlistId))).write(
        M3uPlaylistsCompanion(
          channelCount: Value(channels.length),
          updatedAt: Value(DateTime.now()),
        ),
      );
    });
  }

  Future<void> deletePlaylist(int playlistId) async {
    await (delete(m3uPlaylists)..where((t) => t.id.equals(playlistId))).go();
  }

  Future<List<String>> getGroupsForPlaylist(int playlistId) async {
    final query = selectOnly(streamChannels, distinct: true)
      ..addColumns([streamChannels.groupTitle])
      ..where(streamChannels.playlistId.equals(playlistId))
      ..orderBy([OrderingTerm.asc(streamChannels.groupTitle)]);
    final rows = await query.get();
    return rows
        .map((r) => r.read(streamChannels.groupTitle) ?? 'Uncategorized')
        .toList();
  }

  Future<List<StreamChannel>> queryChannels({
    required int playlistId,
    String? group,
    String? search,
    bool favoritesOnly = false,
    bool recentlyWatchedOnly = false,
    int limit = 250,
    int offset = 0,
  }) {
    final q = select(streamChannels)
      ..where((t) => t.playlistId.equals(playlistId));
    if (group != null && group.isNotEmpty) {
      q.where((t) => t.groupTitle.equals(group));
    }
    if (search != null && search.trim().isNotEmpty) {
      final pattern = '%${search.trim()}%';
      q.where((t) => t.name.like(pattern) | t.groupTitle.like(pattern));
    }
    if (favoritesOnly) {
      q.where((t) => t.isFavorite.equals(true));
    }
    if (recentlyWatchedOnly) {
      q.where((t) => t.lastWatchedAt.isNotNull());
      q.orderBy([(t) => OrderingTerm.desc(t.lastWatchedAt)]);
    } else {
      q.orderBy([(t) => OrderingTerm.asc(t.id)]);
    }
    q.limit(limit, offset: offset);
    return q.get();
  }

  Future<void> toggleChannelFavorite(int channelId, bool isFavorite) async {
    await (update(streamChannels)..where((t) => t.id.equals(channelId)))
        .write(StreamChannelsCompanion(isFavorite: Value(isFavorite)));
  }

  Future<void> markChannelWatched(int channelId) async {
    await (update(streamChannels)..where((t) => t.id.equals(channelId))).write(
      StreamChannelsCompanion(lastWatchedAt: Value(DateTime.now())),
    );
  }

  // --- Xtream Accounts ---
  Stream<List<XtreamAccountRecord>> watchXtreamAccounts() {
    return (select(xtreamAccountRecords)
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
        .watch();
  }

  Future<int> insertXtreamAccount(XtreamAccountRecordsCompanion entry) {
    return into(xtreamAccountRecords).insert(entry);
  }

  Future<void> deleteXtreamAccount(int id) async {
    await (delete(xtreamAccountRecords)..where((t) => t.id.equals(id))).go();
  }

  // --- Conversion History ---
  Future<void> insertConversionRecord(ConversionRecordsCompanion entry) async {
    await into(conversionRecords).insert(entry);
  }

  Stream<List<ConversionRecord>> watchConversionRecords() {
    return (select(conversionRecords)
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
        .watch();
  }
}

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});
