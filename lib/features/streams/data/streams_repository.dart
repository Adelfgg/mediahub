import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:drift/drift.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';

import '../../../core/database/app_database.dart';
import '../domain/stream_models.dart';
import 'm3u_parser.dart';
import 'xtream_api_service.dart';

class StreamsRepository {
  StreamsRepository({
    required AppDatabase db,
    required XtreamApiService xtreamApi,
    Dio? dio,
  })  : _db = db,
        _xtreamApi = xtreamApi,
        _dio = dio ??
            Dio(
              BaseOptions(
                connectTimeout: const Duration(seconds: 20),
                receiveTimeout: const Duration(seconds: 60),
                followRedirects: true,
                maxRedirects: 5,
                headers: const {
                  'User-Agent': XtreamCredentials.defaultUserAgent,
                },
                responseType: ResponseType.plain,
              ),
            );

  final AppDatabase _db;
  final XtreamApiService _xtreamApi;
  final Dio _dio;
  final _uuid = const Uuid();

  List<StreamChannelsCompanion> _toCompanions(List<ParsedM3uChannel> parsed) {
    return parsed
        .map(
          (c) => StreamChannelsCompanion.insert(
            playlistId: 0,
            tvgId: Value(c.tvgId),
            tvgName: Value(c.tvgName),
            name: c.name,
            logoUrl: Value(c.logoUrl),
            groupTitle: Value(c.groupTitle),
            streamUrl: c.streamUrl,
            userAgent: Value(c.userAgent),
            referer: Value(c.referer),
          ),
        )
        .toList();
  }

  Future<int> importM3uFromUrl({
    required String name,
    required String url,
  }) async {
    var cleanUrl = url.trim();
    if (!cleanUrl.startsWith('http://') && !cleanUrl.startsWith('https://')) {
      cleanUrl = 'http://$cleanUrl';
    }
    final res = await _dio.get<String>(
      cleanUrl,
      options: Options(responseType: ResponseType.plain),
    );
    final body = res.data ?? '';
    final parsed = await M3uParser.parseInIsolate(body);
    if (parsed.isEmpty) {
      throw const FormatException(
        'No playable channels were found in this M3U playlist.',
      );
    }
    return _db.savePlaylistWithChannels(
      name: name.trim().isEmpty ? 'IPTV Playlist' : name.trim(),
      source: cleanUrl,
      isLocalFile: false,
      channels: _toCompanions(parsed),
    );
  }

  Future<int> refreshM3uPlaylist(M3uPlaylist playlist) async {
    if (playlist.isLocalFile) {
      final bytes = await File(playlist.source).readAsBytes();
      final content = utf8.decode(bytes, allowMalformed: true);
      final parsed = await M3uParser.parseInIsolate(content);
      if (parsed.isEmpty) {
        throw const FormatException('No playable channels found in local file.');
      }
      await _db.replacePlaylistChannels(
        playlistId: playlist.id,
        channels: _toCompanions(parsed),
      );
      return parsed.length;
    }

    final res = await _dio.get<String>(
      playlist.source,
      options: Options(responseType: ResponseType.plain),
    );
    final parsed = await M3uParser.parseInIsolate(res.data ?? '');
    if (parsed.isEmpty) {
      throw const FormatException('Playlist refresh returned 0 channels.');
    }
    await _db.replacePlaylistChannels(
      playlistId: playlist.id,
      channels: _toCompanions(parsed),
    );
    return parsed.length;
  }

  Future<int?> importM3uFromFile() async {
    // Use FileType.any so iOS Files never greys out .m3u / .m3u8 documents.
    final picked = await FilePicker.platform.pickFiles(type: FileType.any);
    if (picked == null || picked.files.isEmpty) return null;
    final path = picked.files.single.path;
    if (path == null) return null;

    final bytes = await File(path).readAsBytes();
    final content = utf8.decode(bytes, allowMalformed: true);
    final parsed = await M3uParser.parseInIsolate(content);
    if (parsed.isEmpty) {
      throw const FormatException(
        'Selected file does not contain valid M3U/M3U8 stream entries.',
      );
    }
    return _db.savePlaylistWithChannels(
      name: p.basenameWithoutExtension(path),
      source: path,
      isLocalFile: true,
      channels: _toCompanions(parsed),
    );
  }

  Future<int> addXtreamAccount({
    required String label,
    required String serverUrl,
    required String username,
    required String password,
  }) async {
    final creds = XtreamCredentials(
      serverUrl: serverUrl,
      username: username.trim(),
      password: password.trim(),
    );
    final info = await _xtreamApi.authenticate(creds);
    final secretRef = 'xtream_pwd_${_uuid.v4()}';
    await _xtreamApi.savePassword(secretRef, password.trim());

    return _db.insertXtreamAccount(
      XtreamAccountRecordsCompanion.insert(
        label: label.trim().isEmpty ? creds.normalizedBase : label.trim(),
        serverUrl: creds.normalizedBase,
        username: username.trim(),
        secretKeyRef: secretRef,
        status: Value(info.status),
        expiresAt: Value(info.expiresAt),
      ),
    );
  }

  Future<XtreamCredentials?> resolveXtreamCredentials(
    XtreamAccountRecord record,
  ) async {
    final pwd = await _xtreamApi.readPassword(record.secretKeyRef);
    if (pwd == null) return null;
    return XtreamCredentials(
      serverUrl: record.serverUrl,
      username: record.username,
      password: pwd,
    );
  }

  Future<void> removeXtreamAccount(XtreamAccountRecord record) async {
    await _xtreamApi.deletePassword(record.secretKeyRef);
    await _db.deleteXtreamAccount(record.id);
  }
}
