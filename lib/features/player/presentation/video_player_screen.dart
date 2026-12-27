import 'dart:async';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';
import 'package:screen_brightness/screen_brightness.dart';
import 'package:volume_controller/volume_controller.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/logging/app_logger.dart';
import '../../../core/providers/core_providers.dart';
import '../../../core/utils/context_ext.dart';
import '../../../core/utils/formatters.dart';
import '../../audio/data/audio_handler.dart';
import '../../settings/presentation/settings_controller.dart';
import '../data/native_pip_player.dart';
import '../domain/player_media.dart';
import 'widgets/player_controls_overlay.dart';
import 'widgets/player_sheets.dart';

/// Shared video player for local videos, direct URLs, M3U channels, and Xtream streams.
///
/// Primary engine: `media_kit` (`libmpv`) — supports `.ts`, `.mkv`, `.m3u8`, custom HTTP
/// headers, audio/subtitle track switching, and external `.srt`/`.vtt` subtitles.
///
/// Native PiP fallback: On iOS, `libmpv` renders to a Flutter texture rather than an
/// `AVPlayerLayer`, so native Picture-in-Picture is provided via `NativePipPlayer`
/// (`AVPlayerViewController`) for AVPlayer-compatible media (`.mp4`, `.mov`, `.m4v`, `.m3u8`).
class VideoPlayerScreen extends ConsumerStatefulWidget {
  const VideoPlayerScreen({super.key, required this.media});
  final PlayerMedia media;

  @override
  ConsumerState<VideoPlayerScreen> createState() => _VideoPlayerScreenState();
}

class _VideoPlayerScreenState extends ConsumerState<VideoPlayerScreen>
    with WidgetsBindingObserver {
  static const _maxReconnectAttempts = 5;

  late final Player _player;
  late final VideoController _controller;

  final List<StreamSubscription<dynamic>> _subs = [];
  Timer? _hideTimer;
  Timer? _progressSaveTimer;
  Timer? _reconnectTimer;
  Timer? _hudTimer;

  bool _controlsVisible = true;
  bool _playing = false;
  bool _buffering = true;
  String? _errorMessage;
  int _reconnectAttempt = 0;

  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;
  double _speed = 1.0;
  VideoAspectMode _aspectMode = VideoAspectMode.fit;
  bool _rotationLocked = false;
  bool _isLandscape = false;

  // Gesture state
  String? _hudText;
  IconData? _hudIcon;
  double _dragStartValue = 0;
  double _dragStartX = 0;
  Duration _seekDragStart = Duration.zero;
  Duration? _seekDragTarget;
  bool _isBrightnessDrag = false;
  _DragMode _dragMode = _DragMode.none;
  bool _pinchHandled = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final settings = ref.read(settingsControllerProvider);
    _speed = settings.defaultPlaybackSpeed;

    // Pause background audio player if active.
    unawaited(ref.read(audioHandlerProvider).pause());

    _player = Player(
      configuration: const PlayerConfiguration(
        bufferSize: 32 * 1024 * 1024,
      ),
    );
    _controller = VideoController(
      _player,
      configuration: VideoControllerConfiguration(
        enableHardwareAcceleration: settings.hardwareDecoder,
      ),
    );

    VolumeController.instance.showSystemUI = false;
    WakelockPlus.enable();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);

    _bindStreams();
    unawaited(_openMedia());
    _scheduleHide();

    if (!widget.media.isLive) {
      _progressSaveTimer = Timer.periodic(
        const Duration(seconds: 5),
        (_) => _saveProgress(),
      );
    }
  }

  void _bindStreams() {
    _subs.add(_player.stream.playing.listen((v) {
      if (mounted) setState(() => _playing = v);
    }));
    _subs.add(_player.stream.buffering.listen((v) {
      if (mounted) setState(() => _buffering = v);
    }));
    _subs.add(_player.stream.position.listen((v) {
      if (mounted) setState(() => _position = v);
    }));
    _subs.add(_player.stream.duration.listen((v) {
      if (mounted) setState(() => _duration = v);
    }));
    _subs.add(_player.stream.error.listen((err) {
      if (err.trim().isEmpty) return;
      AppLogger.w('media_kit error: $err');
      if (!mounted) return;
      setState(() => _errorMessage = err);
      _maybeAutoReconnect();
    }));
  }

  Future<void> _openMedia({Duration? startPosition}) async {
    setState(() {
      _errorMessage = null;
      _buffering = true;
    });

    Duration? resumeAt = startPosition;
    if (resumeAt == null && !widget.media.isLive) {
      final saved = await ref.read(appDatabaseProvider).progressFor(widget.media.mediaKey);
      if (saved != null && saved.positionMs > 5000) {
        final durMs = saved.durationMs;
        if (durMs == 0 || saved.positionMs < durMs * 0.95) {
          resumeAt = Duration(milliseconds: saved.positionMs);
        }
      }
    }

    try {
      await _player.open(
        Media(
          widget.media.uri,
          httpHeaders: widget.media.headers,
          start: resumeAt,
        ),
      );
      await _player.setRate(_speed);
      _reconnectAttempt = 0;
    } catch (e, st) {
      AppLogger.e('Failed to open media ${widget.media.uri}', e, st);
      if (mounted) setState(() => _errorMessage = e.toString());
      _maybeAutoReconnect();
    }
  }

  void _maybeAutoReconnect() {
    if (!widget.media.isLive) return;
    final autoReconnect = ref.read(settingsControllerProvider).autoReconnectLive;
    if (!autoReconnect || _reconnectAttempt >= _maxReconnectAttempts) return;
    _reconnectTimer?.cancel();
    _reconnectAttempt++;
    final delay = Duration(seconds: (1 << (_reconnectAttempt - 1)).clamp(1, 15));
    _reconnectTimer = Timer(delay, () {
      if (mounted) _openMedia();
    });
  }

  Future<void> _saveProgress() async {
    if (widget.media.isLive) return;
    if (_position < const Duration(seconds: 3)) return;
    final db = ref.read(appDatabaseProvider);
    if (_duration > Duration.zero &&
        _position.inMilliseconds >= _duration.inMilliseconds * 0.95) {
      await db.clearProgress(widget.media.mediaKey);
    } else {
      await db.saveProgress(widget.media.mediaKey, _position, _duration);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _hideTimer?.cancel();
    _progressSaveTimer?.cancel();
    _reconnectTimer?.cancel();
    _hudTimer?.cancel();
    unawaited(_saveProgress());
    for (final s in _subs) {
      s.cancel();
    }
    unawaited(_player.dispose());
    WakelockPlus.disable();
    unawaited(ScreenBrightness.instance.resetApplicationScreenBrightness());
    VolumeController.instance.showSystemUI = true;
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    super.dispose();
  }

  void _scheduleHide() {
    _hideTimer?.cancel();
    _hideTimer = Timer(const Duration(seconds: 4), () {
      if (mounted && _playing) setState(() => _controlsVisible = false);
    });
  }

  void _toggleControls() {
    setState(() => _controlsVisible = !_controlsVisible);
    if (_controlsVisible) _scheduleHide();
  }

  void _showHud(IconData icon, String text) {
    setState(() {
      _hudIcon = icon;
      _hudText = text;
    });
    _hudTimer?.cancel();
    _hudTimer = Timer(const Duration(milliseconds: 900), () {
      if (mounted) setState(() => _hudText = null);
    });
  }

  Future<void> _enterPip() async {
    final l10n = context.l10n;
    if (!widget.media.canUseNativePip) {
      context.showSnack(l10n.pipUnsupportedFormat);
      return;
    }
    await _player.pause();
    final res = await NativePipPlayer.present(
      uri: widget.media.uri,
      headers: widget.media.headers,
      positionMs: _position.inMilliseconds,
      rate: _speed,
      title: widget.media.title,
      isLive: widget.media.isLive,
    );
    if (!mounted) return;
    if (res != null) {
      if (!widget.media.isLive) {
        await _player.seek(Duration(milliseconds: res.positionMs));
      }
      if (res.wasPlaying) await _player.play();
    } else {
      context.showSnack(l10n.pipUnsupportedFormat);
    }
  }

  Future<void> _loadExternalSubtitle() async {
    final picked = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: AppConstants.subtitleExtensions.toList(),
    );
    if (picked?.path == null) return;
    await _player.setSubtitleTrack(SubtitleTrack.uri(Uri.file(picked!.path!).toString()));
  }

  void _toggleRotationLock() {
    setState(() => _rotationLocked = !_rotationLocked);
    if (_rotationLocked) {
      final orientations = _isLandscape
          ? [DeviceOrientation.landscapeLeft, DeviceOrientation.landscapeRight]
          : [DeviceOrientation.portraitUp];
      SystemChrome.setPreferredOrientations(orientations);
      _showHud(Icons.screen_lock_rotation_rounded, context.l10n.rotationLocked);
    } else {
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.portraitUp,
        DeviceOrientation.landscapeLeft,
        DeviceOrientation.landscapeRight,
      ]);
      _showHud(Icons.screen_rotation_rounded, context.l10n.rotationUnlocked);
    }
  }

  void _toggleFullscreen() {
    setState(() => _isLandscape = !_isLandscape);
    SystemChrome.setPreferredOrientations(
      _isLandscape
          ? [DeviceOrientation.landscapeLeft, DeviceOrientation.landscapeRight]
          : [DeviceOrientation.portraitUp],
    );
  }

  BoxFit get _boxFit => switch (_aspectMode) {
        VideoAspectMode.cover => BoxFit.cover,
        VideoAspectMode.fill => BoxFit.fill,
        _ => BoxFit.contain,
      };

  double? get _aspectRatio => switch (_aspectMode) {
        VideoAspectMode.ratio16x9 => 16 / 9,
        VideoAspectMode.ratio4x3 => 4 / 3,
        _ => null,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final size = MediaQuery.sizeOf(context);

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Video surface
          Center(
            child: Video(
              controller: _controller,
              controls: NoVideoControls,
              fit: _boxFit,
              aspectRatio: _aspectRatio,
              // Continue audio playback when app goes to background.
              pauseUponEnteringBackgroundMode: false,
            ),
          ),

          // Gesture layer (tap, double-tap ±10s, vertical brightness/volume, horizontal seek, pinch zoom)
          GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTap: _toggleControls,
            onDoubleTapDown: (d) {
              if (widget.media.isLive) {
                _player.playOrPause();
                return;
              }
              final x = d.localPosition.dx;
              if (x < size.width * 0.35) {
                _seekRelative(const Duration(seconds: -10));
                _showHud(Icons.replay_10_rounded, '-10s');
              } else if (x > size.width * 0.65) {
                _seekRelative(const Duration(seconds: 10));
                _showHud(Icons.forward_10_rounded, '+10s');
              } else {
                _player.playOrPause();
              }
            },
            onDoubleTap: () {},
            onScaleStart: (d) async {
              _dragMode = _DragMode.none;
              _pinchHandled = false;
              _dragStartX = d.localFocalPoint.dx;
              _seekDragStart = _position;
              _seekDragTarget = null;
              _isBrightnessDrag = d.localFocalPoint.dx < size.width / 2;
              if (d.pointerCount == 1) {
                _dragStartValue = _isBrightnessDrag
                    ? await ScreenBrightness.instance.application
                    : await VolumeController.instance.getVolume();
              }
            },
            onScaleUpdate: (d) {
              if (d.pointerCount >= 2) {
                _dragMode = _DragMode.pinch;
                if (!_pinchHandled && (d.scale > 1.15 || d.scale < 0.85)) {
                  _pinchHandled = true;
                  final target = d.scale > 1.15 ? VideoAspectMode.cover : VideoAspectMode.fit;
                  if (_aspectMode != target) {
                    setState(() => _aspectMode = target);
                    _showHud(
                      Icons.aspect_ratio_rounded,
                      target == VideoAspectMode.cover ? l10n.fitCover : l10n.fitContain,
                    );
                  }
                }
                return;
              }
              if (d.pointerCount != 1) return;
              if (_dragMode == _DragMode.none && d.focalPointDelta.distance > 2) {
                if (d.focalPointDelta.dx.abs() > d.focalPointDelta.dy.abs()) {
                  _dragMode = widget.media.isLive ? _DragMode.none : _DragMode.seek;
                } else {
                  _dragMode = _isBrightnessDrag ? _DragMode.brightness : _DragMode.volume;
                }
              }
              switch (_dragMode) {
                case _DragMode.seek:
                  if (_duration <= Duration.zero) return;
                  final dx = d.localFocalPoint.dx - _dragStartX;
                  final deltaSec = (dx / size.width) * 120;
                  final targetMs = (_seekDragStart.inMilliseconds + (deltaSec * 1000).round())
                      .clamp(0, _duration.inMilliseconds);
                  _seekDragTarget = Duration(milliseconds: targetMs);
                  _showHud(Icons.fast_forward_rounded, Formatters.duration(_seekDragTarget));
                case _DragMode.brightness:
                  final delta = -d.focalPointDelta.dy / (size.height * 0.6);
                  _dragStartValue = (_dragStartValue + delta).clamp(0.0, 1.0);
                  final pct = '${(_dragStartValue * 100).round()}%';
                  ScreenBrightness.instance.setApplicationScreenBrightness(_dragStartValue);
                  _showHud(Icons.brightness_6_rounded, '${l10n.brightness} $pct');
                case _DragMode.volume:
                  final delta = -d.focalPointDelta.dy / (size.height * 0.6);
                  _dragStartValue = (_dragStartValue + delta).clamp(0.0, 1.0);
                  final pct = '${(_dragStartValue * 100).round()}%';
                  VolumeController.instance.setVolume(_dragStartValue);
                  _showHud(Icons.volume_up_rounded, '${l10n.volume} $pct');
                case _DragMode.none:
                case _DragMode.pinch:
                  break;
              }
            },
            onScaleEnd: (_) {
              if (_dragMode == _DragMode.seek && _seekDragTarget != null) {
                _player.seek(_seekDragTarget!);
                _seekDragTarget = null;
              }
              _dragMode = _DragMode.none;
              _pinchHandled = false;
            },
          ),

          // Controls overlay
          PlayerControlsOverlay(
            visible: _controlsVisible && _errorMessage == null,
            title: widget.media.title,
            isLive: widget.media.isLive,
            isPlaying: _playing,
            isBuffering: _buffering,
            position: _position,
            duration: _duration,
            speed: _speed,
            rotationLocked: _rotationLocked,
            isLandscape: _isLandscape,
            onBack: () => Navigator.of(context).pop(),
            onPlayPause: () {
              _player.playOrPause();
              _scheduleHide();
            },
            onSeek: (pos) {
              _player.seek(pos);
              _scheduleHide();
            },
            onSeekRelative: (d) {
              _seekRelative(d);
              _scheduleHide();
            },
            onPip: _enterPip,
            onAudioTracks: () => showAudioTracksSheet(context, _player),
            onSubtitles: () => showSubtitleTracksSheet(
              context,
              _player,
              onLoadExternal: _loadExternalSubtitle,
            ),
            onSpeed: () => showSpeedSheet(context, _speed, (s) {
              setState(() => _speed = s);
              _player.setRate(s);
            }),
            onAspect: () => showAspectRatioSheet(context, _aspectMode, (m) {
              setState(() => _aspectMode = m);
            }),
            onToggleRotationLock: _toggleRotationLock,
            onToggleFullscreen: _toggleFullscreen,
          ),

          // Error / Reconnecting state
          if (_errorMessage != null)
            Container(
              color: Colors.black87,
              alignment: Alignment.center,
              padding: const EdgeInsets.all(28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.error_outline_rounded, color: Colors.white70, size: 52),
                  const SizedBox(height: 12),
                  Text(
                    widget.media.isLive && _reconnectAttempt > 0 && _reconnectAttempt <= _maxReconnectAttempts
                        ? l10n.reconnecting(_reconnectAttempt, _maxReconnectAttempts)
                        : l10n.streamError,
                    style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _errorMessage!,
                    textAlign: TextAlign.center,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      OutlinedButton(
                        style: OutlinedButton.styleFrom(foregroundColor: Colors.white),
                        onPressed: () => Navigator.of(context).pop(),
                        child: Text(l10n.close),
                      ),
                      const SizedBox(width: 12),
                      FilledButton.icon(
                        onPressed: () {
                          _reconnectAttempt = 0;
                          _openMedia();
                        },
                        icon: const Icon(Icons.refresh_rounded),
                        label: Text(widget.media.isLive ? l10n.reconnect : l10n.retry),
                      ),
                    ],
                  ),
                ],
              ),
            ),

          // Gesture HUD pill
          if (_hudText != null)
            Center(
              child: IgnorePointer(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.72),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (_hudIcon != null) Icon(_hudIcon, color: Colors.white, size: 30),
                      const SizedBox(height: 6),
                      Text(
                        _hudText!,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  void _seekRelative(Duration delta) {
    final targetMs = (_position.inMilliseconds + delta.inMilliseconds)
        .clamp(0, _duration.inMilliseconds > 0 ? _duration.inMilliseconds : 1 << 30);
    _player.seek(Duration(milliseconds: targetMs));
  }
}

enum _DragMode { none, seek, brightness, volume, pinch }
