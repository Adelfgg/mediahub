import 'package:flutter/material.dart';

import '../../../../core/utils/context_ext.dart';
import '../../../../core/utils/formatters.dart';

class PlayerControlsOverlay extends StatelessWidget {
  const PlayerControlsOverlay({
    super.key,
    required this.visible,
    required this.title,
    required this.isLive,
    required this.isPlaying,
    required this.isBuffering,
    required this.position,
    required this.duration,
    required this.speed,
    required this.rotationLocked,
    required this.isLandscape,
    required this.onBack,
    required this.onPlayPause,
    required this.onSeek,
    required this.onSeekRelative,
    required this.onPip,
    required this.onAudioTracks,
    required this.onSubtitles,
    required this.onSpeed,
    required this.onAspect,
    required this.onToggleRotationLock,
    required this.onToggleFullscreen,
  });

  final bool visible;
  final String title;
  final bool isLive;
  final bool isPlaying;
  final bool isBuffering;
  final Duration position;
  final Duration duration;
  final double speed;
  final bool rotationLocked;
  final bool isLandscape;
  final VoidCallback onBack;
  final VoidCallback onPlayPause;
  final ValueChanged<Duration> onSeek;
  final ValueChanged<Duration> onSeekRelative;
  final VoidCallback onPip;
  final VoidCallback onAudioTracks;
  final VoidCallback onSubtitles;
  final VoidCallback onSpeed;
  final VoidCallback onAspect;
  final VoidCallback onToggleRotationLock;
  final VoidCallback onToggleFullscreen;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final maxMs = duration.inMilliseconds.toDouble();
    final curMs = position.inMilliseconds.toDouble().clamp(0.0, maxMs > 0 ? maxMs : 1.0);

    return IgnorePointer(
      ignoring: !visible,
      child: AnimatedOpacity(
        opacity: visible ? 1.0 : 0.0,
        duration: const Duration(milliseconds: 220),
        child: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.black87,
                Colors.transparent,
                Colors.transparent,
                Colors.black87,
              ],
              stops: [0.0, 0.28, 0.72, 1.0],
            ),
          ),
          child: SafeArea(
            child: Column(
              children: [
                // Top bar
                Row(
                  children: [
                    IconButton(
                      color: Colors.white,
                      icon: const Icon(Icons.arrow_back_ios_new_rounded),
                      onPressed: onBack,
                    ),
                    Expanded(
                      child: Row(
                        children: [
                          if (isLive) ...[
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              margin: const EdgeInsetsDirectional.only(end: 8),
                              decoration: BoxDecoration(
                                color: Colors.redAccent,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                l10n.liveBadge,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                          Expanded(
                            child: Text(
                              title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      color: Colors.white,
                      tooltip: l10n.pip,
                      icon: const Icon(Icons.picture_in_picture_alt_rounded),
                      onPressed: onPip,
                    ),
                    IconButton(
                      color: Colors.white,
                      tooltip: l10n.audioTracks,
                      icon: const Icon(Icons.audiotrack_rounded),
                      onPressed: onAudioTracks,
                    ),
                    IconButton(
                      color: Colors.white,
                      tooltip: l10n.subtitleTracks,
                      icon: const Icon(Icons.subtitles_outlined),
                      onPressed: onSubtitles,
                    ),
                  ],
                ),

                // Center transport controls
                Expanded(
                  child: Center(
                    child: isBuffering
                        ? const CircularProgressIndicator(color: Colors.white)
                        : Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (!isLive)
                                IconButton(
                                  iconSize: 38,
                                  color: Colors.white,
                                  icon: const Icon(Icons.replay_10_rounded),
                                  onPressed: () => onSeekRelative(const Duration(seconds: -10)),
                                ),
                              const SizedBox(width: 20),
                              Material(
                                color: Colors.black45,
                                shape: const CircleBorder(),
                                child: IconButton(
                                  iconSize: 54,
                                  color: Colors.white,
                                  icon: Icon(
                                    isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                                  ),
                                  onPressed: onPlayPause,
                                ),
                              ),
                              const SizedBox(width: 20),
                              if (!isLive)
                                IconButton(
                                  iconSize: 38,
                                  color: Colors.white,
                                  icon: const Icon(Icons.forward_10_rounded),
                                  onPressed: () => onSeekRelative(const Duration(seconds: 10)),
                                ),
                            ],
                          ),
                  ),
                ),

                // Bottom controls
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (!isLive && maxMs > 0)
                        Row(
                          children: [
                            Text(
                              Formatters.duration(position),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontFeatures: [FontFeature.tabularFigures()],
                              ),
                            ),
                            Expanded(
                              child: SliderTheme(
                                data: SliderTheme.of(context).copyWith(
                                  activeTrackColor: Colors.white,
                                  inactiveTrackColor: Colors.white30,
                                  thumbColor: Colors.white,
                                ),
                                child: Slider(
                                  min: 0,
                                  max: maxMs,
                                  value: curMs,
                                  onChanged: (v) => onSeek(Duration(milliseconds: v.round())),
                                ),
                              ),
                            ),
                            Text(
                              Formatters.duration(duration),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontFeatures: [FontFeature.tabularFigures()],
                              ),
                            ),
                          ],
                        ),
                      Row(
                        children: [
                          TextButton(
                            onPressed: onSpeed,
                            child: Text(
                              '${speed}x',
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
                            ),
                          ),
                          IconButton(
                            color: Colors.white,
                            tooltip: l10n.aspectRatio,
                            icon: const Icon(Icons.aspect_ratio_rounded, size: 20),
                            onPressed: onAspect,
                          ),
                          IconButton(
                            color: rotationLocked ? Colors.amberAccent : Colors.white,
                            tooltip: rotationLocked ? l10n.rotationLocked : l10n.rotationUnlocked,
                            icon: Icon(
                              rotationLocked
                                  ? Icons.screen_lock_rotation_rounded
                                  : Icons.screen_rotation_rounded,
                              size: 20,
                            ),
                            onPressed: onToggleRotationLock,
                          ),
                          const Spacer(),
                          IconButton(
                            color: Colors.white,
                            icon: Icon(
                              isLandscape ? Icons.fullscreen_exit_rounded : Icons.fullscreen_rounded,
                            ),
                            onPressed: onToggleFullscreen,
                          ),
                        ],
                      ),
                    ],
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
