import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

/// Lightweight wrapper matching nullable/optional companion inputs.
class Value<T> {
  const Value(this.value);
  final T value;
}

class M3uPlaylist {
  const M3uPlaylist({
    required this.id,
    required this.name,
    required this.source,
    required this.isLocalFile,
    required this.channelCount,
    required this.updatedAt,
  });

  final int id;
  final String name;
  final String source;
  final bool isLocalFile;
  final int channelCount;
  final DateTime updatedAt;

  factory M3uPlaylist.fromMap(Map<String, Object?> map) {
    return M3uPlaylist(
      id: map['id']! as int,
      name: map['name']! as String,
      source: map['source']! as String,
      isLocalFile: (map['is_local_file'] as int? ?? 0) == 1,
      channelCount: map['channel_count'] as int? ?? 0,
      updatedAt: DateTime.fromMillisecondsSinceEpoch(
        map['updated_at'] as int? ?? 0,
      ),
    );
  }
}

class StreamChannel {
  const StreamChannel({
    required this.id,
    required this.playlistId,
    this.tvgId,
    this.tvgName,
    required this.name,
    this.logoUrl,
    required this.groupTitle,
    required this.streamUrl,
    this.userAgent,
    this.referer,
    required this.isFavorite,
    this.lastWatchedAt,
  });

  final int id;
  final int playlistId;
  final String? tvgId;
  final String? tvgName;
  final String name;
  final String? logoUrl;
  final String groupTitle;
  final String streamUrl;
  final String? userAgent;
  final String? referer;
  final bool isFavorite;
  final DateTime? lastWatchedAt;

  factory StreamChannel.fromMap(Map<String, Object?> map) {
    final watchedMs = map['last_watched_at'] as int?;
    return StreamChannel(
      id: map['id']! as int,
      playlistId: map['playlist_id']! as int,
      tvgId: map['tvg_id'] as String?,
      tvgName: map['tvg_name'] as String?,
      name: map['name']! as String,
      logoUrl: map['logo_url'] as String?,
      groupTitle: map['group_title'] as String? ?? 'Uncategorized',
      streamUrl: map['stream_url']! as String,
      userAgent: map['user_agent'] as String?,
      referer: map['referer'] as String?,
      isFavorite: (map['is_favorite'] as int? ?? 0) == 1,
      lastWatchedAt: watchedMs != null
          ? DateTime.fromMillisecondsSinceEpoch(watchedMs)
          : null,
    );
  }
}

class StreamUrlHistoryData {
  const StreamUrlHistoryData({
    required this.id,
    required this.url,
    this.title,
    this.userAgent,
    this.referer,
    required this.playedAt,
  });

  final int id;
  final String url;
  final String? title;
  final String? userAgent;
  final String? referer;
  final DateTime playedAt;

  factory StreamUrlHistoryData.fromMap(Map<String, Object?> map) {
    return StreamUrlHistoryData(
      id: map['id']! as int,
      url: map['url']! as String,
      title: map['title'] as String?,
      userAgent: map['user_agent'] as String?,
      referer: map['referer'] as String?,
      playedAt: DateTime.fromMillisecondsSinceEpoch(
        map['played_at'] as int? ?? 0,
      ),
    );
  }
}

class XtreamAccountRecord {
  const XtreamAccountRecord({
    required this.id,
    required this.label,
    required this.serverUrl,
    required this.username,
    required this.secretKeyRef,
    this.status,
    this.expiresAt,
    required this.createdAt,
  });

  final int id;
  final String label;
  final String serverUrl;
  final String username;
  final String secretKeyRef;
  final String? status;
  final DateTime? expiresAt;
  final DateTime createdAt;

  factory XtreamAccountRecord.fromMap(Map<String, Object?> map) {
    final expiresMs = map['expires_at'] as int?;
    return XtreamAccountRecord(
      id: map['id']! as int,
      label: map['label']! as String,
      serverUrl: map['server_url']! as String,
      username: map['username']! as String,
      secretKeyRef: map['secret_key_ref']! as String,
      status: map['status'] as String?,
      expiresAt: expiresMs != null
          ? DateTime.fromMillisecondsSinceEpoch(expiresMs)
          : null,
      createdAt: DateTime.fromMillisecondsSinceEpoch(
        map['created_at'] as int? ?? 0,
      ),
    );
  }
}

class ConversionRecord {
  const ConversionRecord({
    required this.id,
    required this.sourceName,
    required this.outputPath,
    required this.format,
    required this.bitrateKbps,
    required this.sampleRateHz,
    required this.fileSizeBytes,
    required this.createdAt,
  });

  final int id;
  final String sourceName;
  final String outputPath;
  final String format;
  final int bitrateKbps;
  final int sampleRateHz;
  final int fileSizeBytes;
  final DateTime createdAt;

  factory ConversionRecord.fromMap(Map<String, Object?> map) {
    return ConversionRecord(
      id: map['id']! as int,
      sourceName: map['source_name']! as String,
      outputPath: map['output_path']! as String,
      format: map['format']! as String,
      bitrateKbps: map['bitrate_kbps']! as int,
      sampleRateHz: map['sample_rate_hz']! as int,
      fileSizeBytes: map['file_size_bytes'] as int? ?? 0,
      createdAt: DateTime.fromMillisecondsSinceEpoch(
        map['created_at'] as int? ?? 0,
      ),
    );
  }
}

class PlaybackPosition {
  const PlaybackPosition({
    required this.mediaKey,
    required this.positionMs,
    required this.durationMs,
    required this.updatedAt,
  });

  final String mediaKey;
  final int positionMs;
  final int durationMs;
  final DateTime updatedAt;

  factory PlaybackPosition.fromMap(Map<String, Object?> map) {
    return PlaybackPosition(
      mediaKey: map['media_key']! as String,
      positionMs: map['position_ms']! as int,
      durationMs: map['duration_ms']! as int,
      updatedAt: DateTime.fromMillisecondsSinceEpoch(
        map['updated_at'] as int? ?? 0,
      ),
    );
  }
}

class StreamChannelsCompanion {
  const StreamChannelsCompanion.insert({
    required this.playlistId,
    this.tvgId = const Value(null),
    this.tvgName = const Value(null),
    required this.name,
    this.logoUrl = const Value(null),
    this.groupTitle = const Value('Uncategorized'),
    required this.streamUrl,
    this.userAgent = const Value(null),
    this.referer = const Value(null),
  });

  final int playlistId;
  final Value<String?> tvgId;
  final Value<String?> tvgName;
  final String name;
  final Value<String?> logoUrl;
  final Value<String> groupTitle;
  final String streamUrl;
  final Value<String?> userAgent;
  final Value<String?> referer;

  Map<String, Object?> toInsertMap(int targetPlaylistId) {
    return {
      'playlist_id': targetPlaylistId,
      'tvg_id': tvgId.value,
      'tvg_name': tvgName.value,
      'name': name,
      'logo_url': logoUrl.value,
      'group_title': groupTitle.value,
      'stream_url': streamUrl,
      'user_agent': userAgent.value,
      'referer': referer.value,
      'is_favorite': 0,
      'last_watched_at': null,
    };
  }
}

class XtreamAccountRecordsCompanion {
  const XtreamAccountRecordsCompanion.insert({
    required this.label,
    required this.serverUrl,
    required this.username,
    required this.secretKeyRef,
    this.status = const Value(null),
    this.expiresAt = const Value(null),
  });

  final String label;
  final String serverUrl;
  final String username;
  final String secretKeyRef;
  final Value<String?> status;
  final Value<DateTime?> expiresAt;
}

class ConversionRecordsCompanion {
  const ConversionRecordsCompanion.insert({
    required this.sourceName,
    required this.outputPath,
    required this.format,
    required this.bitrateKbps,
    required this.sampleRateHz,
    this.fileSizeBytes = const Value(0),
  });

  final String sourceName;
  final String outputPath;
  final String format;
  final int bitrateKbps;
  final int sampleRateHz;
  final Value<int> fileSizeBytes;
}

class AppDatabase {
  Database? _db;
  Future<Database>? _opening;

  final _urlHistoryChanges = StreamController<void>.broadcast();
  final _playlistsChanges = StreamController<void>.broadcast();
  final _xtreamChanges = StreamController<void>.broadcast();
  final _conversionsChanges = StreamController<void>.broadcast();

  Future<Database> _getDb() async {
    if (_db != null) return _db!;
    _opening ??= _openConnection();
    _db = await _opening!;
    return _db!;
  }

  Future<Database> _openConnection() async {
    final dbDir = await getDatabasesPath();
    final dbPath = p.join(dbDir, 'mediahub_db.sqlite');
    return openDatabase(
      dbPath,
      version: 1,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE m3u_playlists (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            source TEXT NOT NULL,
            is_local_file INTEGER NOT NULL DEFAULT 0,
            channel_count INTEGER NOT NULL DEFAULT 0,
            updated_at INTEGER NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE stream_channels (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            playlist_id INTEGER NOT NULL REFERENCES m3u_playlists(id) ON DELETE CASCADE,
            tvg_id TEXT,
            tvg_name TEXT,
            name TEXT NOT NULL,
            logo_url TEXT,
            group_title TEXT NOT NULL DEFAULT 'Uncategorized',
            stream_url TEXT NOT NULL,
            user_agent TEXT,
            referer TEXT,
            is_favorite INTEGER NOT NULL DEFAULT 0,
            last_watched_at INTEGER
          )
        ''');
        await db.execute(
          'CREATE INDEX idx_channels_playlist ON stream_channels(playlist_id)',
        );
        await db.execute(
          'CREATE INDEX idx_channels_group ON stream_channels(playlist_id, group_title)',
        );
        await db.execute(
          'CREATE INDEX idx_channels_fav ON stream_channels(playlist_id, is_favorite)',
        );
        await db.execute(
          'CREATE INDEX idx_channels_watched ON stream_channels(playlist_id, last_watched_at)',
        );

        await db.execute('''
          CREATE TABLE stream_url_history (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            url TEXT NOT NULL UNIQUE,
            title TEXT,
            user_agent TEXT,
            referer TEXT,
            played_at INTEGER NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE xtream_account_records (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            label TEXT NOT NULL,
            server_url TEXT NOT NULL,
            username TEXT NOT NULL,
            secret_key_ref TEXT NOT NULL,
            status TEXT,
            expires_at INTEGER,
            created_at INTEGER NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE conversion_records (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            source_name TEXT NOT NULL,
            output_path TEXT NOT NULL,
            format TEXT NOT NULL,
            bitrate_kbps INTEGER NOT NULL,
            sample_rate_hz INTEGER NOT NULL,
            file_size_bytes INTEGER NOT NULL DEFAULT 0,
            created_at INTEGER NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE playback_positions (
            media_key TEXT PRIMARY KEY,
            position_ms INTEGER NOT NULL,
            duration_ms INTEGER NOT NULL,
            updated_at INTEGER NOT NULL
          )
        ''');
      },
    );
  }

  Stream<T> _watch<T>(
    StreamController<void> controller,
    Future<T> Function() loader,
  ) async* {
    yield await loader();
    await for (final _ in controller.stream) {
      yield await loader();
    }
  }

  void _notify(StreamController<void> controller) {
    if (!controller.isClosed) {
      controller.add(null);
    }
  }

  Future<void> close() async {
    await _urlHistoryChanges.close();
    await _playlistsChanges.close();
    await _xtreamChanges.close();
    await _conversionsChanges.close();
    await _db?.close();
    _db = null;
    _opening = null;
  }

  // --- Playback Resume Positions ---
  Future<void> savePlaybackPosition({
    required String mediaKey,
    required int positionMs,
    required int durationMs,
  }) async {
    final db = await _getDb();
    await db.insert(
      'playback_positions',
      {
        'media_key': mediaKey,
        'position_ms': positionMs,
        'duration_ms': durationMs,
        'updated_at': DateTime.now().millisecondsSinceEpoch,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<PlaybackPosition?> getPlaybackPosition(String mediaKey) async {
    final db = await _getDb();
    final rows = await db.query(
      'playback_positions',
      where: 'media_key = ?',
      whereArgs: [mediaKey],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return PlaybackPosition.fromMap(rows.first);
  }

  // --- Direct Stream URL History ---
  Stream<List<StreamUrlHistoryData>> watchUrlHistory() {
    return _watch(_urlHistoryChanges, () async {
      final db = await _getDb();
      final rows = await db.query(
        'stream_url_history',
        orderBy: 'played_at DESC',
        limit: 40,
      );
      return rows.map(StreamUrlHistoryData.fromMap).toList();
    });
  }

  Future<void> upsertUrlHistory({
    required String url,
    String? title,
    String? userAgent,
    String? referer,
  }) async {
    final db = await _getDb();
    await db.insert(
      'stream_url_history',
      {
        'url': url,
        'title': title,
        'user_agent': userAgent,
        'referer': referer,
        'played_at': DateTime.now().millisecondsSinceEpoch,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    _notify(_urlHistoryChanges);
  }

  Future<void> deleteUrlHistory(int id) async {
    final db = await _getDb();
    await db.delete('stream_url_history', where: 'id = ?', whereArgs: [id]);
    _notify(_urlHistoryChanges);
  }

  // --- M3U Playlists & Channels (Batch insert for 10,000+ channels) ---
  Stream<List<M3uPlaylist>> watchPlaylists() {
    return _watch(_playlistsChanges, () async {
      final db = await _getDb();
      final rows = await db.query(
        'm3u_playlists',
        orderBy: 'updated_at DESC',
      );
      return rows.map(M3uPlaylist.fromMap).toList();
    });
  }

  Future<int> savePlaylistWithChannels({
    required String name,
    required String source,
    required bool isLocalFile,
    required List<StreamChannelsCompanion> channels,
  }) async {
    final db = await _getDb();
    final playlistId = await db.transaction<int>((txn) async {
      final id = await txn.insert('m3u_playlists', {
        'name': name,
        'source': source,
        'is_local_file': isLocalFile ? 1 : 0,
        'channel_count': channels.length,
        'updated_at': DateTime.now().millisecondsSinceEpoch,
      });

      final batch = txn.batch();
      for (final ch in channels) {
        batch.insert('stream_channels', ch.toInsertMap(id));
      }
      await batch.commit(noResult: true);
      return id;
    });

    _notify(_playlistsChanges);
    return playlistId;
  }

  Future<void> replacePlaylistChannels({
    required int playlistId,
    required List<StreamChannelsCompanion> channels,
  }) async {
    final db = await _getDb();
    await db.transaction((txn) async {
      await txn.delete(
        'stream_channels',
        where: 'playlist_id = ?',
        whereArgs: [playlistId],
      );
      final batch = txn.batch();
      for (final ch in channels) {
        batch.insert('stream_channels', ch.toInsertMap(playlistId));
      }
      await batch.commit(noResult: true);
      await txn.update(
        'm3u_playlists',
        {
          'channel_count': channels.length,
          'updated_at': DateTime.now().millisecondsSinceEpoch,
        },
        where: 'id = ?',
        whereArgs: [playlistId],
      );
    });
    _notify(_playlistsChanges);
  }

  Future<void> deletePlaylist(int playlistId) async {
    final db = await _getDb();
    await db.delete(
      'm3u_playlists',
      where: 'id = ?',
      whereArgs: [playlistId],
    );
    _notify(_playlistsChanges);
  }

  Future<List<String>> getGroupsForPlaylist(int playlistId) async {
    final db = await _getDb();
    final rows = await db.rawQuery(
      'SELECT DISTINCT group_title FROM stream_channels WHERE playlist_id = ? ORDER BY group_title ASC',
      [playlistId],
    );
    return rows
        .map((r) => (r['group_title'] as String?) ?? 'Uncategorized')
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
  }) async {
    final db = await _getDb();
    final whereParts = <String>['playlist_id = ?'];
    final whereArgs = <Object?>[playlistId];

    if (group != null && group.isNotEmpty) {
      whereParts.add('group_title = ?');
      whereArgs.add(group);
    }
    if (search != null && search.trim().isNotEmpty) {
      final pattern = '%${search.trim()}%';
      whereParts.add('(name LIKE ? OR group_title LIKE ?)');
      whereArgs.add(pattern);
      whereArgs.add(pattern);
    }
    if (favoritesOnly) {
      whereParts.add('is_favorite = 1');
    }
    if (recentlyWatchedOnly) {
      whereParts.add('last_watched_at IS NOT NULL');
    }

    final rows = await db.query(
      'stream_channels',
      where: whereParts.join(' AND '),
      whereArgs: whereArgs,
      orderBy: recentlyWatchedOnly ? 'last_watched_at DESC' : 'id ASC',
      limit: limit,
      offset: offset,
    );
    return rows.map(StreamChannel.fromMap).toList();
  }

  Future<void> toggleChannelFavorite(int channelId, bool isFavorite) async {
    final db = await _getDb();
    await db.update(
      'stream_channels',
      {'is_favorite': isFavorite ? 1 : 0},
      where: 'id = ?',
      whereArgs: [channelId],
    );
  }

  Future<void> markChannelWatched(int channelId) async {
    final db = await _getDb();
    await db.update(
      'stream_channels',
      {'last_watched_at': DateTime.now().millisecondsSinceEpoch},
      where: 'id = ?',
      whereArgs: [channelId],
    );
  }

  // --- Xtream Accounts ---
  Stream<List<XtreamAccountRecord>> watchXtreamAccounts() {
    return _watch(_xtreamChanges, () async {
      final db = await _getDb();
      final rows = await db.query(
        'xtream_account_records',
        orderBy: 'created_at DESC',
      );
      return rows.map(XtreamAccountRecord.fromMap).toList();
    });
  }

  Future<int> insertXtreamAccount(XtreamAccountRecordsCompanion entry) async {
    final db = await _getDb();
    final id = await db.insert('xtream_account_records', {
      'label': entry.label,
      'server_url': entry.serverUrl,
      'username': entry.username,
      'secret_key_ref': entry.secretKeyRef,
      'status': entry.status.value,
      'expires_at': entry.expiresAt.value?.millisecondsSinceEpoch,
      'created_at': DateTime.now().millisecondsSinceEpoch,
    });
    _notify(_xtreamChanges);
    return id;
  }

  Future<void> deleteXtreamAccount(int id) async {
    final db = await _getDb();
    await db.delete(
      'xtream_account_records',
      where: 'id = ?',
      whereArgs: [id],
    );
    _notify(_xtreamChanges);
  }

  // --- Conversion History ---
  Future<void> insertConversionRecord(ConversionRecordsCompanion entry) async {
    final db = await _getDb();
    await db.insert('conversion_records', {
      'source_name': entry.sourceName,
      'output_path': entry.outputPath,
      'format': entry.format,
      'bitrate_kbps': entry.bitrateKbps,
      'sample_rate_hz': entry.sampleRateHz,
      'file_size_bytes': entry.fileSizeBytes.value,
      'created_at': DateTime.now().millisecondsSinceEpoch,
    });
    _notify(_conversionsChanges);
  }

  Stream<List<ConversionRecord>> watchConversionRecords() {
    return _watch(_conversionsChanges, () async {
      final db = await _getDb();
      final rows = await db.query(
        'conversion_records',
        orderBy: 'created_at DESC',
      );
      return rows.map(ConversionRecord.fromMap).toList();
    });
  }
}

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});
