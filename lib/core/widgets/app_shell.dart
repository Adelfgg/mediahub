import 'dart:ui';

import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/audio/presentation/full_audio_player_screen.dart';
import '../../features/converter/presentation/converter_queue_provider.dart';
import '../../l10n/generated/app_localizations.dart';
import '../theme/app_theme.dart';

class AppShell extends ConsumerWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final queue = ref.watch(converterQueueProvider);
    final activeJobCount = queue.where((j) => j.isActive).length;
    final theme = CupertinoTheme.of(context);

    return CupertinoPageScaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      child: Column(
        children: [
          if (activeJobCount > 0)
            ClipRect(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                child: Container(
                  decoration: BoxDecoration(
                    color: theme.barBackgroundColor,
                    border: Border(
                      bottom: BorderSide(
                        color: AppTheme.separator(context),
                        width: 0.5,
                      ),
                    ),
                  ),
                  child: SafeArea(
                    bottom: false,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      child: Row(
                        children: [
                          const CupertinoActivityIndicator(radius: 8),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              '${l10n.conversionQueue}: $activeJobCount',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                color: AppTheme.label(context),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          Expanded(
            child: Stack(
              children: [
                Positioned.fill(child: navigationShell),
                const Positioned(
                  left: 12,
                  right: 12,
                  bottom: 8,
                  child: AudioMiniPlayerBar(),
                ),
              ],
            ),
          ),
          CupertinoTabBar(
            currentIndex: navigationShell.currentIndex,
            backgroundColor: theme.barBackgroundColor,
            activeColor: theme.primaryColor,
            inactiveColor: CupertinoColors.inactiveGray,
            iconSize: 25,
            border: Border(
              top: BorderSide(
                color: AppTheme.separator(context),
                width: 0.5,
              ),
            ),
            onTap: (index) {
              HapticFeedback.selectionClick();
              navigationShell.goBranch(
                index,
                initialLocation: index == navigationShell.currentIndex,
              );
            },
            items: [
              BottomNavigationBarItem(
                icon: const Icon(CupertinoIcons.play_rectangle),
                activeIcon: const Icon(CupertinoIcons.play_rectangle_fill),
                label: l10n.navVideos,
              ),
              BottomNavigationBarItem(
                icon: const Icon(CupertinoIcons.music_albums),
                activeIcon: const Icon(CupertinoIcons.music_albums_fill),
                label: l10n.navAudio,
              ),
              BottomNavigationBarItem(
                icon: const Icon(CupertinoIcons.antenna_radiowaves_left_right),
                activeIcon:
                    const Icon(CupertinoIcons.antenna_radiowaves_left_right),
                label: l10n.navStreams,
              ),
              BottomNavigationBarItem(
                icon: const Icon(CupertinoIcons.gear),
                activeIcon: const Icon(CupertinoIcons.gear_solid),
                label: l10n.navSettings,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
