import 'package:audio_service/audio_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/audio_library_repository.dart';
import '../data/media_audio_handler.dart';
import '../data/music_library_channel.dart';
import '../domain/audio_track.dart';

final audioHandlerProvider = Provider<MediaAudioHandler>((ref) {
  throw UnimplementedError('audioHandlerProvider must be overridden in main()');
});

final audioLibraryRepositoryProvider = Provider<AudioLibraryRepository>((ref) {
  return AudioLibraryRepository();
});

final musicLibraryChannelProvider = Provider<MusicLibraryChannel>((ref) {
  return MusicLibraryChannel();
});

final myAudioFilesProvider = FutureProvider<List<AudioTrack>>((ref) async {
  return ref.watch(audioLibraryRepositoryProvider).listMyAudio();
});

class MusicLibrarySnapshot {
  const MusicLibrarySnapshot({
    required this.authorized,
    required this.songs,
    required this.playlists,
  });

  final bool authorized;
  final List<AudioTrack> songs;
  final List<MusicPlaylistSummary> playlists;
}

final musicLibraryProvider = FutureProvider<MusicLibrarySnapshot>((ref) async {
  final channel = ref.watch(musicLibraryChannelProvider);
  final ok = await channel.requestAuthorization();
  if (!ok) {
    return const MusicLibrarySnapshot(
      authorized: false,
      songs: [],
      playlists: [],
    );
  }
  final songs = await channel.fetchSongs();
  final playlists = await channel.fetchPlaylists();
  return MusicLibrarySnapshot(
    authorized: true,
    songs: songs,
    playlists: playlists,
  );
});

final currentMediaItemProvider = StreamProvider<MediaItem?>((ref) {
  return ref.watch(audioHandlerProvider).mediaItem;
});

final playbackStateProvider = StreamProvider<PlaybackState>((ref) {
  return ref.watch(audioHandlerProvider).playbackState;
});
