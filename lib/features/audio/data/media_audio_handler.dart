import 'dart:async';
import 'dart:io';

import 'package:audio_service/audio_service.dart';
import 'package:audio_session/audio_session.dart';
import 'package:just_audio/just_audio.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../../core/services/logger_service.dart';
import '../domain/audio_track.dart';

class MediaAudioHandler extends BaseAudioHandler with QueueHandler, SeekHandler {
  MediaAudioHandler() {
    _init();
  }

  final AudioPlayer _player = AudioPlayer();
  final ConcatenatingAudioSource _playlist =
      ConcatenatingAudioSource(children: []);
  Timer? _sleepTimer;
  DateTime? _sleepEndsAt;

  AudioPlayer get player => _player;
  DateTime? get sleepTimerEndsAt => _sleepEndsAt;

  Future<void> _init() async {
    final session = await AudioSession.instance;
    await session.configure(const AudioSessionConfiguration.music());

    _player.playbackEventStream.map(_transformEvent).pipe(playbackState);

    _player.currentIndexStream.listen((index) {
      final q = queue.value;
      if (index != null && index >= 0 && index < q.length) {
        mediaItem.add(q[index]);
      }
    });

    _player.durationStream.listen((duration) {
      final current = mediaItem.value;
      if (current != null && duration != null && current.duration != duration) {
        mediaItem.add(current.copyWith(duration: duration));
      }
    });
  }

  Future<void> playTracks(List<AudioTrack> tracks, {int initialIndex = 0}) async {
    final playable = tracks.where((t) => t.playableUri != null).toList();
    if (playable.isEmpty) return;

    final clampedIndex = initialIndex.clamp(0, playable.length - 1);
    final items = <MediaItem>[];
    final sources = <AudioSource>[];

    for (final track in playable) {
      Uri? artUri;
      if (track.artworkBytes != null && track.artworkBytes!.isNotEmpty) {
        artUri = await _writeArtworkTempFile(track.id, track.artworkBytes!);
      }
      final item = MediaItem(
        id: track.playableUri!,
        title: track.title,
        artist: track.artist,
        album: track.album,
        duration: track.duration > Duration.zero ? track.duration : null,
        artUri: artUri,
      );
      items.add(item);
      sources.add(AudioSource.uri(Uri.parse(track.playableUri!), tag: item));
    }

    queue.add(items);
    mediaItem.add(items[clampedIndex]);

    try {
      await _playlist.clear();
      await _playlist.addAll(sources);
      await _player.setAudioSource(
        _playlist,
        initialIndex: clampedIndex,
        initialPosition: Duration.zero,
      );
      await _player.play();
    } catch (e, st) {
      AppLogger.error('Audio playback failed', e, st);
      rethrow;
    }
  }

  Future<Uri?> _writeArtworkTempFile(String id, List<int> bytes) async {
    try {
      final tmp = await getTemporaryDirectory();
      final safe = id.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '_');
      final file = File(p.join(tmp.path, 'art_$safe.png'));
      await file.writeAsBytes(bytes, flush: true);
      return file.uri;
    } catch (_) {
      return null;
    }
  }

  void setSleepTimer(Duration? duration) {
    _sleepTimer?.cancel();
    _sleepTimer = null;
    if (duration == null) {
      _sleepEndsAt = null;
      return;
    }
    _sleepEndsAt = DateTime.now().add(duration);
    _sleepTimer = Timer(duration, () async {
      _sleepEndsAt = null;
      await pause();
    });
  }

  @override
  Future<void> play() => _player.play();

  @override
  Future<void> pause() => _player.pause();

  @override
  Future<void> seek(Duration position) => _player.seek(position);

  @override
  Future<void> stop() async {
    _sleepTimer?.cancel();
    _sleepEndsAt = null;
    await _player.stop();
    await super.stop();
  }

  @override
  Future<void> skipToNext() => _player.seekToNext();

  @override
  Future<void> skipToPrevious() => _player.seekToPrevious();

  @override
  Future<void> skipToQueueItem(int index) =>
      _player.seek(Duration.zero, index: index);

  @override
  Future<void> setSpeed(double speed) => _player.setSpeed(speed);

  @override
  Future<void> setRepeatMode(AudioServiceRepeatMode repeatMode) async {
    final loopMode = switch (repeatMode) {
      AudioServiceRepeatMode.none => LoopMode.off,
      AudioServiceRepeatMode.one => LoopMode.one,
      AudioServiceRepeatMode.all || AudioServiceRepeatMode.group => LoopMode.all,
    };
    await _player.setLoopMode(loopMode);
  }

  @override
  Future<void> setShuffleMode(AudioServiceShuffleMode shuffleMode) async {
    final enabled = shuffleMode != AudioServiceShuffleMode.none;
    if (enabled) {
      await _player.shuffle();
    }
    await _player.setShuffleModeEnabled(enabled);
  }

  PlaybackState _transformEvent(PlaybackEvent event) {
    return PlaybackState(
      controls: [
        MediaControl.skipToPrevious,
        if (_player.playing) MediaControl.pause else MediaControl.play,
        MediaControl.skipToNext,
      ],
      systemActions: const {
        MediaAction.seek,
        MediaAction.seekForward,
        MediaAction.seekBackward,
        MediaAction.setSpeed,
      },
      androidCompactActionIndices: const [0, 1, 2],
      processingState: const {
        ProcessingState.idle: AudioProcessingState.idle,
        ProcessingState.loading: AudioProcessingState.loading,
        ProcessingState.buffering: AudioProcessingState.buffering,
        ProcessingState.ready: AudioProcessingState.ready,
        ProcessingState.completed: AudioProcessingState.completed,
      }[_player.processingState]!,
      playing: _player.playing,
      updatePosition: _player.position,
      bufferedPosition: _player.bufferedPosition,
      speed: _player.speed,
      queueIndex: event.currentIndex,
      shuffleMode: _player.shuffleModeEnabled
          ? AudioServiceShuffleMode.all
          : AudioServiceShuffleMode.none,
      repeatMode: switch (_player.loopMode) {
        LoopMode.off => AudioServiceRepeatMode.none,
        LoopMode.one => AudioServiceRepeatMode.one,
        LoopMode.all => AudioServiceRepeatMode.all,
      },
    );
  }
}
