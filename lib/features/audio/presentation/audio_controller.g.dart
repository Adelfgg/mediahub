// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'audio_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(myAudioLibrary)
final myAudioLibraryProvider = MyAudioLibraryProvider._();

final class MyAudioLibraryProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<AudioTrack>>,
          List<AudioTrack>,
          Stream<List<AudioTrack>>
        >
    with $FutureModifier<List<AudioTrack>>, $StreamProvider<List<AudioTrack>> {
  MyAudioLibraryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'myAudioLibraryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$myAudioLibraryHash();

  @$internal
  @override
  $StreamProviderElement<List<AudioTrack>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<AudioTrack>> create(Ref ref) {
    return myAudioLibrary(ref);
  }
}

String _$myAudioLibraryHash() => r'e3fcd1774ebf8ef0167af6ce45324255d3d8bbac';

@ProviderFor(userAudioPlaylists)
final userAudioPlaylistsProvider = UserAudioPlaylistsProvider._();

final class UserAudioPlaylistsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<AudioPlaylistRow>>,
          List<AudioPlaylistRow>,
          Stream<List<AudioPlaylistRow>>
        >
    with
        $FutureModifier<List<AudioPlaylistRow>>,
        $StreamProvider<List<AudioPlaylistRow>> {
  UserAudioPlaylistsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'userAudioPlaylistsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$userAudioPlaylistsHash();

  @$internal
  @override
  $StreamProviderElement<List<AudioPlaylistRow>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<AudioPlaylistRow>> create(Ref ref) {
    return userAudioPlaylists(ref);
  }
}

String _$userAudioPlaylistsHash() =>
    r'cf2086e49ffe34767c2a731ae4d8620ddbfcfb1a';

@ProviderFor(playlistEntries)
final playlistEntriesProvider = PlaylistEntriesFamily._();

final class PlaylistEntriesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<AudioPlaylistEntryRow>>,
          List<AudioPlaylistEntryRow>,
          Stream<List<AudioPlaylistEntryRow>>
        >
    with
        $FutureModifier<List<AudioPlaylistEntryRow>>,
        $StreamProvider<List<AudioPlaylistEntryRow>> {
  PlaylistEntriesProvider._({
    required PlaylistEntriesFamily super.from,
    required int super.argument,
  }) : super(
         retry: null,
         name: r'playlistEntriesProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$playlistEntriesHash();

  @override
  String toString() {
    return r'playlistEntriesProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<List<AudioPlaylistEntryRow>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<AudioPlaylistEntryRow>> create(Ref ref) {
    final argument = this.argument as int;
    return playlistEntries(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is PlaylistEntriesProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$playlistEntriesHash() => r'bc73e370c7dd1ccf4ec83ad7c4b08bd4052ad208';

final class PlaylistEntriesFamily extends $Family
    with $FunctionalFamilyOverride<Stream<List<AudioPlaylistEntryRow>>, int> {
  PlaylistEntriesFamily._()
    : super(
        retry: null,
        name: r'playlistEntriesProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  PlaylistEntriesProvider call(int playlistId) =>
      PlaylistEntriesProvider._(argument: playlistId, from: this);

  @override
  String toString() => r'playlistEntriesProvider';
}

@ProviderFor(MusicLibraryController)
final musicLibraryControllerProvider = MusicLibraryControllerProvider._();

final class MusicLibraryControllerProvider
    extends $NotifierProvider<MusicLibraryController, MusicLibraryState> {
  MusicLibraryControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'musicLibraryControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$musicLibraryControllerHash();

  @$internal
  @override
  MusicLibraryController create() => MusicLibraryController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(MusicLibraryState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<MusicLibraryState>(value),
    );
  }
}

String _$musicLibraryControllerHash() =>
    r'3467e6305afa83c16135192cad460ee894fb1862';

abstract class _$MusicLibraryController extends $Notifier<MusicLibraryState> {
  MusicLibraryState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<MusicLibraryState, MusicLibraryState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<MusicLibraryState, MusicLibraryState>,
              MusicLibraryState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
