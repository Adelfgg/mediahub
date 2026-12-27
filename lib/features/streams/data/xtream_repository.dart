import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:uuid/uuid.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/providers/core_providers.dart';
import '../domain/stream_models.dart';

part 'xtream_repository.g.dart';

@Riverpod(keepAlive: true)
XtreamRepository xtreamRepository(Ref ref) => XtreamRepository(
      dio: ref.watch(dioProvider),
      storage: ref.watch(secureStorageProvider),
    );

/// Manages multiple Xtream Codes accounts securely in the iOS Keychain and
/// wraps `player_api.php` endpoints with defensive JSON parsing.
class XtreamRepository {
  XtreamRepository({required Dio dio, required FlutterSecureStorage storage})
      : _dio = dio,
        _storage = storage;

  static const _storageKey = 'mediahub.xtream.accounts.v1';
  static const _uuid = Uuid();

  final Dio _dio;
  final FlutterSecureStorage _storage;

  Future<List<XtreamAccount>> loadAccounts() async {
    final raw = await _storage.read(key: _storageKey);
    if (raw == null || raw.isEmpty) return const [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .whereType<Map<String, dynamic>>()
          .map(XtreamAccount.fromJson)
          .toList();
    } catch (_) {
      return const [];
    }
  }

  Future<void> _saveAccounts(List<XtreamAccount> accounts) async {
    await _storage.write(
      key: _storageKey,
      value: jsonEncode(accounts.map((a) => a.toJson()).toList()),
    );
  }

  Future<XtreamAccount> addAndAuthenticate({
    required String serverUrl,
    required String username,
    required String password,
    String? label,
  }) async {
    final draft = XtreamAccount(
      id: _uuid.v4(),
      label: (label?.trim().isNotEmpty == true) ? label!.trim() : Uri.tryParse(serverUrl)?.host ?? serverUrl,
      serverUrl: serverUrl.trim(),
      username: username.trim(),
      password: password.trim(),
    );

    final info = await authenticate(draft);
    if (!info.authenticated) {
      throw NetworkException(info.message ?? 'Invalid Xtream credentials');
    }

    final saved = draft.copyWith(
      status: info.status,
      expDate: info.expDate,
      maxConnections: info.maxConnections,
      activeConnections: info.activeConnections,
    );

    final accounts = await loadAccounts();
    await _saveAccounts([saved, ...accounts]);
    return saved;
  }

  Future<void> deleteAccount(String id) async {
    final accounts = await loadAccounts();
    await _saveAccounts(accounts.where((a) => a.id != id).toList());
  }

  Future<XtreamAccount?> getAccount(String id) async {
    final accounts = await loadAccounts();
    return accounts.where((a) => a.id == id).firstOrNull;
  }

  Future<XtreamAccountInfo> authenticate(XtreamAccount account) async {
    final data = await _getJsonMap(account.apiUri(null));
    final userInfo = data['user_info'];
    if (userInfo is! Map<String, dynamic>) {
      return const XtreamAccountInfo(authenticated: false, message: 'Unexpected server response');
    }
    final auth = _asInt(userInfo['auth']) == 1;
    final expTs = _asInt(userInfo['exp_date']);
    final expDate = expTs != null && expTs > 0
        ? DateTime.fromMillisecondsSinceEpoch(expTs * 1000)
        : null;
    return XtreamAccountInfo(
      authenticated: auth,
      status: userInfo['status']?.toString(),
      expDate: expDate,
      maxConnections: _asInt(userInfo['max_connections']),
      activeConnections: _asInt(userInfo['active_cons']),
      message: userInfo['message']?.toString(),
    );
  }

  Future<List<XtreamCategory>> getLiveCategories(XtreamAccount a) =>
      _getCategories(a, 'get_live_categories');

  Future<List<XtreamCategory>> getVodCategories(XtreamAccount a) =>
      _getCategories(a, 'get_vod_categories');

  Future<List<XtreamCategory>> getSeriesCategories(XtreamAccount a) =>
      _getCategories(a, 'get_series_categories');

  Future<List<XtreamCategory>> _getCategories(XtreamAccount a, String action) async {
    final list = await _getJsonList(a.apiUri(action));
    return list
        .whereType<Map<String, dynamic>>()
        .map(
          (m) => XtreamCategory(
            id: (m['category_id'] ?? '').toString(),
            name: (m['category_name'] ?? 'Uncategorized').toString(),
          ),
        )
        .toList();
  }

  Future<List<XtreamLiveStream>> getLiveStreams(XtreamAccount a, {String? categoryId}) async {
    final list = await _getJsonList(
      a.apiUri('get_live_streams', {
        if (categoryId != null && categoryId.isNotEmpty) 'category_id': categoryId,
      }),
    );
    return list
        .whereType<Map<String, dynamic>>()
        .map(
          (m) => XtreamLiveStream(
            streamId: _asInt(m['stream_id']) ?? 0,
            name: (m['name'] ?? 'Unnamed').toString(),
            icon: _nullIfEmpty(m['stream_icon']?.toString()),
            categoryId: m['category_id']?.toString(),
          ),
        )
        .where((s) => s.streamId > 0)
        .toList();
  }

  Future<List<XtreamVodItem>> getVodStreams(XtreamAccount a, {String? categoryId}) async {
    final list = await _getJsonList(
      a.apiUri('get_vod_streams', {
        if (categoryId != null && categoryId.isNotEmpty) 'category_id': categoryId,
      }),
    );
    return list
        .whereType<Map<String, dynamic>>()
        .map(
          (m) => XtreamVodItem(
            streamId: _asInt(m['stream_id']) ?? 0,
            name: (m['name'] ?? 'Unnamed').toString(),
            poster: _nullIfEmpty(m['stream_icon']?.toString()),
            categoryId: m['category_id']?.toString(),
            rating: _nullIfEmpty(m['rating']?.toString()),
            containerExtension: _nullIfEmpty(m['container_extension']?.toString()) ?? 'mp4',
          ),
        )
        .where((s) => s.streamId > 0)
        .toList();
  }

  Future<XtreamVodDetail> getVodInfo(XtreamAccount a, int streamId) async {
    final map = await _getJsonMap(a.apiUri('get_vod_info', {'vod_id': '$streamId'}));
    final info = map['info'] is Map<String, dynamic> ? map['info'] as Map<String, dynamic> : const <String, dynamic>{};
    final movie = map['movie_data'] is Map<String, dynamic>
        ? map['movie_data'] as Map<String, dynamic>
        : const <String, dynamic>{};

    final backdrops = info['backdrop_path'];
    String? backdrop;
    if (backdrops is List && backdrops.isNotEmpty) {
      backdrop = _nullIfEmpty(backdrops.first?.toString());
    } else if (backdrops is String) {
      backdrop = _nullIfEmpty(backdrops);
    }

    return XtreamVodDetail(
      streamId: streamId,
      name: (movie['name'] ?? info['name'] ?? 'Movie').toString(),
      poster: _nullIfEmpty(info['movie_image']?.toString() ?? info['cover_big']?.toString()),
      backdrop: backdrop,
      plot: _nullIfEmpty(info['plot']?.toString() ?? info['description']?.toString()),
      cast: _nullIfEmpty(info['cast']?.toString() ?? info['actors']?.toString()),
      director: _nullIfEmpty(info['director']?.toString()),
      genre: _nullIfEmpty(info['genre']?.toString()),
      rating: _nullIfEmpty(info['rating']?.toString()),
      duration: _nullIfEmpty(info['duration']?.toString()),
      releaseDate: _nullIfEmpty(info['releasedate']?.toString()),
      containerExtension: _nullIfEmpty(movie['container_extension']?.toString()) ?? 'mp4',
    );
  }

  Future<List<XtreamSeriesItem>> getSeries(XtreamAccount a, {String? categoryId}) async {
    final list = await _getJsonList(
      a.apiUri('get_series', {
        if (categoryId != null && categoryId.isNotEmpty) 'category_id': categoryId,
      }),
    );
    return list
        .whereType<Map<String, dynamic>>()
        .map(
          (m) => XtreamSeriesItem(
            seriesId: _asInt(m['series_id']) ?? 0,
            name: (m['name'] ?? 'Series').toString(),
            cover: _nullIfEmpty(m['cover']?.toString()),
            categoryId: m['category_id']?.toString(),
            rating: _nullIfEmpty(m['rating']?.toString()),
          ),
        )
        .where((s) => s.seriesId > 0)
        .toList();
  }

  Future<XtreamSeriesDetail> getSeriesInfo(XtreamAccount a, int seriesId) async {
    final map = await _getJsonMap(a.apiUri('get_series_info', {'series_id': '$seriesId'}));
    final info = map['info'] is Map<String, dynamic> ? map['info'] as Map<String, dynamic> : const <String, dynamic>{};
    final rawEpisodes = map['episodes'];
    final seasons = <String, List<XtreamEpisode>>{};

    void parseSeasonList(String seasonKey, dynamic epList) {
      if (epList is! List) return;
      final parsed = epList.whereType<Map<String, dynamic>>().map((e) {
        final epInfo = e['info'] is Map<String, dynamic> ? e['info'] as Map<String, dynamic> : const <String, dynamic>{};
        return XtreamEpisode(
          id: (e['id'] ?? '').toString(),
          episodeNum: _asInt(e['episode_num']) ?? 0,
          title: (e['title'] ?? 'Episode ${e['episode_num'] ?? ''}').toString(),
          containerExtension: _nullIfEmpty(e['container_extension']?.toString()) ?? 'mp4',
          duration: _nullIfEmpty(epInfo['duration']?.toString()),
          plot: _nullIfEmpty(epInfo['plot']?.toString()),
          cover: _nullIfEmpty(epInfo['movie_image']?.toString()),
        );
      }).where((e) => e.id.isNotEmpty).toList();
      if (parsed.isNotEmpty) seasons[seasonKey] = parsed;
    }

    if (rawEpisodes is Map<String, dynamic>) {
      for (final entry in rawEpisodes.entries) {
        parseSeasonList(entry.key, entry.value);
      }
    } else if (rawEpisodes is List) {
      for (var i = 0; i < rawEpisodes.length; i++) {
        parseSeasonList('${i + 1}', rawEpisodes[i]);
      }
    }

    return XtreamSeriesDetail(
      seriesId: seriesId,
      name: (info['name'] ?? 'Series').toString(),
      cover: _nullIfEmpty(info['cover']?.toString()),
      plot: _nullIfEmpty(info['plot']?.toString()),
      genre: _nullIfEmpty(info['genre']?.toString()),
      cast: _nullIfEmpty(info['cast']?.toString()),
      rating: _nullIfEmpty(info['rating']?.toString()),
      seasons: seasons,
    );
  }

  Future<Map<String, dynamic>> _getJsonMap(Uri uri) async {
    final res = await _dio.get<dynamic>(uri.toString());
    final data = res.data is String ? jsonDecode(res.data as String) : res.data;
    if (data is Map<String, dynamic>) return data;
    throw const ParseException('Expected JSON object from Xtream server');
  }

  Future<List<dynamic>> _getJsonList(Uri uri) async {
    final res = await _dio.get<dynamic>(uri.toString());
    final data = res.data is String ? jsonDecode(res.data as String) : res.data;
    if (data is List<dynamic>) return data;
    return const [];
  }

  int? _asInt(dynamic v) {
    if (v is int) return v;
    if (v is num) return v.toInt();
    if (v is String) return int.tryParse(v.trim());
    return null;
  }

  String? _nullIfEmpty(String? v) {
    final t = v?.trim();
    return (t == null || t.isEmpty) ? null : t;
  }
}
