import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../domain/stream_models.dart';

class XtreamCredentials {
  const XtreamCredentials({
    required this.serverUrl,
    required this.username,
    required this.password,
  });

  final String serverUrl;
  final String username;
  final String password;

  static const String defaultUserAgent =
      'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148';

  Map<String, String> get defaultHeaders => const {
        'User-Agent': defaultUserAgent,
      };

  /// Normalizes pasted server URLs (strips /player_api.php, /get.php, query strings, and trailing slashes).
  String get normalizedBase {
    var base = serverUrl.trim();
    if (base.isEmpty) return '';
    if (!base.startsWith('http://') && !base.startsWith('https://')) {
      base = 'http://$base';
    }
    final parsed = Uri.tryParse(base);
    if (parsed != null && parsed.hasAuthority) {
      final cleanPath = parsed.path
          .replaceAll(RegExp(r'/(player_api|get|xmltv)\.php.*$', caseSensitive: false), '')
          .replaceAll(RegExp(r'/+$'), '');
      final portPart = parsed.hasPort ? ':${parsed.port}' : '';
      return '${parsed.scheme}://${parsed.host}$portPart$cleanPath';
    }
    return base.replaceAll(RegExp(r'/+$'), '');
  }

  String liveStreamUrl(String streamId, {String ext = 'm3u8'}) {
    final u = Uri.encodeComponent(username.trim());
    final p = Uri.encodeComponent(password.trim());
    return '$normalizedBase/live/$u/$p/$streamId.$ext';
  }

  String liveStreamFallbackUrl(String streamId, {String primaryExt = 'm3u8'}) {
    final alt = primaryExt == 'm3u8' ? 'ts' : 'm3u8';
    return liveStreamUrl(streamId, ext: alt);
  }

  String movieStreamUrl(String streamId, String containerExtension) {
    final u = Uri.encodeComponent(username.trim());
    final p = Uri.encodeComponent(password.trim());
    final ext = containerExtension.trim().isEmpty ? 'mp4' : containerExtension.trim();
    return '$normalizedBase/movie/$u/$p/$streamId.$ext';
  }

  String seriesEpisodeUrl(String episodeId, String containerExtension) {
    final u = Uri.encodeComponent(username.trim());
    final p = Uri.encodeComponent(password.trim());
    final ext = containerExtension.trim().isEmpty ? 'mp4' : containerExtension.trim();
    return '$normalizedBase/series/$u/$p/$episodeId.$ext';
  }
}

class XtreamApiService {
  XtreamApiService({Dio? dio, FlutterSecureStorage? secureStorage})
      : _dio = dio ??
            Dio(
              BaseOptions(
                connectTimeout: const Duration(seconds: 20),
                receiveTimeout: const Duration(seconds: 45),
                followRedirects: true,
                maxRedirects: 5,
                headers: const {
                  'User-Agent': XtreamCredentials.defaultUserAgent,
                  'Accept': 'application/json, text/plain, */*',
                },
                responseType: ResponseType.plain,
              ),
            ),
        _secureStorage = secureStorage ?? const FlutterSecureStorage();

  final Dio _dio;
  final FlutterSecureStorage _secureStorage;

  Future<void> savePassword(String secretKeyRef, String password) {
    return _secureStorage.write(key: secretKeyRef, value: password);
  }

  Future<String?> readPassword(String secretKeyRef) {
    return _secureStorage.read(key: secretKeyRef);
  }

  Future<void> deletePassword(String secretKeyRef) {
    return _secureStorage.delete(key: secretKeyRef);
  }

  /// Fetches player_api.php as plain text and decodes JSON explicitly.
  /// Many IPTV panels return Content-Type: text/html or text/plain for JSON payloads.
  Future<dynamic> _getJson(
    XtreamCredentials creds,
    Map<String, dynamic> queryParameters,
  ) async {
    final base = creds.normalizedBase;
    if (base.isEmpty) {
      throw const FormatException('Please enter a valid Xtream server URL.');
    }
    final res = await _dio.get<String>(
      '$base/player_api.php',
      queryParameters: queryParameters,
      options: Options(responseType: ResponseType.plain),
    );
    final raw = (res.data ?? '').trim();
    if (raw.isEmpty) {
      return null;
    }
    final cleaned = raw.startsWith('\uFEFF') ? raw.substring(1) : raw;
    try {
      return jsonDecode(cleaned);
    } catch (_) {
      throw FormatException(
        'Server returned an invalid response (HTTP ${res.statusCode}). Check server URL and credentials.',
      );
    }
  }

  Future<XtreamUserInfo> authenticate(XtreamCredentials creds) async {
    final decoded = await _getJson(creds, {
      'username': creds.username.trim(),
      'password': creds.password.trim(),
    });
    if (decoded is! Map<String, dynamic>) {
      throw Exception('Invalid Xtream response or unreachable server.');
    }
    final userInfo = decoded['user_info'];
    if (userInfo is! Map<String, dynamic>) {
      throw Exception('Authentication failed: server did not return user_info.');
    }
    final auth = userInfo['auth'];
    if (auth == 0 || auth == '0' || auth == false) {
      throw Exception('Invalid Xtream username or password.');
    }
    final expRaw = userInfo['exp_date']?.toString();
    DateTime? expDate;
    if (expRaw != null && expRaw.isNotEmpty && expRaw != 'null') {
      final sec = int.tryParse(expRaw);
      if (sec != null && sec > 0) {
        expDate = DateTime.fromMillisecondsSinceEpoch(sec * 1000);
      }
    }
    return XtreamUserInfo(
      status: userInfo['status']?.toString() ?? 'Active',
      expiresAt: expDate,
      activeConnections: userInfo['active_cons']?.toString() ?? '0',
      maxConnections: userInfo['max_connections']?.toString() ?? '1',
    );
  }

  Future<List<XtreamCategory>> fetchCategories(
    XtreamCredentials creds,
    String action,
  ) async {
    final decoded = await _getJson(creds, {
      'username': creds.username.trim(),
      'password': creds.password.trim(),
      'action': action,
    });
    if (decoded is! List) return const [];
    return decoded
        .whereType<Map<String, dynamic>>()
        .map(
          (m) => XtreamCategory(
            id: m['category_id']?.toString() ?? '',
            name: m['category_name']?.toString() ?? 'Category',
          ),
        )
        .toList();
  }

  Future<List<XtreamMediaEntry>> fetchLiveStreams(
    XtreamCredentials creds, {
    String? categoryId,
  }) async {
    final decoded = await _getJson(creds, {
      'username': creds.username.trim(),
      'password': creds.password.trim(),
      'action': 'get_live_streams',
      if (categoryId != null && categoryId.isNotEmpty) 'category_id': categoryId,
    });
    if (decoded is! List) return const [];
    return decoded
        .whereType<Map<String, dynamic>>()
        .map(
          (m) => XtreamMediaEntry(
            id: m['stream_id']?.toString() ?? '',
            name: m['name']?.toString() ?? 'Channel',
            categoryId: m['category_id']?.toString() ?? '',
            posterUrl: m['stream_icon']?.toString(),
            containerExtension: 'm3u8',
          ),
        )
        .where((e) => e.id.isNotEmpty)
        .toList();
  }

  Future<List<XtreamMediaEntry>> fetchVodMovies(
    XtreamCredentials creds, {
    String? categoryId,
  }) async {
    final decoded = await _getJson(creds, {
      'username': creds.username.trim(),
      'password': creds.password.trim(),
      'action': 'get_vod_streams',
      if (categoryId != null && categoryId.isNotEmpty) 'category_id': categoryId,
    });
    if (decoded is! List) return const [];
    return decoded
        .whereType<Map<String, dynamic>>()
        .map(
          (m) => XtreamMediaEntry(
            id: m['stream_id']?.toString() ?? '',
            name: m['name']?.toString() ?? 'Movie',
            categoryId: m['category_id']?.toString() ?? '',
            posterUrl: m['stream_icon']?.toString(),
            containerExtension: m['container_extension']?.toString() ?? 'mp4',
            rating: m['rating']?.toString(),
          ),
        )
        .where((e) => e.id.isNotEmpty)
        .toList();
  }

  Future<List<XtreamMediaEntry>> fetchSeries(
    XtreamCredentials creds, {
    String? categoryId,
  }) async {
    final decoded = await _getJson(creds, {
      'username': creds.username.trim(),
      'password': creds.password.trim(),
      'action': 'get_series',
      if (categoryId != null && categoryId.isNotEmpty) 'category_id': categoryId,
    });
    if (decoded is! List) return const [];
    return decoded
        .whereType<Map<String, dynamic>>()
        .map(
          (m) => XtreamMediaEntry(
            id: m['series_id']?.toString() ?? '',
            name: m['name']?.toString() ?? 'Series',
            categoryId: m['category_id']?.toString() ?? '',
            posterUrl: m['cover']?.toString(),
            rating: m['rating']?.toString(),
            plot: m['plot']?.toString(),
          ),
        )
        .where((e) => e.id.isNotEmpty)
        .toList();
  }

  Future<Map<int, List<XtreamEpisode>>> fetchSeriesEpisodes(
    XtreamCredentials creds,
    String seriesId,
  ) async {
    final decoded = await _getJson(creds, {
      'username': creds.username.trim(),
      'password': creds.password.trim(),
      'action': 'get_series_info',
      'series_id': seriesId,
    });
    if (decoded is! Map<String, dynamic>) return const {};
    final rawEpisodes = decoded['episodes'];
    final seasons = <int, List<XtreamEpisode>>{};

    void parseSeasonList(int seasonNum, List<dynamic> rawEps) {
      final list = rawEps
          .whereType<Map<String, dynamic>>()
          .map(
            (e) => XtreamEpisode(
              id: e['id']?.toString() ?? '',
              title: e['title']?.toString() ?? 'Episode',
              seasonNumber: seasonNum,
              episodeNumber:
                  int.tryParse(e['episode_num']?.toString() ?? '0') ?? 0,
              containerExtension:
                  e['container_extension']?.toString() ?? 'mp4',
            ),
          )
          .where((e) => e.id.isNotEmpty)
          .toList();
      if (list.isNotEmpty) {
        seasons[seasonNum] = list;
      }
    }

    if (rawEpisodes is Map<String, dynamic>) {
      rawEpisodes.forEach((seasonKey, rawEps) {
        if (rawEps is List) {
          parseSeasonList(int.tryParse(seasonKey) ?? 1, rawEps);
        }
      });
    } else if (rawEpisodes is List) {
      for (var i = 0; i < rawEpisodes.length; i++) {
        final item = rawEpisodes[i];
        if (item is List) {
          parseSeasonList(i + 1, item);
        }
      }
    }

    return seasons;
  }
}
