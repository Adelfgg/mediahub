import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:photo_manager/photo_manager.dart';

import '../../../core/services/permission_service.dart';
import '../data/video_repository.dart';
import '../domain/video_item.dart';

class VideosState {
  const VideosState({
    this.access = PhotoLibraryAccess.authorized,
    this.albums = const [],
    this.selectedAlbumId,
    this.videos = const [],
    this.searchQuery = '',
    this.sortField = VideoSortField.date,
    this.sortAscending = false,
    this.isLoading = true,
    this.errorMessage,
  });

  final PhotoLibraryAccess access;
  final List<VideoAlbum> albums;
  final String? selectedAlbumId;
  final List<VideoItem> videos;
  final String searchQuery;
  final VideoSortField sortField;
  final bool sortAscending;
  final bool isLoading;
  final String? errorMessage;

  List<VideoItem> get visibleVideos {
    final q = searchQuery.trim().toLowerCase();
    final filtered = q.isEmpty
        ? List<VideoItem>.from(videos)
        : videos.where((v) => v.title.toLowerCase().contains(q)).toList();

    filtered.sort((a, b) {
      final cmp = switch (sortField) {
        VideoSortField.date => a.createdAt.compareTo(b.createdAt),
        VideoSortField.name =>
          a.title.toLowerCase().compareTo(b.title.toLowerCase()),
        VideoSortField.size => a.sizeBytes.compareTo(b.sizeBytes),
        VideoSortField.duration => a.duration.compareTo(b.duration),
      };
      return sortAscending ? cmp : -cmp;
    });
    return filtered;
  }

  VideosState copyWith({
    PhotoLibraryAccess? access,
    List<VideoAlbum>? albums,
    String? selectedAlbumId,
    bool clearSelectedAlbum = false,
    List<VideoItem>? videos,
    String? searchQuery,
    VideoSortField? sortField,
    bool? sortAscending,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
  }) {
    return VideosState(
      access: access ?? this.access,
      albums: albums ?? this.albums,
      selectedAlbumId:
          clearSelectedAlbum ? null : (selectedAlbumId ?? this.selectedAlbumId),
      videos: videos ?? this.videos,
      searchQuery: searchQuery ?? this.searchQuery,
      sortField: sortField ?? this.sortField,
      sortAscending: sortAscending ?? this.sortAscending,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

final videoRepositoryProvider = Provider<VideoRepository>((ref) {
  return VideoRepository();
});

class VideosController extends StateNotifier<VideosState> {
  VideosController(this._repo) : super(const VideosState()) {
    refresh();
  }

  final VideoRepository _repo;

  Future<void> refresh() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final access = await PermissionService.requestPhotosPermission();
      if (access == PhotoLibraryAccess.denied) {
        final imported = await _repo.loadImportedFiles();
        state = state.copyWith(
          access: access,
          videos: imported,
          albums: const [],
          isLoading: false,
        );
        return;
      }

      final albums = await _repo.loadAlbums();
      AssetPathEntity? selectedEntity;
      if (state.selectedAlbumId != null) {
        for (final album in albums) {
          if (album.id == state.selectedAlbumId) {
            selectedEntity = album.pathEntity;
            break;
          }
        }
      }
      final videos = await _repo.loadVideos(album: selectedEntity);
      state = state.copyWith(
        access: access,
        albums: albums,
        videos: videos,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.toString(),
      );
    }
  }

  Future<void> selectAlbum(String? albumId) async {
    state = state.copyWith(
      selectedAlbumId: albumId,
      clearSelectedAlbum: albumId == null,
    );
    await refresh();
  }

  Future<void> manageLimitedSelection() async {
    await PermissionService.presentLimitedPhotoPicker();
    await refresh();
  }

  Future<void> importFromFiles() async {
    final imported = await _repo.importVideoFromFiles();
    if (imported != null) {
      state = state.copyWith(videos: [imported, ...state.videos]);
    }
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  void setSort(VideoSortField field) {
    if (state.sortField == field) {
      state = state.copyWith(sortAscending: !state.sortAscending);
    } else {
      state = state.copyWith(sortField: field, sortAscending: false);
    }
  }
}

final videosControllerProvider =
    StateNotifierProvider<VideosController, VideosState>((ref) {
  return VideosController(ref.watch(videoRepositoryProvider));
});
