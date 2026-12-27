import 'dart:async';
import 'dart:ui';

import 'package:audio_session/audio_session.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:media_kit/media_kit.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/logging/app_logger.dart';
import 'core/providers/core_providers.dart';
import 'core/utils/file_utils.dart';
import 'features/audio/data/audio_handler.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  FlutterError.onError = (details) {
    AppLogger.e('FlutterError: ${details.exceptionAsString()}', details.exception, details.stack);
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    AppLogger.e('Uncaught error', error, stack);
    return true;
  };

  // libmpv (video engine).
  MediaKit.ensureInitialized();

  await FileUtils.init();
  final prefs = await SharedPreferences.getInstance();

  // AVAudioSession category .playback -> audio keeps playing when the screen
  // locks or the app goes to background (also set natively in AppDelegate).
  final session = await AudioSession.instance;
  await session.configure(const AudioSessionConfiguration.music());

  // audio_service: lock screen / Control Center integration.
  final audioHandler = await initAudioHandler();

  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
  ));

  AppLogger.i('MediaHub started');

  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        audioHandlerProvider.overrideWithValue(audioHandler),
      ],
      child: const MediaHubApp(),
    ),
  );
}
