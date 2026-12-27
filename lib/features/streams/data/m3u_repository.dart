import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:dio/dio.dart';
import 'package:drift/drift.dart';
import 'package:path/path.dart' as p;
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/db/app_database.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/logging/app_logger.dart';
import '../../../core/providers/core_providers.dart';
import '../../../core/utils/file_utils.dart';
import '../domain/stream_models.dart';
import 'm3u_parser.dart';

part 'm3u_repository.g.dart';

@Riverpod(keepAlive: true)
M3uRepository m3uRepository(Ref ref) => M3uRepository(
      db: ref.watch(appDatabaseProvider),
      dio: ref.watch(dioProvider),
    );

class M3uRepository {
  M3uRepository({required AppDatabase db, required Dio dio})
      : _db = db,
        _dio = dio;

  final AppDatabase _db;
  final Dio _dio;

  Stream<List<M3uPlaylistRow>> watchPlaylists() {
    return (_db.select(_db.m3uPlaylists)
          ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)]))
        .watch();
  }

  Future<M3uPlaylistRow?> getPlaylist(int id) =>
      (_db.select(_db.m3uPlaylists)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<int> importFromUrl(String name, String url, {String? userAgent}) async {
    final trimmedUrl = url.trim();
    final response = await _dio.get<String>(
      trimmedUrl,
      options: Options(
        responseType: ResponseType.plain,
        receiveTimeout: const Duration(seconds: 90),
        headers: {
          if (userAgent != null && userAgent.trim().isNotEmpty) 'User-Agent': userAgent.trim(),
        },
      ),
    );
    final raw = response.data ?? '';
    if (raw.trim().isEmpty) {
      throw const ParseException('Playlist response was empty.');
    }

    final parsed = await Isolate.run(() => parseM3uContent(raw));
    final playlistName = name.trim().isNotEmpty ? name.trim() : _guessNameFromUrl(trimmedUrl);

    final id = await _db.into(_db.m3uPlaylists).insert(
          M3uPlaylistsCompanion.insert(
            name: playlistName,
            sourceUrl: Value(trimmedUrl),
            userAgent: Value(userAgent?.trim().isEmpty == true ? null : userAgent?.trim()),
            epgUrl: Value(parsed.epgUrl),
            channelCount: Value(parsed.channels.length),
            updatedAt: DateTime.now(),
          ),
        );

    await _replaceChannels(id, parsed.channels);
    AppLogger.i('Imported M3U "$playlistName" with ${parsed.channels.length} channels');
    return id;
  }

  Future<int> importFromFile(String filePath, {String? name}) async {
    final source = File(filePath);
    if (!source.existsSync()) {
      throw const StorageException('Selected playlist file could not be read.');
    }
    final copied = await FileUtils.copyInto(source, FileUtils.playlistsDir);
    final raw = await copied.readAsString(encoding: utf8);
    final parsed = await Isolate.run(() => parseM3uContent(raw));
    final playlistName = (name?.trim().isNotEmpty == true)
        ? name!.trim()
        : p.basenameWithoutExtension(filePath);

    final id = await _db.into(_db.m3uPlaylists).insert(
          M3uPlaylistsCompanion.insert(
            name: playlistName,
            localPath: Value(FileUtils.toRelative(copied.path)),
            epgUrl: Value(parsed.epgUrl),
            channelCount: Value(parsed.channels.length),
            updatedAt: DateTime.now(),
          ),
        );

    await _replaceChannels(id, parsed.channels);
    AppLogger.i('Imported local M3U "$playlistName" with ${parsed.channels.length} channels');
    return id;
  }

  Future<int> refreshPlaylist(int playlistId) async {
    final row = await getPlaylist(playlistId);
    if (row == null) return 0;
    String raw;
    if (row.sourceUrl != null && row.sourceUrl!.isNotEmpty) {
      final response = await _dio.get<String>(
        row.sourceUrl!,
        options: Options(
          responseType: ResponseType.plain,
          receiveTimeout: const Duration(seconds: 90),
          headers: {
            if (row.userAgent != null && row.userAgent!.isNotEmpty) 'User-Agent': row.userAgent!,
          },
        ),
      );
      raw = response.data ?? '';
    } else if (row.localPath != null) {
      final f = File(FileUtils.resolve(row.localPath!));
      raw = await f.readAsString();
    } else {
      return row.channelCount;
    }

    final parsed = await Isolate.run(() => parseM3uContent(raw));
    await _replaceChannels(playlistId, parsed.channels);
    await (_db.update(_db.m3uPlaylists)..where((t) => t.id.equals(playlistId))).write(
      M3uPlaylistsCompanion(
        channelCount: Value(parsed.channels.length),
        epgUrl: Value(parsed.epgUrl),
        updatedAt: Value(DateTime.now()),
      ),
    );
    return parsed.channels.length;
  }

  Future<void> _replaceChannels(int playlistId, List<ParsedM3uChannel> channels) async {
    const chunkSize = 1000;
    await _db.transaction(() async {
      await (_db.delete(_db.m3uChannels)..where((t) => t.playlistId.equals(playlistId))).go();
      for (var i = 0; i < channels.length; i += chunkSize) {
        final end = (i + chunkSize < channels.length) ? i + chunkSize : channels.length;
        final slice = channels.sublist(i, end);
        await _db.batch((b) {
          b.insertAll(
            _db.m3uChannels,
            slice.map(
              (c) => M3uChannelsCompanion.insert(
                playlistId: playlistId,
                name: c.name,
                url: c.url,
                logo: Value(c.logo),
                groupTitle: Value(c.groupTitle),
                tvgId: Value(c.tvgId),
                tvgName: Value(c.tvgName),
                userAgent: Value(c.userAgent),
                referrer: Value(c.referrer),
                sortIndex: c.sortIndex,
              ),
            ),
          );
        });
      }
    });
  }

  Future<void> deletePlaylist(int playlistId) async {
    final row = await getPlaylist(playlistId);
    if (row?.localPath != null) {
      final f = File(FileUtils.resolve(row!.localPath!));
      if (f.existsSync()) await f.delete();
    }
    await (_db.delete(_db.m3uPlaylists)..where((t) => t.id.equals(playlistId))).go();
  }

  Future<List<String>> getGroups(int playlistId) async {
    final rows = await _db.customSelect(
      'SELECT DISTINCT group_title FROM m3u_channels WHERE playlist_id = ? AND group_title != "" ORDER BY group_title ASC',
      variables: [Variable.withInt(playlistId)],
      readsFrom: {_db.m3uChannels},
    ).get();
    return rows.map((r) => r.read<String>('group_title')).toList();
  }

  Future<List<M3uChannelRow>> queryChannels(
    int playlistId, {
    String? group,
    String? query,
    int limit = 200,
    int offset = 0,
  }) {
    final stmt = _db.select(_db.m3uChannels)
      ..where((t) {
        Expression<bool> expr = t.playlistId.equals(playlistId);
        if (group != null && group.isNotEmpty) {
          expr = expr & t.groupTitle.equals(group);
        }
        if (query != null && query.trim().isNotEmpty) {
          expr = expr & t.name.like('%${query.trim()}%');
        }
        return expr;
      })
      ..orderBy([(t) => OrderingTerm.asc(t.sortIndex)])
      ..limit(limit, offset: offset);
    return stmt.get();
  }

  // ----- Favorites -----------------------------------------------------------

  Stream<List<FavoriteChannelRow>> watchFavorites() {
    return (_db.select(_db.favoriteChannels)
          ..orderBy([(t) => OrderingTerm.desc(t.addedAt)]))
        .watch();
  }

  Future<void> toggleFavorite({
    required String url,
    required String name,
    String? logo,
    String? groupTitle,
    Map<String, String>? headers,
    bool isLive = true,
  }) async {
    final existing = await (_db.select(_db.favoriteChannels)
          ..where((t) => t.url.equals(url)))
        .getSingleOrNull();
    if (existing != null) {
      await (_db.delete(_db.favoriteChannels)..where((t) => t.url.equals(url))).go();
    } else {
      await _db.into(_db.favoriteChannels).insertOnConflictUpdate(
            FavoriteChannelsCompanion.insert(
              url: url,
              name: name,
              logo: Value(logo),
              groupTitle: Value(groupTitle),
              headersJson: Value(headers == null || headers.isEmpty ? null : jsonEncode(headers)),
              isLive: Value(isLive),
              addedAt: DateTime.now(),
            ),
          );
    }
  }

  // ----- Recently watched ----------------------------------------------------

  Stream<List<RecentChannelRow>> watchRecents() {
    return (_db.select(_db.recentChannels)
          ..orderBy([(t) => OrderingTerm.desc(t.watchedAt)])
          ..limit(30))
        .watch();
  }

  Future<void> recordRecent({
    required String url,
    required String name,
    String? logo,
    Map<String, String>? headers,
    bool isLive = true,
  }) {
    return _db.into(_db.recentChannels).insertOnConflictUpdate(
          RecentChannelsCompanion.insert(
            url: url,
            name: name,
            logo: Value(logo),
            headersJson: Value(headers == null || headers.isEmpty ? null : jsonEncode(headers)),
            isLive: Value(isLive),
            watchedAt: DateTime.now(),
          ),
        );
  }

  // ----- Open URL history ----------------------------------------------------

  Stream<List<UrlHistoryRow>> watchUrlHistory() {
    return (_db.select(_db.urlHistoryEntries)
          ..orderBy([(t) => OrderingTerm.desc(t.openedAt)])
          ..limit(40))
        .watch();
  }

  Future<void> recordUrlHistory({
    required String url,
    String? title,
    Map<String, String>? headers,
  }) {
    return _db.into(_db.urlHistoryEntries).insertOnConflictUpdate(
          UrlHistoryEntriesCompanion.insert(
            url: url,
            title: Value(title),
            headersJson: Value(headers == null || headers.isEmpty ? null : jsonEncode(headers)),
            openedAt: DateTime.now(),
          ),
        );
  }

  Future<void> deleteUrlHistory(int id) =>
      (_db.delete(_db.urlHistoryEntries)..where((t) => t.id.equals(id))).go();

  static Map<String, String> decodeHeaders(String? jsonStr) {
    if (jsonStr == null || jsonStr.isEmpty) return const {};
    try {
      final decoded = jsonDecode(jsonStr) as Map<String, dynamic>;
      return decoded.map((k, v) => MapEntry(k, v.toString()));
    } catch (_) {
      return const {};
    }
  }

  String _guessNameFromUrl(String url) {
    final uri = Uri.tryParse(url);
    final seg = uri?.pathSegments.where((s) => s.isNotEmpty).lastOrNull;
    if (seg != null) return p.basenameWithoutExtension(seg);
    return uri?.host ?? 'Playlist';
  }
}
