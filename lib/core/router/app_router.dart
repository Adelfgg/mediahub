import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../features/audio/presentation/audio_screen.dart';
import '../../features/audio/presentation/now_playing_screen.dart';
import '../../features/audio/presentation/playlist_detail_screen.dart';
import '../../features/converter/domain/conversion_source.dart';
import '../../features/converter/presentation/conversion_queue_screen.dart';
import '../../features/converter/presentation/converter_screen.dart';
import '../../features/player/domain/player_media.dart';
import '../../features/player/presentation/video_player_screen.dart';
import '../../features/settings/presentation/settings_screen.dart';
import '../../features/streams/presentation/m3u_channels_screen.dart';
import '../../features/streams/presentation/open_url_screen.dart';
import '../../features/streams/presentation/streams_screen.dart';
import '../../features/streams/presentation/xtream/xtream_home_screen.dart';
import '../../features/streams/presentation/xtream/xtream_movie_screen.dart';
import '../../features/streams/presentation/xtream/xtream_series_screen.dart';
import '../../features/videos/presentation/videos_screen.dart';
import '../widgets/app_shell.dart';

part 'app_router.g.dart';

/// Route paths in one place.
abstract final class Routes {
  static const videos = '/videos';
  static const audio = '/audio';
  static const streams = '/streams';
  static const settings = '/settings';

  static const player = '/player';
  static const nowPlaying = '/now-playing';
  static const converter = '/converter';
  static const conversionQueue = '/conversion-queue';

  static String audioPlaylist(int id) => '/audio/playlist/$id';
  static const openUrl = '/streams/url';
  static String m3uPlaylist(int id) => '/streams/m3u/$id';
  static String xtreamHome(String accountId) => '/streams/xtream/$accountId';
  static String xtreamMovie(String accountId, int streamId) =>
      '/streams/xtream/$accountId/movie/$streamId';
  static String xtreamSeries(String accountId, int seriesId) =>
      '/streams/xtream/$accountId/series/$seriesId';
}

final rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');

@Riverpod(keepAlive: true)
GoRouter appRouter(Ref ref) {
  final router = GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: Routes.videos,
    debugLogDiagnostics: false,
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) => AppShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.videos,
                pageBuilder: (context, state) => const NoTransitionPage(child: VideosScreen()),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.audio,
                pageBuilder: (context, state) => const NoTransitionPage(child: AudioScreen()),
                routes: [
                  GoRoute(
                    path: 'playlist/:id',
                    builder: (context, state) => PlaylistDetailScreen(
                      playlistId: int.parse(state.pathParameters['id']!),
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.streams,
                pageBuilder: (context, state) => const NoTransitionPage(child: StreamsScreen()),
                routes: [
                  GoRoute(path: 'url', builder: (context, state) => const OpenUrlScreen()),
                  GoRoute(
                    path: 'm3u/:id',
                    builder: (context, state) => M3uChannelsScreen(
                      playlistId: int.parse(state.pathParameters['id']!),
                    ),
                  ),
                  GoRoute(
                    path: 'xtream/:accountId',
                    builder: (context, state) => XtreamHomeScreen(
                      accountId: state.pathParameters['accountId']!,
                    ),
                    routes: [
                      GoRoute(
                        path: 'movie/:streamId',
                        builder: (context, state) => XtreamMovieScreen(
                          accountId: state.pathParameters['accountId']!,
                          streamId: int.parse(state.pathParameters['streamId']!),
                        ),
                      ),
                      GoRoute(
                        path: 'series/:seriesId',
                        builder: (context, state) => XtreamSeriesScreen(
                          accountId: state.pathParameters['accountId']!,
                          seriesId: int.parse(state.pathParameters['seriesId']!),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.settings,
                pageBuilder: (context, state) => const NoTransitionPage(child: SettingsScreen()),
              ),
            ],
          ),
        ],
      ),

      // ----- Full-screen routes (above the bottom navigation) -----------------
      GoRoute(
        path: Routes.player,
        parentNavigatorKey: rootNavigatorKey,
        redirect: (context, state) => state.extra is PlayerMedia ? null : Routes.videos,
        pageBuilder: (context, state) => CustomTransitionPage(
          child: VideoPlayerScreen(media: state.extra! as PlayerMedia),
          transitionsBuilder: (context, animation, _, child) =>
              FadeTransition(opacity: animation, child: child),
        ),
      ),
      GoRoute(
        path: Routes.nowPlaying,
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (context, state) => CustomTransitionPage(
          child: const NowPlayingScreen(),
          transitionsBuilder: (context, animation, _, child) => SlideTransition(
            position: Tween(begin: const Offset(0, 1), end: Offset.zero)
                .chain(CurveTween(curve: Curves.easeOutCubic))
                .animate(animation),
            child: child,
          ),
        ),
      ),
      GoRoute(
        path: Routes.converter,
        parentNavigatorKey: rootNavigatorKey,
        redirect: (context, state) =>
            state.extra is List<ConversionSource> ? null : Routes.videos,
        builder: (context, state) =>
            ConverterScreen(sources: state.extra! as List<ConversionSource>),
      ),
      GoRoute(
        path: Routes.conversionQueue,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const ConversionQueueScreen(),
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
}
