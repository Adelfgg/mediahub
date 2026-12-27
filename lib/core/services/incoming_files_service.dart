import 'dart:async';

import 'package:flutter/services.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../logging/app_logger.dart';
import '../platform/native_channels.dart';
import '../utils/file_utils.dart';

part 'incoming_files_service.g.dart';

enum IncomingFileKind { video, audio, playlist, subtitle, unknown }

class IncomingFile {
  const IncomingFile(this.path);

  /// Absolute path of a copy inside the app's tmp/Inbox (made by the Swift side).
  final String path;

  IncomingFileKind get kind {
    if (FileUtils.isPlaylist(path)) return IncomingFileKind.playlist;
    if (FileUtils.isVideo(path)) return IncomingFileKind.video;
    if (FileUtils.isAudio(path)) return IncomingFileKind.audio;
    if (FileUtils.isSubtitle(path)) return IncomingFileKind.subtitle;
    return IncomingFileKind.unknown;
  }
}

/// Receives files sent via "Open in MediaHub" / Share sheet / Files app.
///
/// The Swift side (SceneDelegate) copies each security-scoped URL into the
/// app's tmp directory and then calls `onFiles` with the list of local paths.
/// Files that arrive before Flutter is listening are buffered natively and
/// fetched with `getPendingFiles`.
class IncomingFilesService {
  IncomingFilesService() {
    _channel.setMethodCallHandler(_handle);
  }

  static const _channel = MethodChannel(NativeChannels.incomingFiles);
  final _controller = StreamController<List<IncomingFile>>.broadcast();

  Stream<List<IncomingFile>> get stream => _controller.stream;

  Future<dynamic> _handle(MethodCall call) async {
    if (call.method == 'onFiles') {
      final paths = (call.arguments as List).cast<String>();
      AppLogger.i('Incoming files: $paths');
      _controller.add(paths.map(IncomingFile.new).toList());
    }
    return null;
  }

  /// Call once the UI is ready to receive files.
  Future<void> flushPending() async {
    try {
      final paths = await _channel.invokeListMethod<String>('getPendingFiles') ?? const [];
      if (paths.isNotEmpty) _controller.add(paths.map(IncomingFile.new).toList());
    } on PlatformException catch (e, st) {
      AppLogger.w('getPendingFiles failed', e, st);
    } on MissingPluginException {
      // Running without the native side (tests).
    }
  }

  void dispose() => _controller.close();
}

@Riverpod(keepAlive: true)
IncomingFilesService incomingFilesService(Ref ref) {
  final service = IncomingFilesService();
  ref.onDispose(service.dispose);
  return service;
}
