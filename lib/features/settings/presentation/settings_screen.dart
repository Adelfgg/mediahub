import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart' show ThemeMode;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/services/storage_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../converter/domain/conversion_job.dart';
import '../../player/presentation/subtitle_customizer_sheet.dart';
import 'settings_provider.dart';

final storageUsageProvider = FutureProvider<StorageUsageSnapshot>((ref) {
  return StorageService.getStorageUsage();
});

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final settings = ref.watch(settingsControllerProvider);
    final ctrl = ref.read(settingsControllerProvider.notifier);
    final usage = ref.watch(storageUsageProvider).valueOrNull;
    final theme = CupertinoTheme.of(context);

    return CupertinoPageScaffold(
      backgroundColor: CupertinoColors.systemGroupedBackground.resolveFrom(context),
      child: CustomScrollView(
        physics: const BouncingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
        slivers: [
          CupertinoSliverNavigationBar(
            largeTitle: Text(l10n.navSettings),
            backgroundColor: theme.barBackgroundColor,
          ),
          SliverToBoxAdapter(
            child: Column(
              children: [
                CupertinoListSection.insetGrouped(
                  header: Text(l10n.settingsTheme.toUpperCase()),
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: SizedBox(
                        width: double.infinity,
                        child: CupertinoSlidingSegmentedControl<ThemeMode>(
                          groupValue: settings.themeMode,
                          children: {
                            ThemeMode.dark: Text(l10n.themeDark),
                            ThemeMode.light: Text(l10n.themeLight),
                            ThemeMode.system: Text(l10n.themeSystem),
                          },
                          onValueChanged: (m) {
                            if (m != null) {
                              HapticFeedback.selectionClick();
                              ctrl.setThemeMode(m);
                            }
                          },
                        ),
                      ),
                    ),
                  ],
                ),
                CupertinoListSection.insetGrouped(
                  header: Text(l10n.settingsLanguage.toUpperCase()),
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: SizedBox(
                        width: double.infinity,
                        child: CupertinoSlidingSegmentedControl<String>(
                          groupValue: settings.locale.languageCode,
                          children: const {
                            'en': Text('English'),
                            'ar': Text('العربية (RTL)'),
                          },
                          onValueChanged: (code) {
                            if (code != null) {
                              HapticFeedback.selectionClick();
                              ctrl.setLocale(Locale(code));
                            }
                          },
                        ),
                      ),
                    ),
                  ],
                ),
                CupertinoListSection.insetGrouped(
                  header: Text(l10n.settingsConverter.toUpperCase()),
                  children: [
                    CupertinoListTile.notched(
                      leading: _IosSettingsIcon(
                        icon: CupertinoIcons.waveform,
                        color: CupertinoColors.systemIndigo,
                      ),
                      title: Text(l10n.outputFormat),
                      additionalInfo: Text(settings.defaultFormat.label),
                      trailing: const CupertinoListTileChevron(),
                      onTap: () => _pickFormat(context, settings, ctrl),
                    ),
                    CupertinoListTile.notched(
                      leading: _IosSettingsIcon(
                        icon: CupertinoIcons.slider_horizontal_3,
                        color: CupertinoColors.systemBlue,
                      ),
                      title: Text(l10n.bitrate),
                      additionalInfo: Text('${settings.defaultBitrateKbps} kbps'),
                      trailing: const CupertinoListTileChevron(),
                      onTap: () => _pickBitrate(context, settings, ctrl),
                    ),
                  ],
                ),
                CupertinoListSection.insetGrouped(
                  header: Text(l10n.settingsPlayer.toUpperCase()),
                  children: [
                    CupertinoListTile.notched(
                      leading: _IosSettingsIcon(
                        icon: CupertinoIcons.bolt_fill,
                        color: CupertinoColors.systemOrange,
                      ),
                      title: Text(l10n.hardwareDecoder),
                      trailing: CupertinoSwitch(
                        value: settings.hardwareDecoder,
                        onChanged: ctrl.setHardwareDecoder,
                      ),
                    ),
                    CupertinoListTile.notched(
                      leading: _IosSettingsIcon(
                        icon: CupertinoIcons.speedometer,
                        color: CupertinoColors.systemTeal,
                      ),
                      title: Text(l10n.playbackSpeed),
                      additionalInfo: Text('${settings.defaultPlaybackSpeed}x'),
                      trailing: const CupertinoListTileChevron(),
                      onTap: () => _pickSpeed(context, settings, ctrl),
                    ),
                    CupertinoListTile.notched(
                      leading: _IosSettingsIcon(
                        icon: CupertinoIcons.captions_bubble_fill,
                        color: CupertinoColors.systemPurple,
                      ),
                      title: const Text('Auto-Detect Subtitles'),
                      trailing: CupertinoSwitch(
                        value: settings.autoDetectSubtitles,
                        onChanged: ctrl.setAutoDetectSubtitles,
                      ),
                    ),
                    CupertinoListTile.notched(
                      leading: _IosSettingsIcon(
                        icon: CupertinoIcons.textformat_size,
                        color: CupertinoColors.systemIndigo,
                      ),
                      title: const Text('Customize Subtitles'),
                      additionalInfo: Text('${settings.subtitleFontSize.round()} pt'),
                      trailing: const CupertinoListTileChevron(),
                      onTap: () => SubtitleCustomizerSheet.show(context),
                    ),
                  ],
                ),
                CupertinoListSection.insetGrouped(
                  header: Text(l10n.storageAndCache.toUpperCase()),
                  children: [
                    if (usage != null) ...[
                      CupertinoListTile.notched(
                        leading: _IosSettingsIcon(
                          icon: CupertinoIcons.music_note_2,
                          color: CupertinoColors.systemPink,
                        ),
                        title: const Text('Converted Audio'),
                        additionalInfo:
                            Text(Formatters.bytes(usage.convertedAudioBytes)),
                      ),
                      CupertinoListTile.notched(
                        leading: _IosSettingsIcon(
                          icon: CupertinoIcons.folder_fill,
                          color: CupertinoColors.systemBlue,
                        ),
                        title: const Text('Imported Media'),
                        additionalInfo: Text(
                          Formatters.bytes(
                            usage.importedAudioBytes + usage.importedVideosBytes,
                          ),
                        ),
                      ),
                      CupertinoListTile.notched(
                        leading: _IosSettingsIcon(
                          icon: CupertinoIcons.archivebox_fill,
                          color: CupertinoColors.systemGrey,
                        ),
                        title: const Text('Temporary Cache'),
                        additionalInfo: Text(Formatters.bytes(usage.cacheBytes)),
                      ),
                    ],
                    CupertinoListTile.notched(
                      title: Text(
                        l10n.clearCache,
                        style: const TextStyle(color: CupertinoColors.systemRed),
                      ),
                      onTap: () => _confirmClearCache(context, ref),
                    ),
                  ],
                ),
                CupertinoListSection.insetGrouped(
                  header: Text(l10n.aboutMediaHub.toUpperCase()),
                  children: [
                    CupertinoListTile.notched(
                      leading: _IosSettingsIcon(
                        icon: CupertinoIcons.play_rectangle_fill,
                        color: AppTheme.iosBlueDark,
                      ),
                      title: const Text('MediaHub'),
                      subtitle: const Text(
                        'Personal iOS Sideload Build · iOS 15+ Native UI',
                      ),
                      additionalInfo: const Text('v1.0.0'),
                    ),
                  ],
                ),
                const SizedBox(height: 92),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _pickFormat(
    BuildContext context,
    AppSettings settings,
    SettingsController ctrl,
  ) async {
    final l10n = AppLocalizations.of(context);
    await showCupertinoModalPopup<void>(
      context: context,
      builder: (ctx) => CupertinoActionSheet(
        title: Text(l10n.outputFormat),
        actions: AudioOutputFormat.values.map((fmt) {
          return CupertinoActionSheetAction(
            onPressed: () {
              Navigator.pop(ctx);
              ctrl.setDefaultFormat(fmt);
            },
            child: Text(
              settings.defaultFormat == fmt ? '✓ ${fmt.label}' : fmt.label,
            ),
          );
        }).toList(),
        cancelButton: CupertinoActionSheetAction(
          isDefaultAction: true,
          onPressed: () => Navigator.pop(ctx),
          child: Text(l10n.cancel),
        ),
      ),
    );
  }

  Future<void> _pickBitrate(
    BuildContext context,
    AppSettings settings,
    SettingsController ctrl,
  ) async {
    final l10n = AppLocalizations.of(context);
    await showCupertinoModalPopup<void>(
      context: context,
      builder: (ctx) => CupertinoActionSheet(
        title: Text(l10n.bitrate),
        actions: ConversionOptions.supportedBitrates.map((b) {
          return CupertinoActionSheetAction(
            onPressed: () {
              Navigator.pop(ctx);
              ctrl.setDefaultBitrate(b);
            },
            child: Text(
              settings.defaultBitrateKbps == b ? '✓ $b kbps' : '$b kbps',
            ),
          );
        }).toList(),
        cancelButton: CupertinoActionSheetAction(
          isDefaultAction: true,
          onPressed: () => Navigator.pop(ctx),
          child: Text(l10n.cancel),
        ),
      ),
    );
  }

  Future<void> _pickSpeed(
    BuildContext context,
    AppSettings settings,
    SettingsController ctrl,
  ) async {
    final l10n = AppLocalizations.of(context);
    await showCupertinoModalPopup<void>(
      context: context,
      builder: (ctx) => CupertinoActionSheet(
        title: Text(l10n.playbackSpeed),
        actions: const [0.75, 1.0, 1.25, 1.5, 2.0].map((s) {
          return CupertinoActionSheetAction(
            onPressed: () {
              Navigator.pop(ctx);
              ctrl.setDefaultPlaybackSpeed(s);
            },
            child: Text(
              (settings.defaultPlaybackSpeed - s).abs() < 0.01
                  ? '✓ ${s}x'
                  : '${s}x',
            ),
          );
        }).toList(),
        cancelButton: CupertinoActionSheetAction(
          isDefaultAction: true,
          onPressed: () => Navigator.pop(ctx),
          child: Text(l10n.cancel),
        ),
      ),
    );
  }

  Future<void> _confirmClearCache(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showCupertinoDialog<bool>(
      context: context,
      builder: (ctx) => CupertinoAlertDialog(
        title: Text(l10n.clearCache),
        content: const Padding(
          padding: EdgeInsets.only(top: 6),
          child: Text('Clear temporary files and cached artwork?'),
        ),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.cancel),
          ),
          CupertinoDialogAction(
            isDestructiveAction: true,
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.clearCache),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    await StorageService.clearTempCache();
    PaintingBinding.instance.imageCache.clear();
    ref.invalidate(storageUsageProvider);
    if (context.mounted) {
      await showCupertinoDialog<void>(
        context: context,
        builder: (ctx) => CupertinoAlertDialog(
          title: Text(l10n.cacheCleared),
          actions: [
            CupertinoDialogAction(
              isDefaultAction: true,
              onPressed: () => Navigator.pop(ctx),
              child: Text(l10n.close),
            ),
          ],
        ),
      );
    }
  }
}

class _IosSettingsIcon extends StatelessWidget {
  const _IosSettingsIcon({required this.icon, required this.color});

  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(7),
      ),
      child: Icon(icon, size: 17, color: CupertinoColors.white),
    );
  }
}
