import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/db/app_database.dart';
import '../../../core/permissions/permission_service.dart';
import '../../../core/providers/core_providers.dart';
import '../data/audio_library_repository.dart';
import '../data/music_library_service.dart';
import '../domain/audio_track.dart';

part 'audio_controller.g.dart';

@riverpod
Stream<List<AudioTrack>> myAudioLibrary(Ref ref) {
  final repo = ref.watch(audioLibraryRepositoryProvider);
  Future.microtask(repo.syncFromDisk);
  return repo.watchLibrary();
}

@riverpod
Stream<List<AudioPlaylistRow>> userAudioPlaylists(Ref ref) =>
    ref.watch(audioLibraryRepositoryProvider).watchPlaylists();

@riverpod
Stream<List<AudioPlaylistEntryRow>> playlistEntries(Ref ref, int playlistId) =>
    ref.watch(audioLibraryRepositoryProvider).watchPlaylistEntries(playlistId);

@immutable
class MusicLibraryState {
  const MusicLibraryState({
    this.permission = AppPermissionState.denied,
    this.loading = false,
    this.songs = const [],
    this.albums = const [],
    this.artists = const [],
    this.playlists = const [],
    this.error,
  });

  final AppPermissionState permission;
  final bool loading;
  final List<AudioTrack> songs;
  final List<MusicGroup> albums;
  final List<MusicGroup> artists;
  final List<MusicGroup> playlists;
  final Object? error;

  bool get hasAccess =>
      permission == AppPermissionState.granted || permission == AppPermissionState.limited;

  MusicLibraryState copyWith({
    AppPermissionState? permission,
    bool? loading,
    List<AudioTrack>? songs,
    List<MusicGroup>? albums,
    List<MusicGroup>? artists,
    List<MusicGroup>? playlists,
    Object? error,
    bool clearError = false,
  }) {
    return MusicLibraryState(
      permission: permission ?? this.permission,
      loading: loading ?? this.loading,
      songs: songs ?? this.songs,
      albums: albums ?? this.albums,
      artists: artists ?? this.artists,
      playlists: playlists ?? this.playlists,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

@Riverpod(keepAlive: true)
class MusicLibraryController extends _$MusicLibraryController {
  @override
  MusicLibraryState build() {
    Future.microtask(checkPermissionAndLoad);
    return const MusicLibraryState();
  }

  Future<void> checkPermissionAndLoad() async {
    final status = await ref.read(permissionServiceProvider).mediaLibraryStatus();
    state = state.copyWith(permission: status);
    if (state.hasAccess) {
      await loadAll();
    }
  }

  Future<void> requestPermission() async {
    final status = await ref.read(permissionServiceProvider).requestMediaLibrary();
    state = state.copyWith(permission: status);
    if (state.hasAccess) {
      await loadAll();
    }
  }

  Future<void> loadAll() async {
    state = state.copyWith(loading: true, clearError: true);
    try {
      final svc = ref.read(musicLibraryServiceProvider);
      final results = await Future.wait<dynamic>([
        svc.getSongs(),
        svc.getAlbums(),
        svc.getArtists(),
        svc.getPlaylists(),
      ]);
      if (!ref.mounted) return;
      state = state.copyWith(
        loading: false,
        songs: results[0] as List<AudioTrack>,
        albums: results[1] as List<MusicGroup>,
        artists: results[2] as List<MusicGroup>,
        playlists: results[3] as List<MusicGroup>,
      );
    } catch (e) {
      if (!ref.mounted) return;
      state = state.copyWith(loading: false, error: e);
    }
  }
}
