import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/audio/presentation/audio_screen.dart';
import '../../features/audio/presentation/full_audio_player_screen.dart';
import '../../features/player/domain/playback_request.dart';
import '../../features/player/presentation/video_player_screen.dart';
import '../../features/settings/presentation/settings_screen.dart';
import '../../features/streams/presentation/streams_screen.dart';
import '../../features/videos/presentation/videos_screen.dart';
import '../widgets/app_shell.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/videos',
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return AppShell(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/videos',
                pageBuilder: (context, state) => const NoTransitionPage<void>(
                  child: VideosScreen(),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/audio',
                pageBuilder: (context, state) => const NoTransitionPage<void>(
                  child: AudioScreen(),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/streams',
                pageBuilder: (context, state) => const NoTransitionPage<void>(
                  child: StreamsScreen(),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/settings',
                pageBuilder: (context, state) => const NoTransitionPage<void>(
                  child: SettingsScreen(),
                ),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: '/player',
        pageBuilder: (context, state) {
          final req = state.extra! as PlaybackRequest;
          return CupertinoPage<void>(
            key: state.pageKey,
            fullscreenDialog: true,
            child: VideoPlayerScreen(request: req),
          );
        },
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: '/audio-player',
        pageBuilder: (context, state) => CupertinoPage<void>(
          key: state.pageKey,
          fullscreenDialog: true,
          child: const FullAudioPlayerScreen(),
        ),
      ),
    ],
  );
});
