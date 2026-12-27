import 'package:audio_service/audio_service.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:media_kit/media_kit.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/services/logger_service.dart';
import 'core/services/storage_service.dart';
import 'features/audio/data/media_audio_handler.dart';
import 'features/audio/presentation/audio_providers.dart';
import 'features/settings/presentation/settings_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize libmpv engine for video & IPTV playback
  MediaKit.ensureInitialized();

  // Ensure Documents/Converted and Documents/ImportedAudio folders exist
  await StorageService.ensureDirectories();

  final prefs = await SharedPreferences.getInstance();

  // Initialize iOS Control Center / lock-screen background audio handler
  final audioHandler = await AudioService.init<MediaAudioHandler>(
    builder: MediaAudioHandler.new,
    config: const AudioServiceConfig(
      androidNotificationChannelId: 'com.mediahub.audio',
      androidNotificationChannelName: 'MediaHub Audio',
      androidNotificationOngoing: true,
      fastForwardInterval: Duration(seconds: 15),
      rewindInterval: Duration(seconds: 15),
    ),
  );

  AppLogger.info('MediaHub initialized cleanly.');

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
