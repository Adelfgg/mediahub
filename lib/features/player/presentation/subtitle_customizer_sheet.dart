import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../settings/presentation/settings_provider.dart';

class SubtitleCustomizerSheet extends ConsumerWidget {
  const SubtitleCustomizerSheet({
    super.key,
    this.onDelayChanged,
  });

  final ValueChanged<double>? onDelayChanged;

  static const List<(String, int)> _colorPresets = [
    ('White', 0xFFFFFFFF),
    ('Yellow', 0xFFFFD60A),
    ('Cyan', 0xFF64D2FF),
    ('Green', 0xFF30D158),
  ];

  static Future<void> show(
    BuildContext context, {
    ValueChanged<double>? onDelayChanged,
  }) {
    return showCupertinoModalPopup<void>(
      context: context,
      builder: (ctx) => FractionallySizedBox(
        heightFactor: 0.84,
        child: ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          child: SubtitleCustomizerSheet(onDelayChanged: onDelayChanged),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsControllerProvider);
    final ctrl = ref.read(settingsControllerProvider.notifier);
    final l10n = AppLocalizations.of(context);
    final theme = CupertinoTheme.of(context);
    final isAr = settings.locale.languageCode == 'ar';

    return CupertinoPageScaffold(
      backgroundColor:
          CupertinoColors.systemGroupedBackground.resolveFrom(context),
      navigationBar: CupertinoNavigationBar(
        middle: const Text('Customize Subtitles'),
        backgroundColor: theme.barBackgroundColor,
        leading: CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: () {
            HapticFeedback.selectionClick();
            ctrl.resetSubtitleStyle();
            onDelayChanged?.call(0.0);
          },
          child: const Text('Reset'),
        ),
        trailing: CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.close),
        ),
      ),
      child: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.only(bottom: 32),
          children: [
            // Live visual subtitle preview over dark cinema frame
            Container(
              height: 150,
              margin: const EdgeInsets.fromLTRB(16, 16, 16, 6),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF0B1120),
                    Color(0xFF1A2540),
                    Color(0xFF090D16),
                  ],
                ),
                border: Border.all(
                  color: AppTheme.separator(context),
                  width: 0.5,
                ),
              ),
              child: Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    16,
                    12,
                    16,
                    (settings.subtitleBottomPadding * 0.45).clamp(8.0, 56.0),
                  ),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Color.fromRGBO(
                        0,
                        0,
                        0,
                        settings.subtitleBgOpacity,
                      ),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      isAr
                          ? 'معاينة الترجمة المباشرة — MediaHub'
                          : 'Live Subtitle Preview — MediaHub',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: settings.subtitleFontSize,
                        color: Color(settings.subtitleTextColorValue),
                        fontWeight: settings.subtitleBold
                            ? FontWeight.w700
                            : FontWeight.w500,
                        height: 1.3,
                        shadows: const [
                          Shadow(
                            blurRadius: 4,
                            color: CupertinoColors.black,
                            offset: Offset(0, 1),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),

            CupertinoListSection.insetGrouped(
              header: const Text('AUTO-DETECTION'),
              children: [
                CupertinoListTile.notched(
                  title: const Text('Auto-Detect Subtitle Files'),
                  subtitle: const Text(
                    'Matches sidecar & Files → MediaHub/Subtitles automatically',
                  ),
                  trailing: CupertinoSwitch(
                    value: settings.autoDetectSubtitles,
                    onChanged: ctrl.setAutoDetectSubtitles,
                  ),
                ),
              ],
            ),

            CupertinoListSection.insetGrouped(
              header: const Text('APPEARANCE'),
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Font Size', style: TextStyle(fontSize: 15)),
                          Text(
                            '${settings.subtitleFontSize.round()} pt',
                            style: TextStyle(
                              fontSize: 14,
                              color: AppTheme.secondaryLabel(context),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(
                        width: double.infinity,
                        child: CupertinoSlider(
                          value: settings.subtitleFontSize,
                          min: 14,
                          max: 44,
                          divisions: 30,
                          onChanged: ctrl.setSubtitleFontSize,
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Text Color', style: TextStyle(fontSize: 15)),
                      Row(
                        children: _colorPresets.map((preset) {
                          final selected =
                              settings.subtitleTextColorValue == preset.$2;
                          return GestureDetector(
                            onTap: () {
                              HapticFeedback.selectionClick();
                              ctrl.setSubtitleTextColor(preset.$2);
                            },
                            child: Container(
                              width: 28,
                              height: 28,
                              margin: const EdgeInsets.only(left: 10),
                              decoration: BoxDecoration(
                                color: Color(preset.$2),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: selected
                                      ? theme.primaryColor
                                      : AppTheme.separator(context),
                                  width: selected ? 3 : 1,
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Background Opacity',
                            style: TextStyle(fontSize: 15),
                          ),
                          Text(
                            '${(settings.subtitleBgOpacity * 100).round()}%',
                            style: TextStyle(
                              fontSize: 14,
                              color: AppTheme.secondaryLabel(context),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(
                        width: double.infinity,
                        child: CupertinoSlider(
                          value: settings.subtitleBgOpacity,
                          min: 0.0,
                          max: 1.0,
                          divisions: 20,
                          onChanged: ctrl.setSubtitleBgOpacity,
                        ),
                      ),
                    ],
                  ),
                ),
                CupertinoListTile.notched(
                  title: const Text('Bold Text'),
                  trailing: CupertinoSwitch(
                    value: settings.subtitleBold,
                    onChanged: ctrl.setSubtitleBold,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Vertical Position',
                            style: TextStyle(fontSize: 15),
                          ),
                          Text(
                            '${settings.subtitleBottomPadding.round()} px',
                            style: TextStyle(
                              fontSize: 14,
                              color: AppTheme.secondaryLabel(context),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(
                        width: double.infinity,
                        child: CupertinoSlider(
                          value: settings.subtitleBottomPadding,
                          min: 8,
                          max: 120,
                          divisions: 28,
                          onChanged: ctrl.setSubtitleBottomPadding,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            CupertinoListSection.insetGrouped(
              header: const Text('TIMING SYNC OFFSET'),
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      CupertinoButton(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        color: AppTheme.tertiaryFill(context),
                        borderRadius: BorderRadius.circular(10),
                        minimumSize: Size.zero,
                        onPressed: () {
                          HapticFeedback.selectionClick();
                          final next =
                              (settings.subtitleDelaySeconds - 0.5).clamp(-10.0, 10.0);
                          ctrl.setSubtitleDelaySeconds(next);
                          onDelayChanged?.call(next);
                        },
                        child: Text(
                          '-0.5s',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.label(context),
                          ),
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          HapticFeedback.selectionClick();
                          ctrl.setSubtitleDelaySeconds(0.0);
                          onDelayChanged?.call(0.0);
                        },
                        child: Column(
                          children: [
                            Text(
                              '${settings.subtitleDelaySeconds >= 0 ? "+" : ""}${settings.subtitleDelaySeconds.toStringAsFixed(1)}s',
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                                fontFeatures: [FontFeature.tabularFigures()],
                              ),
                            ),
                            Text(
                              'Tap to reset',
                              style: TextStyle(
                                fontSize: 11,
                                color: AppTheme.secondaryLabel(context),
                              ),
                            ),
                          ],
                        ),
                      ),
                      CupertinoButton(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        color: AppTheme.tertiaryFill(context),
                        borderRadius: BorderRadius.circular(10),
                        minimumSize: Size.zero,
                        onPressed: () {
                          HapticFeedback.selectionClick();
                          final next =
                              (settings.subtitleDelaySeconds + 0.5).clamp(-10.0, 10.0);
                          ctrl.setSubtitleDelaySeconds(next);
                          onDelayChanged?.call(next);
                        },
                        child: Text(
                          '+0.5s',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.label(context),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
