import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/logging/app_logger.dart';
import '../../../core/permissions/permission_service.dart';
import '../../../core/providers/core_providers.dart';
import '../data/video_repository.dart';
import '../domain/video_album.dart';
import '../domain/video_item.dart';
import '../domain/video_sort.dart';

part 'videos_controller.g.dart';

@immutable
class VideosState {
  const VideosState({
    this.permission = AppPermissionState.denied,
    this.loading = true,
    this.error,
    this.albums = const [],
    this.selectedAlbumId = VideoAlbum.allId,
    this.videos = const [],
    this.sort = const VideoSortOption(),
    this.searchQuery = '',
    this.selectedIds = const {},
    this.cloudStatus = const {},
  });

  final AppPermissionState permission;
  final bool loading;
  final Object? error;
  final List<VideoAlbum> albums;
  final String selectedAlbumId;
  final List<VideoItem> videos;
  final VideoSortOption sort;
  final String searchQuery;
  final Set<String> selectedIds;

  /// Cache of asset ID -> `true` if stored in iCloud (not local).
  final Map<String, bool> cloudStatus;

  bool get hasPhotosAccess =>
      permission == AppPermissionState.granted || permission == AppPermissionState.limited;

  bool get isSelectionMode => selectedIds.isNotEmpty;

  List<VideoItem> get filteredVideos {
    final q = searchQuery.trim().toLowerCase();
    final list = videos.where((v) {
      if (q.isEmpty) return true;
      return v.title.toLowerCase().contains(q);
    }).map((v) {
      final cloud = cloudStatus[v.id];
      return cloud == null ? v : v.copyWith(isInCloud: cloud);
    }).toList();

    list.sort((a, b) {
      final cmp = switch (sort.field) {
        VideoSortField.date => a.createdAt.compareTo(b.createdAt),
        VideoSortField.name => a.title.toLowerCase().compareTo(b.title.toLowerCase()),
        VideoSortField.size => a.sizeBytes.compareTo(b.sizeBytes),
        VideoSortField.duration => a.duration.compareTo(b.duration),
      };
      return sort.ascending ? cmp : -cmp;
    });
    return list;
  }

  VideosState copyWith({
    AppPermissionState? permission,
    bool? loading,
    Object? error,
    bool clearError = false,
    List<VideoAlbum>? albums,
    String? selectedAlbumId,
    List<VideoItem>? videos,
    VideoSortOption? sort,
    String? searchQuery,
    Set<String>? selectedIds,
    Map<String, bool>? cloudStatus,
  }) {
    return VideosState(
      permission: permission ?? this.permission,
      loading: loading ?? this.loading,
      error: clearError ? null : (error ?? this.error),
      albums: albums ?? this.albums,
      selectedAlbumId: selectedAlbumId ?? this.selectedAlbumId,
      videos: videos ?? this.videos,
      sort: sort ?? this.sort,
      searchQuery: searchQuery ?? this.searchQuery,
      selectedIds: selectedIds ?? this.selectedIds,
      cloudStatus: cloudStatus ?? this.cloudStatus,
    );
  }
}

@Riverpod(keepAlive: true)
class VideosController extends _$VideosController {
  String _allLabel = 'All Videos';
  String _importedLabel = 'Imported';

  @override
  VideosState build() {
    Future.microtask(initialize);
    return const VideosState();
  }

  void setLabels({required String allLabel, required String importedLabel}) {
    _allLabel = allLabel;
    _importedLabel = importedLabel;
  }

  Future<void> initialize() async {
    final perms = ref.read(permissionServiceProvider);
    final status = await perms.photosStatus();
    state = state.copyWith(permission: status, loading: false);
    if (state.hasPhotosAccess) {
      await loadLibrary();
    } else {
      // Still show Files-imported videos even if Photos access isn't granted yet.
      final imported = await ref.read(videoRepositoryProvider).loadImportedVideos();
      state = state.copyWith(videos: imported);
    }
  }

  Future<void> requestPermission() async {
    final perms = ref.read(permissionServiceProvider);
    final status = await perms.requestPhotos();
    state = state.copyWith(permission: status);
    if (state.hasPhotosAccess) {
      await loadLibrary();
    }
  }

  Future<void> changeLimitedSelection() async {
    final perms = ref.read(permissionServiceProvider);
    await perms.presentLimitedPhotosPicker();
    await loadLibrary();
  }

  Future<void> loadLibrary() async {
    state = state.copyWith(loading: true, clearError: true);
    try {
      final repo = ref.read(videoRepositoryProvider);
      final albums = await repo.loadAlbums(
        allLabel: _allLabel,
        importedLabel: _importedLabel,
      );
      final selected = albums.any((a) => a.id == state.selectedAlbumId)
          ? albums.firstWhere((a) => a.id == state.selectedAlbumId)
          : albums.first;
      final videos = await repo.loadVideosForAlbum(selected);
      state = state.copyWith(
        loading: false,
        albums: albums,
        selectedAlbumId: selected.id,
        videos: videos,
      );
      unawaited(_probeCloudStatus(videos));
    } catch (e, st) {
      AppLogger.e('Failed to load videos', e, st);
      state = state.copyWith(loading: false, error: e);
    }
  }

  Future<void> selectAlbum(String albumId) async {
    final album = state.albums.where((a) => a.id == albumId).firstOrNull;
    if (album == null) return;
    state = state.copyWith(selectedAlbumId: albumId, loading: true, clearError: true);
    try {
      final videos = await ref.read(videoRepositoryProvider).loadVideosForAlbum(album);
      state = state.copyWith(loading: false, videos: videos);
      unawaited(_probeCloudStatus(videos));
    } catch (e, st) {
      AppLogger.e('Failed to load album $albumId', e, st);
      state = state.copyWith(loading: false, error: e);
    }
  }

  Future<void> _probeCloudStatus(List<VideoItem> videos) async {
    final repo = ref.read(videoRepositoryProvider);
    final updated = Map<String, bool>.from(state.cloudStatus);
    var changed = false;
    // Check in small batches so scrolling stays silky smooth.
    for (final video in videos.take(120)) {
      if (video.isImported || updated.containsKey(video.id)) continue;
      final local = await repo.isLocallyAvailable(video);
      updated[video.id] = !local;
      changed = true;
      if (updated.length % 12 == 0 && ref.mounted) {
        state = state.copyWith(cloudStatus: Map.unmodifiable(updated));
      }
    }
    if (changed && ref.mounted) {
      state = state.copyWith(cloudStatus: Map.unmodifiable(updated));
    }
  }

  void setSort(VideoSortOption sort) {
    state = state.copyWith(sort: sort);
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  void toggleSelection(String id) {
    final next = Set<String>.from(state.selectedIds);
    if (next.contains(id)) {
      next.remove(id);
    } else {
      next.add(id);
    }
    state = state.copyWith(selectedIds: next);
  }

  void clearSelection() {
    state = state.copyWith(selectedIds: const {});
  }

  Future<int> importFromFiles() async {
    final count = await ref.read(videoRepositoryProvider).importFromFiles();
    if (count > 0) {
      await loadLibrary();
    }
    return count;
  }

  Future<void> deleteImported(VideoItem item) async {
    await ref.read(videoRepositoryProvider).deleteImported(item);
    final nextSelected = Set<String>.from(state.selectedIds)..remove(item.id);
    state = state.copyWith(selectedIds: nextSelected);
    await loadLibrary();
  }
}
