import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/audio/data/audio_library_repository.dart';
import '../../features/audio/presentation/widgets/mini_player.dart';
import '../../features/player/domain/player_media.dart';
import '../../features/streams/data/m3u_repository.dart';
import '../logging/app_logger.dart';
import '../router/app_router.dart';
import '../services/incoming_files_service.dart';
import '../utils/context_ext.dart';
import '../utils/file_utils.dart';
import '../utils/haptics.dart';

/// Root scaffold: tab content + mini player + bottom navigation.
/// Also routes files received through "Open in MediaHub".
class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  StreamSubscription<List<IncomingFile>>? _incomingSub;

  @override
  void initState() {
    super.initState();
    final service = ref.read(incomingFilesServiceProvider);
    _incomingSub = service.stream.listen(_handleIncoming);
    WidgetsBinding.instance.addPostFrameCallback((_) => service.flushPending());
  }

  @override
  void dispose() {
    _incomingSub?.cancel();
    super.dispose();
  }

  Future<void> _handleIncoming(List<IncomingFile> files) async {
    final l10n = context.l10n;
    final router = ref.read(appRouterProvider);
    try {
      final audio = files.where((f) => f.kind == IncomingFileKind.audio).map((f) => f.path).toList();
      if (audio.isNotEmpty) {
        final count = await ref.read(audioLibraryRepositoryProvider).importFiles(audio);
        if (mounted) context.showSnack(l10n.importedAudioCount(count));
        router.go(Routes.audio);
      }

      for (final file in files.where((f) => f.kind == IncomingFileKind.playlist)) {
        final id = await ref.read(m3uRepositoryProvider).importFromFile(file.path);
        router.go(Routes.m3uPlaylist(id));
      }

      final videos = files.where((f) => f.kind == IncomingFileKind.video).toList();
      for (final file in videos) {
        final stored = await FileUtils.moveInto(File(file.path), FileUtils.importedVideosDir);
        if (identical(file, videos.last)) {
          router.push(Routes.player, extra: PlayerMedia.localFile(stored.path));
        }
      }

      final unsupported = files.where(
        (f) => f.kind == IncomingFileKind.unknown || f.kind == IncomingFileKind.subtitle,
      );
      if (unsupported.isNotEmpty && mounted) context.showSnack(l10n.unsupportedFile);
    } catch (e, st) {
      AppLogger.e('Failed to handle incoming files', e, st);
      if (mounted) context.showSnack(l10n.importFailed);
    }
  }

  void _onTap(int index) {
    Haptics.selection();
    widget.navigationShell.goBranch(
      index,
      initialLocation: index == widget.navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      body: widget.navigationShell,
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const MiniPlayer(),
          NavigationBar(
            selectedIndex: widget.navigationShell.currentIndex,
            onDestinationSelected: _onTap,
            destinations: [
              NavigationDestination(
                icon: const Icon(Icons.video_library_outlined),
                selectedIcon: const Icon(Icons.video_library_rounded),
                label: l10n.navVideos,
              ),
              NavigationDestination(
                icon: const Icon(Icons.library_music_outlined),
                selectedIcon: const Icon(Icons.library_music_rounded),
                label: l10n.navAudio,
              ),
              NavigationDestination(
                icon: const Icon(Icons.live_tv_outlined),
                selectedIcon: const Icon(Icons.live_tv_rounded),
                label: l10n.navStreams,
              ),
              NavigationDestination(
                icon: const Icon(Icons.settings_outlined),
                selectedIcon: const Icon(Icons.settings_rounded),
                label: l10n.navSettings,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
