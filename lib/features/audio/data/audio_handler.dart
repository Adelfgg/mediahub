import 'dart:async';

import 'package:audio_service/audio_service.dart';
import 'package:just_audio/just_audio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/logging/app_logger.dart';
import '../domain/audio_track.dart';
import 'music_library_service.dart';

part 'audio_handler.g.dart';

/// Overridden in `main()` with the initialized [MediaHubAudioHandler].
@Riverpod(keepAlive: true)
MediaHubAudioHandler audioHandler(Ref ref) =>
    throw UnimplementedError('audioHandlerProvider must be overridden in main()');

Future<MediaHubAudioHandler> initAudioHandler() async {
  return AudioService.init(
    builder: MediaHubAudioHandler.new,
    config: const AudioServiceConfig(
      androidNotificationChannelId: 'com.myname.mediahub.audio',
      androidNotificationChannelName: 'MediaHub Playback',
      androidNotificationOngoing: true,
    ),
  );
}

/// Background audio handler wired to `just_audio` + iOS Lock Screen / Control Center.
class MediaHubAudioHandler extends BaseAudioHandler with QueueHandler, SeekHandler {
  MediaHubAudioHandler() {
    _bindPlayerStreams();
  }

  final AudioPlayer _player = AudioPlayer();
  final MusicLibraryService _musicService = MusicLibraryService();

  List<AudioTrack> _tracks = [];
  Timer? _sleepTimer;
  DateTime? _sleepDeadline;
  bool _sleepEndOfTrack = false;
  Timer? _sleepTick;

  final _sleepRemainingController = StreamController<Duration?>.broadcast();
  final _sleepEndOfTrackController = StreamController<bool>.broadcast();
  final _tracksController = StreamController<List<AudioTrack>>.broadcast();

  AudioPlayer get player => _player;
  List<AudioTrack> get currentTracks => List.unmodifiable(_tracks);
  Stream<List<AudioTrack>> get tracksStream => _tracksController.stream;
  Stream<Duration?> get sleepRemainingStream => _sleepRemainingController.stream;
  Stream<bool> get sleepEndOfTrackStream => _sleepEndOfTrackController.stream;
  bool get isSleepEndOfTrack => _sleepEndOfTrack;

  Duration? get sleepRemaining {
    final d = _sleepDeadline;
    if (d == null) return null;
    final rem = d.difference(DateTime.now());
    return rem.isNegative ? Duration.zero : rem;
  }

  void _bindPlayerStreams() {
    _player.playbackEventStream.listen(_broadcastState, onError: (Object e, StackTrace st) {
      AppLogger.w('just_audio playback event error', e, st);
    });

    _player.currentIndexStream.listen((index) {
      if (index == null || index < 0 || index >= _tracks.length) return;
      final track = _tracks[index];
      mediaItem.add(_toMediaItem(track));
      // Fetch Music library artwork asynchronously for Lock Screen.
      if (track.musicPersistentId != null && track.artworkPath == null) {
        _loadArtworkForCurrent(index, track);
      }
    });

    _player.durationStream.listen((dur) {
      final current = mediaItem.value;
      if (current != null && dur != null && dur > Duration.zero && current.duration != dur) {
        mediaItem.add(current.copyWith(duration: dur));
      }
    });

    _player.processingStateStream.listen((state) {
      if (_sleepEndOfTrack && state == ProcessingState.completed) {
        cancelSleepTimer();
        pause();
      }
    });
  }

  Future<void> _loadArtworkForCurrent(int index, AudioTrack track) async {
    final artPath = await _musicService.getArtworkFile(track.musicPersistentId!);
    if (artPath == null || index >= _tracks.length || _tracks[index].id != track.id) return;
    final updated = track.copyWith(artworkPath: artPath);
    _tracks[index] = updated;
    _tracksController.add(currentTracks);
    queue.add(_tracks.map(_toMediaItem).toList());
    if (_player.currentIndex == index) {
      mediaItem.add(_toMediaItem(updated));
    }
  }

  void _broadcastState(PlaybackEvent event) {
    final playing = _player.playing;
    final processing = switch (_player.processingState) {
      ProcessingState.idle => AudioProcessingState.idle,
      ProcessingState.loading => AudioProcessingState.loading,
      ProcessingState.buffering => AudioProcessingState.buffering,
      ProcessingState.ready => AudioProcessingState.ready,
      ProcessingState.completed => AudioProcessingState.completed,
    };

    playbackState.add(
      playbackState.value.copyWith(
        controls: [
          MediaControl.skipToPrevious,
          if (playing) MediaControl.pause else MediaControl.play,
          MediaControl.skipToNext,
          MediaControl.stop,
        ],
        systemActions: const {
          MediaAction.seek,
          MediaAction.seekForward,
          MediaAction.seekBackward,
        },
        androidCompactActionIndices: const [0, 1, 2],
        processingState: processing,
        playing: playing,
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
      ),
    );
  }

  MediaItem _toMediaItem(AudioTrack track) {
    return MediaItem(
      id: track.id,
      title: track.title,
      artist: track.artist,
      album: track.album,
      duration: track.duration > Duration.zero ? track.duration : null,
      artUri: track.artworkPath != null ? Uri.file(track.artworkPath!) : null,
      extras: {
        'uri': track.uri,
        'localPath': track.localPath,
        'source': track.source.name,
      },
    );
  }

  AudioSource _toAudioSource(AudioTrack track) {
    final uri = track.localPath != null ? Uri.file(track.localPath!) : Uri.parse(track.uri);
    return AudioSource.uri(uri, tag: _toMediaItem(track));
  }

  /// Replaces the queue with playable tracks and starts playback at [initialIndex].
  Future<void> playQueue(List<AudioTrack> tracks, {int initialIndex = 0, bool shuffle = false}) async {
    final playable = tracks.where((t) => t.isAvailable && t.uri.isNotEmpty).toList();
    if (playable.isEmpty) return;

    var startIdx = 0;
    if (initialIndex >= 0 && initialIndex < tracks.length) {
      final targetId = tracks[initialIndex].id;
      final found = playable.indexWhere((t) => t.id == targetId);
      if (found >= 0) startIdx = found;
    }

    _tracks = playable;
    _tracksController.add(currentTracks);
    queue.add(_tracks.map(_toMediaItem).toList());
    mediaItem.add(_toMediaItem(_tracks[startIdx]));

    try {
      await _player.setAudioSources(
        _tracks.map(_toAudioSource).toList(),
        initialIndex: startIdx,
      );
      await _player.setShuffleModeEnabled(shuffle);
      if (shuffle) await _player.shuffle();
      await _player.play();
    } catch (e, st) {
      AppLogger.e('Failed to start audio queue', e, st);
    }
  }

  Future<void> enqueueNext(AudioTrack track) async {
    if (!track.isAvailable || track.uri.isEmpty) return;
    if (_tracks.isEmpty) {
      await playQueue([track]);
      return;
    }
    _tracks = [..._tracks, track];
    _tracksController.add(currentTracks);
    queue.add(_tracks.map(_toMediaItem).toList());
    await _player.addAudioSource(_toAudioSource(track));
  }

  Future<void> removeQueueItemAtIndex(int index) async {
    if (index < 0 || index >= _tracks.length) return;
    final next = List<AudioTrack>.from(_tracks)..removeAt(index);
    _tracks = next;
    _tracksController.add(currentTracks);
    queue.add(_tracks.map(_toMediaItem).toList());
    await _player.removeAudioSourceAt(index);
    if (_tracks.isEmpty) {
      await stop();
    }
  }

  Future<void> reorderQueue(int oldIndex, int newIndex) async {
    if (oldIndex < 0 || oldIndex >= _tracks.length) return;
    if (newIndex > oldIndex) newIndex--;
    if (newIndex < 0 || newIndex >= _tracks.length || oldIndex == newIndex) return;
    final next = List<AudioTrack>.from(_tracks);
    final moved = next.removeAt(oldIndex);
    next.insert(newIndex, moved);
    _tracks = next;
    _tracksController.add(currentTracks);
    queue.add(_tracks.map(_toMediaItem).toList());
    await _player.moveAudioSource(oldIndex, newIndex);
  }

  // ----- Sleep Timer ---------------------------------------------------------

  void setSleepTimer(Duration duration) {
    cancelSleepTimer();
    _sleepDeadline = DateTime.now().add(duration);
    _sleepRemainingController.add(duration);
    _sleepTimer = Timer(duration, () {
      cancelSleepTimer();
      pause();
    });
    _sleepTick = Timer.periodic(const Duration(seconds: 1), (_) {
      final rem = sleepRemaining;
      _sleepRemainingController.add(rem);
    });
  }

  void setSleepEndOfTrack() {
    cancelSleepTimer();
    _sleepEndOfTrack = true;
    _sleepEndOfTrackController.add(true);
  }

  void cancelSleepTimer() {
    _sleepTimer?.cancel();
    _sleepTick?.cancel();
    _sleepTimer = null;
    _sleepTick = null;
    _sleepDeadline = null;
    _sleepEndOfTrack = false;
    _sleepRemainingController.add(null);
    _sleepEndOfTrackController.add(false);
  }

  // ----- BaseAudioHandler overrides ------------------------------------------

  @override
  Future<void> play() => _player.play();

  @override
  Future<void> pause() => _player.pause();

  @override
  Future<void> seek(Duration position) => _player.seek(position);

  @override
  Future<void> skipToNext() => _player.seekToNext();

  @override
  Future<void> skipToPrevious() async {
    if (_player.position > const Duration(seconds: 3)) {
      await _player.seek(Duration.zero);
    } else {
      await _player.seekToPrevious();
    }
  }

  @override
  Future<void> skipToQueueItem(int index) async {
    if (index < 0 || index >= _tracks.length) return;
    await _player.seek(Duration.zero, index: index);
    await _player.play();
  }

  @override
  Future<void> setSpeed(double speed) => _player.setSpeed(speed.clamp(0.5, 2.5));

  @override
  Future<void> setShuffleMode(AudioServiceShuffleMode shuffleMode) async {
    final enabled = shuffleMode != AudioServiceShuffleMode.none;
    await _player.setShuffleModeEnabled(enabled);
    if (enabled) await _player.shuffle();
  }

  @override
  Future<void> setRepeatMode(AudioServiceRepeatMode repeatMode) {
    final mode = switch (repeatMode) {
      AudioServiceRepeatMode.none => LoopMode.off,
      AudioServiceRepeatMode.one => LoopMode.one,
      AudioServiceRepeatMode.all || AudioServiceRepeatMode.group => LoopMode.all,
    };
    return _player.setLoopMode(mode);
  }

  @override
  Future<void> stop() async {
    cancelSleepTimer();
    await _player.stop();
    _tracks = [];
    _tracksController.add(const []);
    mediaItem.add(null);
    queue.add(const []);
    return super.stop();
  }
}
