import 'dart:io';
import 'dart:ui';

import 'package:audio_service/audio_service.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../l10n/generated/app_localizations.dart';
import 'audio_providers.dart';

class AudioMiniPlayerBar extends ConsumerWidget {
  const AudioMiniPlayerBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final item = ref.watch(currentMediaItemProvider).valueOrNull;
    final state = ref.watch(playbackStateProvider).valueOrNull;
    if (item == null || state == null) return const SizedBox.shrink();
    if (state.processingState == AudioProcessingState.idle) {
      return const SizedBox.shrink();
    }

    final handler = ref.read(audioHandlerProvider);
    final isDark = CupertinoTheme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: () => context.push('/audio-player'),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: (isDark
                      ? const Color(0xFF1C1C1E)
                      : CupertinoColors.systemBackground)
                  .withValues(alpha: 0.84),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: AppTheme.separator(context),
                width: 0.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: CupertinoColors.black.withValues(alpha: 0.22),
                  blurRadius: 18,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Row(
              children: [
                _ArtworkBox(artUri: item.artUri, size: 42),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        item.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.label(context),
                        ),
                      ),
                      Text(
                        item.artist ?? '',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          color: AppTheme.secondaryLabel(context),
                        ),
                      ),
                    ],
                  ),
                ),
                CupertinoButton(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  minimumSize: Size.zero,
                  onPressed: state.playing ? handler.pause : handler.play,
                  child: Icon(
                    state.playing
                        ? CupertinoIcons.pause_fill
                        : CupertinoIcons.play_fill,
                    size: 22,
                    color: AppTheme.label(context),
                  ),
                ),
                CupertinoButton(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  minimumSize: Size.zero,
                  onPressed: handler.skipToNext,
                  child: Icon(
                    CupertinoIcons.forward_fill,
                    size: 20,
                    color: AppTheme.label(context),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class FullAudioPlayerScreen extends ConsumerStatefulWidget {
  const FullAudioPlayerScreen({super.key});

  @override
  ConsumerState<FullAudioPlayerScreen> createState() =>
      _FullAudioPlayerScreenState();
}

class _FullAudioPlayerScreenState extends ConsumerState<FullAudioPlayerScreen> {
  bool _isScrubbing = false;
  double _scrubPositionMs = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final handler = ref.watch(audioHandlerProvider);
    final item = ref.watch(currentMediaItemProvider).valueOrNull;
    final state = ref.watch(playbackStateProvider).valueOrNull;
    final theme = CupertinoTheme.of(context);

    return CupertinoPageScaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      child: SafeArea(
        child: item == null || state == null
            ? const SizedBox.shrink()
            : Padding(
                padding: const EdgeInsets.fromLTRB(26, 8, 26, 20),
                child: Column(
                  children: [
                    // Apple Music iOS modal grabber
                    GestureDetector(
                      onTap: () => context.pop(),
                      child: Container(
                        width: 40,
                        height: 5,
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          color: CupertinoColors.systemGrey3.resolveFrom(context),
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        CupertinoButton(
                          padding: EdgeInsets.zero,
                          onPressed: () => context.pop(),
                          child: Icon(
                            CupertinoIcons.chevron_down,
                            size: 24,
                            color: AppTheme.secondaryLabel(context),
                          ),
                        ),
                        Expanded(
                          child: Text(
                            item.album ?? l10n.navAudio,
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.secondaryLabel(context),
                            ),
                          ),
                        ),
                        CupertinoButton(
                          padding: EdgeInsets.zero,
                          onPressed: () =>
                              _showSleepTimerSheet(context, handler.setSleepTimer),
                          child: Icon(
                            CupertinoIcons.moon_stars,
                            size: 22,
                            color: theme.primaryColor,
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: CupertinoColors.black.withValues(alpha: 0.42),
                            blurRadius: 36,
                            offset: const Offset(0, 18),
                          ),
                        ],
                      ),
                      child: _ArtworkBox(artUri: item.artUri, size: 280),
                    ),
                    const SizedBox(height: 32),
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(
                        item.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.4,
                          color: AppTheme.label(context),
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(
                        item.artist ?? '',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 17,
                          color: AppTheme.secondaryLabel(context),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    StreamBuilder<Duration>(
                      stream: handler.player.positionStream,
                      builder: (context, posSnap) {
                        final streamPos = posSnap.data ?? state.position;
                        final total = item.duration ??
                            handler.player.duration ??
                            Duration.zero;
                        final maxMs =
                            total.inMilliseconds > 0 ? total.inMilliseconds : 1;
                        final curMs = _isScrubbing
                            ? _scrubPositionMs.clamp(0, maxMs.toDouble())
                            : streamPos.inMilliseconds
                                .clamp(0, maxMs)
                                .toDouble();
                        final displayPos = Duration(milliseconds: curMs.round());
                        return Column(
                          children: [
                            SizedBox(
                              width: double.infinity,
                              child: CupertinoSlider(
                                value: curMs,
                                max: maxMs.toDouble(),
                                onChangeStart: (v) {
                                  HapticFeedback.selectionClick();
                                  setState(() {
                                    _isScrubbing = true;
                                    _scrubPositionMs = v;
                                  });
                                },
                                onChanged: (v) {
                                  setState(() => _scrubPositionMs = v);
                                },
                                onChangeEnd: (v) async {
                                  await handler.seek(
                                    Duration(milliseconds: v.round()),
                                  );
                                  if (mounted) {
                                    setState(() => _isScrubbing = false);
                                  }
                                },
                              ),
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  Formatters.duration(displayPos),
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: AppTheme.secondaryLabel(context),
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                                Text(
                                  Formatters.duration(total),
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: AppTheme.secondaryLabel(context),
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 18),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        CupertinoButton(
                          padding: EdgeInsets.zero,
                          onPressed: () {
                            HapticFeedback.selectionClick();
                            final next = state.shuffleMode ==
                                    AudioServiceShuffleMode.none
                                ? AudioServiceShuffleMode.all
                                : AudioServiceShuffleMode.none;
                            handler.setShuffleMode(next);
                          },
                          child: Icon(
                            CupertinoIcons.shuffle,
                            size: 22,
                            color: state.shuffleMode !=
                                    AudioServiceShuffleMode.none
                                ? theme.primaryColor
                                : AppTheme.secondaryLabel(context),
                          ),
                        ),
                        CupertinoButton(
                          padding: EdgeInsets.zero,
                          onPressed: handler.skipToPrevious,
                          child: Icon(
                            CupertinoIcons.backward_fill,
                            size: 32,
                            color: AppTheme.label(context),
                          ),
                        ),
                        CupertinoButton(
                          padding: EdgeInsets.zero,
                          onPressed: () {
                            HapticFeedback.lightImpact();
                            if (state.playing) {
                              handler.pause();
                            } else {
                              handler.play();
                            }
                          },
                          child: Icon(
                            state.playing
                                ? CupertinoIcons.pause_circle_fill
                                : CupertinoIcons.play_circle_fill,
                            size: 68,
                            color: AppTheme.label(context),
                          ),
                        ),
                        CupertinoButton(
                          padding: EdgeInsets.zero,
                          onPressed: handler.skipToNext,
                          child: Icon(
                            CupertinoIcons.forward_fill,
                            size: 32,
                            color: AppTheme.label(context),
                          ),
                        ),
                        CupertinoButton(
                          padding: EdgeInsets.zero,
                          onPressed: () {
                            HapticFeedback.selectionClick();
                            final next = switch (state.repeatMode) {
                              AudioServiceRepeatMode.none =>
                                AudioServiceRepeatMode.all,
                              AudioServiceRepeatMode.all =>
                                AudioServiceRepeatMode.one,
                              _ => AudioServiceRepeatMode.none,
                            };
                            handler.setRepeatMode(next);
                          },
                          child: Icon(
                            state.repeatMode == AudioServiceRepeatMode.one
                                ? CupertinoIcons.repeat_1
                                : CupertinoIcons.repeat,
                            size: 22,
                            color:
                                state.repeatMode != AudioServiceRepeatMode.none
                                    ? theme.primaryColor
                                    : AppTheme.secondaryLabel(context),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    CupertinoButton(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      color: AppTheme.tertiaryFill(context),
                      borderRadius: BorderRadius.circular(18),
                      onPressed: () =>
                          _showSpeedSheet(context, state.speed, handler.setSpeed),
                      child: Text(
                        '${state.speed}x',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.label(context),
                        ),
                      ),
                    ),
                    const Spacer(),
                  ],
                ),
              ),
      ),
    );
  }

  Future<void> _showSleepTimerSheet(
    BuildContext context,
    void Function(Duration?) onSelected,
  ) async {
    final l10n = AppLocalizations.of(context);
    await showCupertinoModalPopup<void>(
      context: context,
      builder: (ctx) => CupertinoActionSheet(
        title: Text(l10n.sleepTimer),
        actions: [
          CupertinoActionSheetAction(
            onPressed: () {
              Navigator.pop(ctx);
              onSelected(null);
            },
            child: Text(l10n.sleepOff),
          ),
          for (final mins in [15, 30, 45, 60])
            CupertinoActionSheetAction(
              onPressed: () {
                Navigator.pop(ctx);
                onSelected(Duration(minutes: mins));
              },
              child: Text('$mins min'),
            ),
        ],
        cancelButton: CupertinoActionSheetAction(
          isDefaultAction: true,
          onPressed: () => Navigator.pop(ctx),
          child: Text(l10n.cancel),
        ),
      ),
    );
  }

  Future<void> _showSpeedSheet(
    BuildContext context,
    double currentSpeed,
    Future<void> Function(double) onSelected,
  ) async {
    final l10n = AppLocalizations.of(context);
    await showCupertinoModalPopup<void>(
      context: context,
      builder: (ctx) => CupertinoActionSheet(
        title: Text(l10n.playbackSpeed),
        actions: [
          for (final spd in [0.75, 1.0, 1.25, 1.5, 2.0])
            CupertinoActionSheetAction(
              onPressed: () {
                Navigator.pop(ctx);
                onSelected(spd);
              },
              child: Text(
                (currentSpeed - spd).abs() < 0.05 ? '✓ ${spd}x' : '${spd}x',
              ),
            ),
        ],
        cancelButton: CupertinoActionSheetAction(
          isDefaultAction: true,
          onPressed: () => Navigator.pop(ctx),
          child: Text(l10n.cancel),
        ),
      ),
    );
  }
}

class _ArtworkBox extends StatelessWidget {
  const _ArtworkBox({required this.artUri, required this.size});

  final Uri? artUri;
  final double size;

  @override
  Widget build(BuildContext context) {
    Widget child = Container(
      color: AppTheme.groupedSurface(context),
      child: Icon(
        CupertinoIcons.music_note,
        size: size * 0.4,
        color: AppTheme.secondaryLabel(context),
      ),
    );

    if (artUri != null && artUri!.isScheme('file')) {
      final file = File.fromUri(artUri!);
      if (file.existsSync()) {
        child = Image.file(file, fit: BoxFit.cover);
      }
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(size > 100 ? 20 : 9),
      child: SizedBox(width: size, height: size, child: child),
    );
  }
}
