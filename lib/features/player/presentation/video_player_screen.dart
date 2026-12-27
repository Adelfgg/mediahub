import 'dart:async';
import 'dart:io';
import 'dart:ui';

import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';
import 'package:path/path.dart' as p;
import 'package:screen_brightness/screen_brightness.dart';
import 'package:volume_controller/volume_controller.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../../../core/database/app_database.dart';
import '../../../core/services/logger_service.dart';
import '../../../core/utils/formatters.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../settings/presentation/settings_provider.dart';
import '../data/native_pip_controller.dart';
import '../data/subtitle_service.dart';
import '../domain/playback_request.dart';
import 'subtitle_customizer_sheet.dart';

enum _GestureMode { none, seek, brightness, volume, zoom }

class VideoPlayerScreen extends ConsumerStatefulWidget {
  const VideoPlayerScreen({super.key, required this.request});

  final PlaybackRequest request;

  @override
  ConsumerState<VideoPlayerScreen> createState() => _VideoPlayerScreenState();
}

class _VideoPlayerScreenState extends ConsumerState<VideoPlayerScreen>
    with WidgetsBindingObserver {
  late final Player _player;
  late final VideoController _videoController;

  bool _showControls = true;
  bool _isLockedLandscape = false;
  bool _isBuffering = true;
  bool _isReconnecting = false;
  bool _useNativePipMode = false;
  bool _triedFallbackUrl = false;
  String? _errorMessage;
  int _reconnectAttempts = 0;

  // Subtitle auto-detection state
  String? _activeExternalSubtitleName;
  bool _subtitleAutoChecked = false;
  bool _noSubtitleFound = false;

  // Smooth local timeline state (eliminates slider bounce-back & libmpv seek flooding)
  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;
  Duration _buffered = Duration.zero;
  bool _isScrubbing = false;
  double _scrubPositionMs = 0;
  DateTime _lastPreviewSeekAt = DateTime.fromMillisecondsSinceEpoch(0);
  Timer? _scrubSettleTimer;

  // Unified gesture state (safe single GestureDetector: no horizontal/vertical + scale conflict)
  _GestureMode _gestureMode = _GestureMode.none;
  Offset _gestureStartPoint = Offset.zero;
  double _gestureStartZoom = 1.0;
  double _gestureStartBrightness = 0.5;
  double _gestureStartVolume = 0.5;
  double _gestureStartSeekMs = 0;

  double _playbackSpeed = 1.0;
  double _zoomScale = 1.0;
  BoxFit _videoFit = BoxFit.contain;
  String? _gestureHudText;
  Timer? _hudTimer;
  Timer? _hideControlsTimer;

  NativePipController? _nativePipController;
  final List<StreamSubscription<dynamic>> _subs = [];

  String get _activeUri =>
      (_triedFallbackUrl && widget.request.fallbackUrl != null)
          ? widget.request.fallbackUrl!
          : widget.request.uri;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WakelockPlus.enable();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

    final settings = ref.read(settingsControllerProvider);
    _playbackSpeed = settings.defaultPlaybackSpeed;

    _player = Player(
      configuration: const PlayerConfiguration(
        bufferSize: 48 * 1024 * 1024,
      ),
    );
    _videoController = VideoController(
      _player,
      configuration: VideoControllerConfiguration(
        enableHardwareAcceleration: settings.hardwareDecoder,
      ),
    );

    _configureMpvNetworkProperties();
    _bindStreams();
    _openMedia();
  }

  Future<void> _configureMpvNetworkProperties() async {
    final platform = _player.platform;
    final settings = ref.read(settingsControllerProvider);
    if (platform is NativePlayer) {
      try {
        await platform.setProperty('cache', 'yes');
        await platform.setProperty('demuxer-max-bytes', '48MiB');
        await platform.setProperty('demuxer-max-back-bytes', '16MiB');
        await platform.setProperty('hr-seek', 'yes');
        await platform.setProperty('hr-seek-framedrop', 'yes');
        await platform.setProperty(
          'sub-delay',
          settings.subtitleDelaySeconds.toStringAsFixed(2),
        );
        // UTF-8 with Windows-1256 Arabic fallback so legacy Arabic .srt files render cleanly
        await platform.setProperty('sub-codepage', 'utf8:cp1256');
        if (!widget.request.isLocalFile) {
          await platform.setProperty(
            'stream-lavf-o',
            'reconnect=1,reconnect_streamed=1,reconnect_delay_max=5',
          );
        }
      } catch (e) {
        AppLogger.warn('Optional mpv property config skipped: $e');
      }
    }
  }

  Future<void> _applySubtitleDelay(double seconds) async {
    final platform = _player.platform;
    if (platform is NativePlayer) {
      try {
        await platform.setProperty('sub-delay', seconds.toStringAsFixed(2));
      } catch (_) {}
    }
  }

  void _bindStreams() {
    _subs.add(
      _player.stream.tracks.listen((tracks) {
        if (!mounted || _subtitleAutoChecked) return;
        _tryAutoSelectEmbeddedSubtitle(tracks.subtitle);
      }),
    );

    _subs.add(
      _player.stream.position.listen((pos) {
        if (!mounted || _isScrubbing) return;
        setState(() => _position = pos);
      }),
    );

    _subs.add(
      _player.stream.duration.listen((dur) {
        if (!mounted) return;
        setState(() => _duration = dur);
      }),
    );

    _subs.add(
      _player.stream.buffer.listen((buf) {
        if (!mounted) return;
        setState(() => _buffered = buf);
      }),
    );

    _subs.add(
      _player.stream.buffering.listen((buffering) {
        if (mounted) setState(() => _isBuffering = buffering);
      }),
    );

    _subs.add(
      _player.stream.error.listen((err) {
        if (err.isEmpty) return;
        AppLogger.error('media_kit error: $err');
        // If Xtream Live .m3u8 fails, seamlessly try .ts fallback (or vice versa)
        if (!_triedFallbackUrl &&
            widget.request.fallbackUrl != null &&
            widget.request.fallbackUrl!.isNotEmpty) {
          _triedFallbackUrl = true;
          _showHud('Switching stream format...');
          _openMedia();
          return;
        }
        if (widget.request.isLive && _reconnectAttempts < 4) {
          _scheduleLiveReconnect();
        } else if (mounted) {
          setState(() => _errorMessage = err);
        }
      }),
    );
  }

  Future<void> _openMedia({Duration? startAt}) async {
    setState(() {
      _errorMessage = null;
      _isBuffering = true;
    });

    Duration? resumePos = startAt;
    if (resumePos == null && !widget.request.isLive) {
      final saved = await ref
          .read(appDatabaseProvider)
          .getPlaybackPosition(widget.request.mediaKey);
      if (saved != null &&
          saved.durationMs > 0 &&
          saved.positionMs > 3000 &&
          saved.positionMs < saved.durationMs - 5000) {
        resumePos = Duration(milliseconds: saved.positionMs);
      }
    }

    final headers = Map<String, String>.from(widget.request.httpHeaders);
    if (!widget.request.isLocalFile && !headers.containsKey('User-Agent')) {
      headers['User-Agent'] =
          'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148';
    }

    await _player.open(
      Media(
        _activeUri,
        httpHeaders: headers,
        start: resumePos,
      ),
      play: true,
    );
    await _player.setRate(_playbackSpeed);
    _autoDetectSubtitleFile();
    _resetControlsAutoHide();
  }

  Future<void> _autoDetectSubtitleFile() async {
    final settings = ref.read(settingsControllerProvider);
    if (!settings.autoDetectSubtitles) return;

    final prefs = ref.read(sharedPreferencesProvider);
    final detected = await SubtitleService.autoDetectForVideo(
      prefs: prefs,
      mediaKey: widget.request.mediaKey,
      videoPath: _activeUri,
      videoTitle: widget.request.title,
      isLocalFile: widget.request.isLocalFile,
      preferredLanguageCode: settings.locale.languageCode,
    );

    if (!mounted) return;
    if (detected != null) {
      _subtitleAutoChecked = true;
      await _player.setSubtitleTrack(SubtitleTrack.uri(detected.path));
      if (!mounted) return;
      setState(() {
        _activeExternalSubtitleName = detected.displayName;
        _noSubtitleFound = false;
      });
      _showHud('Subtitle: ${detected.displayName}');
      return;
    }

    // No sidecar/saved subtitle file exists; fallback to embedded tracks if present
    final embedded = _realSubtitleTracks(_player.state.tracks.subtitle);
    if (embedded.isNotEmpty) {
      _tryAutoSelectEmbeddedSubtitle(_player.state.tracks.subtitle);
    } else if (mounted) {
      setState(() => _noSubtitleFound = true);
    }
  }

  List<SubtitleTrack> _realSubtitleTracks(List<SubtitleTrack> tracks) {
    return tracks.where((t) => t.id != 'no' && t.id != 'auto').toList();
  }

  void _tryAutoSelectEmbeddedSubtitle(List<SubtitleTrack> allTracks) {
    final settings = ref.read(settingsControllerProvider);
    if (!settings.autoDetectSubtitles || _activeExternalSubtitleName != null) {
      return;
    }
    final real = _realSubtitleTracks(allTracks);
    if (real.isEmpty) {
      if (mounted) setState(() => _noSubtitleFound = true);
      return;
    }
    _subtitleAutoChecked = true;
    final prefLang = settings.locale.languageCode.toLowerCase();
    final preferred = real.firstWhere(
      (t) =>
          (t.language ?? '').toLowerCase().contains(prefLang) ||
          (t.title ?? '').toLowerCase().contains(prefLang),
      orElse: () => real.first,
    );
    _player.setSubtitleTrack(preferred);
    if (mounted) {
      setState(() => _noSubtitleFound = false);
    }
  }

  Future<void> _scheduleLiveReconnect() async {
    _reconnectAttempts++;
    if (mounted) setState(() => _isReconnecting = true);
    await Future<void>.delayed(Duration(seconds: 2 * _reconnectAttempts));
    if (!mounted) return;
    setState(() => _isReconnecting = false);
    await _openMedia();
  }

  Future<void> _persistPosition() async {
    if (widget.request.isLive && _duration.inMilliseconds <= 0) return;
    final pos = _isScrubbing
        ? Duration(milliseconds: _scrubPositionMs.round())
        : _player.state.position;
    final dur = _player.state.duration;
    if (dur.inMilliseconds > 0) {
      await ref.read(appDatabaseProvider).savePlaybackPosition(
            mediaKey: widget.request.mediaKey,
            positionMs: pos.inMilliseconds,
            durationMs: dur.inMilliseconds,
          );
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      _persistPosition();
    }
  }

  @override
  void dispose() {
    _persistPosition();
    WidgetsBinding.instance.removeObserver(this);
    _hudTimer?.cancel();
    _hideControlsTimer?.cancel();
    _scrubSettleTimer?.cancel();
    for (final s in _subs) {
      s.cancel();
    }
    _player.dispose();
    WakelockPlus.disable();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    SystemChrome.setPreferredOrientations(DeviceOrientation.values);
    super.dispose();
  }

  void _resetControlsAutoHide() {
    _hideControlsTimer?.cancel();
    if (_isScrubbing) return;
    _hideControlsTimer = Timer(const Duration(seconds: 4), () {
      if (mounted && _player.state.playing && !_isScrubbing) {
        setState(() => _showControls = false);
      }
    });
  }

  void _showHud(String text) {
    _hudTimer?.cancel();
    setState(() => _gestureHudText = text);
    _hudTimer = Timer(const Duration(milliseconds: 1100), () {
      if (mounted) setState(() => _gestureHudText = null);
    });
  }

  Future<void> _seekToSmooth(Duration target, {bool commit = true}) async {
    final maxMs = _duration.inMilliseconds;
    final clampedMs = maxMs > 0
        ? target.inMilliseconds.clamp(0, maxMs)
        : (target.inMilliseconds < 0 ? 0 : target.inMilliseconds);
    final clamped = Duration(milliseconds: clampedMs);

    _scrubSettleTimer?.cancel();
    if (commit) {
      setState(() {
        _position = clamped;
        _scrubPositionMs = clampedMs.toDouble();
        _isScrubbing = true;
      });
      await _player.seek(clamped);
      // Hold local position briefly so stale pre-seek ticks never cause snap-back
      _scrubSettleTimer = Timer(const Duration(milliseconds: 240), () {
        if (mounted) {
          setState(() => _isScrubbing = false);
          _resetControlsAutoHide();
        }
      });
    } else {
      await _player.seek(clamped);
    }
  }

  Future<void> _seekBy(Duration delta) async {
    final base = _isScrubbing
        ? Duration(milliseconds: _scrubPositionMs.round())
        : _position;
    await _seekToSmooth(base + delta, commit: true);
    _showHud('${delta.isNegative ? "" : "+"}${delta.inSeconds}s');
  }

  void _onScrubStart(double ms) {
    _hideControlsTimer?.cancel();
    _scrubSettleTimer?.cancel();
    HapticFeedback.selectionClick();
    setState(() {
      _isScrubbing = true;
      _scrubPositionMs = ms;
    });
  }

  void _onScrubUpdate(double ms) {
    setState(() {
      _isScrubbing = true;
      _scrubPositionMs = ms;
    });
    // Throttled live keyframe preview (max ~5 seeks/sec) so libmpv never chokes
    final now = DateTime.now();
    if (now.difference(_lastPreviewSeekAt).inMilliseconds >= 180) {
      _lastPreviewSeekAt = now;
      _player.seek(Duration(milliseconds: ms.round()));
    }
  }

  Future<void> _onScrubEnd(double ms) async {
    HapticFeedback.lightImpact();
    await _seekToSmooth(Duration(milliseconds: ms.round()), commit: true);
  }

  Future<void> _handleScaleStart(ScaleStartDetails details) async {
    _gestureMode = _GestureMode.none;
    _gestureStartPoint = details.focalPoint;
    _gestureStartZoom = _zoomScale;
    _gestureStartSeekMs = _isScrubbing
        ? _scrubPositionMs
        : _position.inMilliseconds.toDouble();

    if (details.pointerCount >= 2) {
      _gestureMode = _GestureMode.zoom;
      return;
    }

    try {
      _gestureStartBrightness = await ScreenBrightness().application;
    } catch (_) {
      _gestureStartBrightness = 0.5;
    }
    try {
      _gestureStartVolume = await VolumeController.instance.getVolume();
    } catch (_) {
      _gestureStartVolume = 0.5;
    }
  }

  void _handleScaleUpdate(ScaleUpdateDetails details) {
    if (details.pointerCount >= 2 || _gestureMode == _GestureMode.zoom) {
      _gestureMode = _GestureMode.zoom;
      setState(() {
        _zoomScale = (_gestureStartZoom * details.scale).clamp(1.0, 2.5);
      });
      return;
    }

    final dx = details.focalPoint.dx - _gestureStartPoint.dx;
    final dy = details.focalPoint.dy - _gestureStartPoint.dy;

    if (_gestureMode == _GestureMode.none) {
      if (dx.abs() < 10 && dy.abs() < 10) return;
      if (dx.abs() > dy.abs()) {
        if (_duration.inMilliseconds <= 0) return;
        _gestureMode = _GestureMode.seek;
        _onScrubStart(_gestureStartSeekMs);
      } else {
        final width = MediaQuery.of(context).size.width;
        _gestureMode = _gestureStartPoint.dx < width / 2
            ? _GestureMode.brightness
            : _GestureMode.volume;
      }
    }

    if (_gestureMode == _GestureMode.seek) {
      final width = MediaQuery.of(context).size.width;
      final totalMs = _duration.inMilliseconds.toDouble();
      // Full-screen swipe scrubs up to 120 seconds (or full duration if shorter)
      final spanMs = totalMs < 120000 ? totalMs : 120000.0;
      final deltaMs = (dx / width) * spanMs;
      final targetMs = (_gestureStartSeekMs + deltaMs).clamp(0.0, totalMs);
      _onScrubUpdate(targetMs);
      final diffSec = ((targetMs - _gestureStartSeekMs) / 1000).round();
      final sign = diffSec >= 0 ? '+' : '';
      _showHud(
        '${Formatters.duration(Duration(milliseconds: targetMs.round()))}  ($sign${diffSec}s)',
      );
    } else if (_gestureMode == _GestureMode.brightness) {
      final next = (_gestureStartBrightness - (dy / 260)).clamp(0.0, 1.0);
      ScreenBrightness().setApplicationScreenBrightness(next);
      _showHud('Brightness ${(next * 100).round()}%');
    } else if (_gestureMode == _GestureMode.volume) {
      final next = (_gestureStartVolume - (dy / 260)).clamp(0.0, 1.0);
      VolumeController.instance.setVolume(next);
      _showHud('Volume ${(next * 100).round()}%');
    }
  }

  void _handleScaleEnd(ScaleEndDetails details) {
    if (_gestureMode == _GestureMode.seek) {
      _onScrubEnd(_scrubPositionMs);
    }
    _gestureMode = _GestureMode.none;
  }

  Future<void> _toggleNativePip() async {
    final l10n = AppLocalizations.of(context);
    if (!Platform.isIOS || !widget.request.supportsNativeIosPip) {
      _showHud(l10n.pipUnsupportedMsg);
      return;
    }

    if (_useNativePipMode) {
      final resumeMs =
          await _nativePipController?.getCurrentPositionMs() ?? 0;
      setState(() => _useNativePipMode = false);
      await _openMedia(startAt: Duration(milliseconds: resumeMs));
      return;
    }

    await _persistPosition();
    await _player.pause();
    setState(() => _useNativePipMode = true);
  }

  Future<void> _loadExternalSubtitle() async {
    try {
      final path = await SubtitleService.pickAndCopySubtitleFile();
      if (path == null) return;
      await _player.setSubtitleTrack(SubtitleTrack.uri(path));
      await SubtitleService.saveLinkedSubtitle(
        ref.read(sharedPreferencesProvider),
        widget.request.mediaKey,
        path,
      );
      if (!mounted) return;
      final name = p.basename(path);
      setState(() {
        _activeExternalSubtitleName = name;
        _subtitleAutoChecked = true;
        _noSubtitleFound = false;
      });
      _showHud('Loaded: $name');
    } catch (e) {
      if (mounted) {
        _showHud(
          e.toString().replaceFirst(RegExp(r'^(Exception|FormatException):\s*'), ''),
        );
      }
    }
  }

  Future<void> _loadSubtitleFromUrl() async {
    final l10n = AppLocalizations.of(context);
    final urlCtrl = TextEditingController();
    final url = await showCupertinoDialog<String>(
      context: context,
      builder: (ctx) => CupertinoAlertDialog(
        title: const Text('Load Subtitle URL'),
        content: Padding(
          padding: const EdgeInsets.only(top: 12),
          child: CupertinoTextField(
            controller: urlCtrl,
            keyboardType: TextInputType.url,
            autocorrect: false,
            placeholder: 'https://example.com/subtitles.srt',
          ),
        ),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.cancel),
          ),
          CupertinoDialogAction(
            isDefaultAction: true,
            onPressed: () => Navigator.pop(ctx, urlCtrl.text.trim()),
            child: Text(l10n.save),
          ),
        ],
      ),
    );
    urlCtrl.dispose();
    if (url == null || url.isEmpty) return;

    await _player.setSubtitleTrack(SubtitleTrack.uri(url));
    await SubtitleService.saveLinkedSubtitle(
      ref.read(sharedPreferencesProvider),
      widget.request.mediaKey,
      url,
    );
    if (!mounted) return;
    setState(() {
      _activeExternalSubtitleName = p.basename(url);
      _subtitleAutoChecked = true;
      _noSubtitleFound = false;
    });
    _showHud('Loaded remote subtitle');
  }

  void _showTrackSelector() {
    final l10n = AppLocalizations.of(context);
    final tracks = _player.state.tracks;
    final realSubs = _realSubtitleTracks(tracks.subtitle);
    final realAudio = tracks.audio
        .where((t) => t.id != 'no' && t.id != 'auto')
        .toList();

    final statusMsg = _activeExternalSubtitleName != null
        ? 'Active: $_activeExternalSubtitleName'
        : (_noSubtitleFound && realSubs.isEmpty
            ? 'No subtitle file auto-detected — add a custom .srt / .vtt / .ass file below.'
            : 'Choose a subtitle track, add a file, or customize appearance.');

    showCupertinoModalPopup<void>(
      context: context,
      builder: (ctx) => CupertinoActionSheet(
        title: Text('${l10n.subtitles} & ${l10n.audioTracks}'),
        message: Text(statusMsg),
        actions: [
          CupertinoActionSheetAction(
            onPressed: () {
              Navigator.pop(ctx);
              SubtitleCustomizerSheet.show(
                context,
                onDelayChanged: _applySubtitleDelay,
              );
            },
            child: const Text('Customize Subtitle Style & Sync'),
          ),
          CupertinoActionSheetAction(
            onPressed: () {
              Navigator.pop(ctx);
              _loadExternalSubtitle();
            },
            child: Text(l10n.loadExternalSub),
          ),
          CupertinoActionSheetAction(
            onPressed: () {
              Navigator.pop(ctx);
              _loadSubtitleFromUrl();
            },
            child: const Text('Load Subtitle from URL'),
          ),
          CupertinoActionSheetAction(
            isDestructiveAction: true,
            onPressed: () async {
              Navigator.pop(ctx);
              await _player.setSubtitleTrack(SubtitleTrack.no());
              await SubtitleService.clearLinkedSubtitle(
                ref.read(sharedPreferencesProvider),
                widget.request.mediaKey,
              );
              if (mounted) {
                setState(() => _activeExternalSubtitleName = null);
              }
            },
            child: const Text('Disable Subtitles'),
          ),
          ...realSubs.map(
            (sub) {
              final active = _player.state.track.subtitle == sub;
              final label = sub.title ?? sub.language ?? sub.id;
              return CupertinoActionSheetAction(
                onPressed: () {
                  _player.setSubtitleTrack(sub);
                  setState(() => _activeExternalSubtitleName = null);
                  Navigator.pop(ctx);
                },
                child: Text(active ? '✓ Sub: $label' : 'Sub: $label'),
              );
            },
          ),
          ...realAudio.map(
            (aud) {
              final active = _player.state.track.audio == aud;
              final label = aud.title ?? aud.language ?? aud.id;
              return CupertinoActionSheetAction(
                onPressed: () {
                  _player.setAudioTrack(aud);
                  Navigator.pop(ctx);
                },
                child: Text(active ? '✓ Audio: $label' : 'Audio: $label'),
              );
            },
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

  void _showSpeedSelector() {
    final l10n = AppLocalizations.of(context);
    final speeds = [0.25, 0.5, 0.75, 1.0, 1.25, 1.5, 2.0, 2.5, 3.0];
    showCupertinoModalPopup<void>(
      context: context,
      builder: (ctx) => CupertinoActionSheet(
        title: Text(l10n.playbackSpeed),
        actions: speeds.map((s) {
          final active = (_playbackSpeed - s).abs() < 0.01;
          return CupertinoActionSheetAction(
            onPressed: () {
              setState(() => _playbackSpeed = s);
              _player.setRate(s);
              Navigator.pop(ctx);
            },
            child: Text(active ? '✓ ${s}x' : '${s}x'),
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

  void _cycleAspectRatio() {
    setState(() {
      _videoFit = switch (_videoFit) {
        BoxFit.contain => BoxFit.cover,
        BoxFit.cover => BoxFit.fill,
        _ => BoxFit.contain,
      };
    });
    _showHud('Aspect: ${_videoFit.name}');
  }

  Future<void> _toggleRotationLock() async {
    setState(() => _isLockedLandscape = !_isLockedLandscape);
    if (_isLockedLandscape) {
      await SystemChrome.setPreferredOrientations([
        DeviceOrientation.landscapeLeft,
        DeviceOrientation.landscapeRight,
      ]);
    } else {
      await SystemChrome.setPreferredOrientations(DeviceOrientation.values);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final settings = ref.watch(settingsControllerProvider);
    final hasSeekableDuration = _duration.inMilliseconds > 0;
    final displayPos = _isScrubbing
        ? Duration(milliseconds: _scrubPositionMs.round())
        : _position;

    final subtitleViewConfig = SubtitleViewConfiguration(
      style: TextStyle(
        fontSize: settings.subtitleFontSize,
        color: Color(settings.subtitleTextColorValue),
        fontWeight: settings.subtitleBold ? FontWeight.w700 : FontWeight.w500,
        backgroundColor: Color.fromRGBO(0, 0, 0, settings.subtitleBgOpacity),
        height: 1.35,
        shadows: const [
          Shadow(
            blurRadius: 4,
            color: CupertinoColors.black,
            offset: Offset(0, 1),
          ),
        ],
      ),
      textAlign: TextAlign.center,
      padding: EdgeInsets.fromLTRB(
        20,
        0,
        20,
        settings.subtitleBottomPadding,
      ),
    );

    return CupertinoPageScaffold(
      backgroundColor: CupertinoColors.black,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (_useNativePipMode && Platform.isIOS)
            UiKitView(
              viewType: 'com.mediahub/native_pip_player',
              creationParams: {
                'uri': _activeUri,
                'isLocalFile': widget.request.isLocalFile,
                'headers': widget.request.httpHeaders,
                'startMs': _position.inMilliseconds,
              },
              creationParamsCodec: const StandardMessageCodec(),
              onPlatformViewCreated: (viewId) {
                _nativePipController = NativePipController(viewId);
                _nativePipController!.startPip();
              },
            )
          else
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                setState(() => _showControls = !_showControls);
                if (_showControls) _resetControlsAutoHide();
              },
              onDoubleTapDown: (details) {
                if (!hasSeekableDuration) return;
                final width = MediaQuery.of(context).size.width;
                if (details.globalPosition.dx < width / 2) {
                  _seekBy(const Duration(seconds: -10));
                } else {
                  _seekBy(const Duration(seconds: 10));
                }
              },
              onScaleStart: _handleScaleStart,
              onScaleUpdate: _handleScaleUpdate,
              onScaleEnd: _handleScaleEnd,
              child: Transform.scale(
                scale: _zoomScale,
                child: Video(
                  controller: _videoController,
                  fit: _videoFit,
                  controls: NoVideoControls,
                  subtitleViewConfiguration: subtitleViewConfig,
                ),
              ),
            ),
          if (_isBuffering || _isReconnecting)
            Center(
              child: _FrostedPill(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const CupertinoActivityIndicator(
                      radius: 14,
                      color: CupertinoColors.white,
                    ),
                    if (_isReconnecting) ...[
                      const SizedBox(height: 10),
                      Text(
                        l10n.reconnecting,
                        style: const TextStyle(
                          color: CupertinoColors.white,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          if (_errorMessage != null)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: _FrostedPill(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        CupertinoIcons.exclamationmark_triangle_fill,
                        color: CupertinoColors.systemRed,
                        size: 36,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        _errorMessage!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: CupertinoColors.white,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 14),
                      CupertinoButton.filled(
                        borderRadius: BorderRadius.circular(12),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 10,
                        ),
                        onPressed: () {
                          _reconnectAttempts = 0;
                          _triedFallbackUrl = false;
                          _openMedia();
                        },
                        child: Text(l10n.retry),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          if (_gestureHudText != null)
            Center(
              child: _FrostedPill(
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                child: Text(
                  _gestureHudText!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: CupertinoColors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ),
          if (_showControls)
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Apple AVKit frosted top control bar
                    Row(
                      children: [
                        _FrostedPill(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 2,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              CupertinoButton(
                                padding: const EdgeInsets.all(8),
                                minimumSize: Size.zero,
                                onPressed: () => Navigator.of(context).pop(),
                                child: const Icon(
                                  CupertinoIcons.xmark,
                                  color: CupertinoColors.white,
                                  size: 19,
                                ),
                              ),
                              CupertinoButton(
                                padding: const EdgeInsets.all(8),
                                minimumSize: Size.zero,
                                onPressed: _toggleNativePip,
                                child: Icon(
                                  _useNativePipMode
                                      ? CupertinoIcons.pip_fill
                                      : CupertinoIcons.pip,
                                  color: CupertinoColors.white,
                                  size: 19,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            widget.request.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: CupertinoColors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              shadows: [
                                Shadow(blurRadius: 8, color: CupertinoColors.black),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        _FrostedPill(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 2,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              CupertinoButton(
                                padding: const EdgeInsets.all(8),
                                minimumSize: Size.zero,
                                onPressed: _showTrackSelector,
                                child: const Icon(
                                  CupertinoIcons.captions_bubble,
                                  color: CupertinoColors.white,
                                  size: 19,
                                ),
                              ),
                              CupertinoButton(
                                padding: const EdgeInsets.all(8),
                                minimumSize: Size.zero,
                                onPressed: _toggleRotationLock,
                                child: Icon(
                                  _isLockedLandscape
                                      ? CupertinoIcons.lock_rotation
                                      : CupertinoIcons.rotate_right,
                                  color: CupertinoColors.white,
                                  size: 19,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    if (!_useNativePipMode)
                      _FrostedPill(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (hasSeekableDuration)
                              _IosVideoScrubber(
                                position: displayPos,
                                duration: _duration,
                                buffered: _buffered,
                                isScrubbing: _isScrubbing,
                                onScrubStart: _onScrubStart,
                                onScrubUpdate: _onScrubUpdate,
                                onScrubEnd: _onScrubEnd,
                              )
                            else if (widget.request.isLive)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 8,
                                      height: 8,
                                      decoration: const BoxDecoration(
                                        color: CupertinoColors.systemRed,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    const Text(
                                      'LIVE',
                                      style: TextStyle(
                                        color: CupertinoColors.white,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: 0.6,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                CupertinoButton(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  minimumSize: Size.zero,
                                  onPressed: _showSpeedSelector,
                                  child: Text(
                                    '${_playbackSpeed}x',
                                    style: const TextStyle(
                                      color: CupertinoColors.white,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                Row(
                                  children: [
                                    if (hasSeekableDuration)
                                      CupertinoButton(
                                        padding: const EdgeInsets.all(8),
                                        minimumSize: Size.zero,
                                        onPressed: () => _seekBy(
                                          const Duration(seconds: -10),
                                        ),
                                        child: const Icon(
                                          CupertinoIcons.gobackward_10,
                                          color: CupertinoColors.white,
                                          size: 24,
                                        ),
                                      ),
                                    const SizedBox(width: 10),
                                    StreamBuilder<bool>(
                                      stream: _player.stream.playing,
                                      builder: (ctx, snap) {
                                        final playing = snap.data ??
                                            _player.state.playing;
                                        return CupertinoButton(
                                          padding: EdgeInsets.zero,
                                          minimumSize: Size.zero,
                                          onPressed: () {
                                            HapticFeedback.lightImpact();
                                            _player.playOrPause();
                                            _resetControlsAutoHide();
                                          },
                                          child: Icon(
                                            playing
                                                ? CupertinoIcons.pause_fill
                                                : CupertinoIcons.play_fill,
                                            color: CupertinoColors.white,
                                            size: 32,
                                          ),
                                        );
                                      },
                                    ),
                                    const SizedBox(width: 10),
                                    if (hasSeekableDuration)
                                      CupertinoButton(
                                        padding: const EdgeInsets.all(8),
                                        minimumSize: Size.zero,
                                        onPressed: () => _seekBy(
                                          const Duration(seconds: 10),
                                        ),
                                        child: const Icon(
                                          CupertinoIcons.goforward_10,
                                          color: CupertinoColors.white,
                                          size: 24,
                                        ),
                                      ),
                                  ],
                                ),
                                CupertinoButton(
                                  padding: const EdgeInsets.all(8),
                                  minimumSize: Size.zero,
                                  onPressed: _cycleAspectRatio,
                                  child: const Icon(
                                    CupertinoIcons
                                        .arrow_up_left_arrow_down_right,
                                    color: CupertinoColors.white,
                                    size: 19,
                                  ),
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
        ],
      ),
    );
  }
}

/// Native Apple AVKit-style precision video scrubber with 120fps local drag tracking,
/// smooth animated track expansion, buffered progress layer, and tabular elapsed/remaining timestamps.
class _IosVideoScrubber extends StatelessWidget {
  const _IosVideoScrubber({
    required this.position,
    required this.duration,
    required this.buffered,
    required this.isScrubbing,
    required this.onScrubStart,
    required this.onScrubUpdate,
    required this.onScrubEnd,
  });

  final Duration position;
  final Duration duration;
  final Duration buffered;
  final bool isScrubbing;
  final ValueChanged<double> onScrubStart;
  final ValueChanged<double> onScrubUpdate;
  final ValueChanged<double> onScrubEnd;

  double _dxToMs(double dx, double width) {
    final maxMs = duration.inMilliseconds.toDouble();
    if (width <= 0 || maxMs <= 0) return 0;
    final ratio = (dx / width).clamp(0.0, 1.0);
    return ratio * maxMs;
  }

  @override
  Widget build(BuildContext context) {
    final maxMs = duration.inMilliseconds > 0 ? duration.inMilliseconds : 1;
    final posRatio = (position.inMilliseconds / maxMs).clamp(0.0, 1.0);
    final bufRatio = (buffered.inMilliseconds / maxMs).clamp(0.0, 1.0);
    final remaining = duration - position;
    final safeRemaining = remaining.isNegative ? Duration.zero : remaining;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        LayoutBuilder(
          builder: (ctx, constraints) {
            final trackWidth = constraints.maxWidth;
            final thumbX = posRatio * trackWidth;
            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              onHorizontalDragStart: (d) =>
                  onScrubStart(_dxToMs(d.localPosition.dx, trackWidth)),
              onHorizontalDragUpdate: (d) =>
                  onScrubUpdate(_dxToMs(d.localPosition.dx, trackWidth)),
              onHorizontalDragEnd: (_) =>
                  onScrubEnd(position.inMilliseconds.toDouble()),
              onTapDown: (d) =>
                  onScrubEnd(_dxToMs(d.localPosition.dx, trackWidth)),
              child: SizedBox(
                height: 30,
                width: double.infinity,
                child: Stack(
                  alignment: Alignment.centerLeft,
                  clipBehavior: Clip.none,
                  children: [
                    // Base rail
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 140),
                      curve: Curves.easeOut,
                      height: isScrubbing ? 7 : 4.5,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: CupertinoColors.white.withValues(alpha: 0.22),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    // Buffered layer (instant width, no lag)
                    Container(
                      height: isScrubbing ? 7 : 4.5,
                      width: trackWidth * bufRatio,
                      decoration: BoxDecoration(
                        color: CupertinoColors.white.withValues(alpha: 0.36),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    // Active played progress (locked to finger at 120fps with zero lag)
                    Container(
                      height: isScrubbing ? 7 : 4.5,
                      width: thumbX,
                      decoration: BoxDecoration(
                        color: CupertinoColors.white,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    // Tactile Apple AVKit thumb
                    Positioned(
                      left: (thumbX - (isScrubbing ? 8 : 5.5))
                          .clamp(0.0, (trackWidth - 16).clamp(0.0, trackWidth)),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 120),
                        curve: Curves.easeOut,
                        width: isScrubbing ? 16 : 11,
                        height: isScrubbing ? 16 : 11,
                        decoration: BoxDecoration(
                          color: CupertinoColors.white,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: CupertinoColors.black.withValues(alpha: 0.45),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              Formatters.duration(position),
              style: const TextStyle(
                color: CupertinoColors.white,
                fontSize: 11.5,
                fontWeight: FontWeight.w500,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
            Text(
              '-${Formatters.duration(safeRemaining)}',
              style: TextStyle(
                color: CupertinoColors.white.withValues(alpha: 0.72),
                fontSize: 11.5,
                fontWeight: FontWeight.w500,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
      ],
    );
  }
}

class _FrostedPill extends StatelessWidget {
  const _FrostedPill({
    required this.child,
    this.padding = const EdgeInsets.all(14),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: const Color(0xAA1C1C1E),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: CupertinoColors.white.withValues(alpha: 0.14),
              width: 0.5,
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}
