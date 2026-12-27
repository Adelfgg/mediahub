// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'MediaHub';

  @override
  String get errorTitle => 'Something went wrong';

  @override
  String get retry => 'Retry';

  @override
  String get cancel => 'Cancel';

  @override
  String get ok => 'OK';

  @override
  String get save => 'Save';

  @override
  String get done => 'Done';

  @override
  String get delete => 'Delete';

  @override
  String get rename => 'Rename';

  @override
  String get share => 'Share';

  @override
  String get play => 'Play';

  @override
  String get info => 'Info';

  @override
  String get add => 'Add';

  @override
  String get search => 'Search';

  @override
  String get all => 'All';

  @override
  String get copy => 'Copy';

  @override
  String get copied => 'Copied to clipboard';

  @override
  String get close => 'Close';

  @override
  String get refresh => 'Refresh';

  @override
  String get clear => 'Clear';

  @override
  String get select => 'Select';

  @override
  String selectedCount(int count) {
    return '$count selected';
  }

  @override
  String get permissionBlockedHint =>
      'Access was denied. Enable it in iOS Settings.';

  @override
  String get openSettings => 'Open Settings';

  @override
  String get allowAccess => 'Allow access';

  @override
  String importedAudioCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files imported',
      one: '1 file imported',
      zero: 'No files imported',
    );
    return '$_temp0';
  }

  @override
  String importedVideosCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count videos imported',
      one: '1 video imported',
      zero: 'No videos imported',
    );
    return '$_temp0';
  }

  @override
  String get unsupportedFile => 'Unsupported file type';

  @override
  String get importFailed => 'Import failed';

  @override
  String get importFromFiles => 'Import from Files';

  @override
  String get confirmDeleteTitle => 'Delete item?';

  @override
  String confirmDeleteBody(String name) {
    return 'This will permanently remove \"$name\" from MediaHub.';
  }

  @override
  String get navVideos => 'Videos';

  @override
  String get navAudio => 'Audio';

  @override
  String get navStreams => 'Streams';

  @override
  String get navSettings => 'Settings';

  @override
  String get photosPermissionTitle => 'Access Your Videos';

  @override
  String get photosPermissionMessage =>
      'MediaHub needs Photos access to display, play, and convert videos stored on your iPhone.';

  @override
  String get limitedAccessBanner => 'Showing selected videos only.';

  @override
  String get changeSelection => 'Change selection';

  @override
  String get allVideos => 'All Videos';

  @override
  String get importedVideos => 'Imported';

  @override
  String get noVideosTitle => 'No videos found';

  @override
  String get noVideosMessage =>
      'Videos from your Photos library or imported from Files will appear here.';

  @override
  String get sortDate => 'Date';

  @override
  String get sortName => 'Name';

  @override
  String get sortSize => 'Size';

  @override
  String get sortDuration => 'Duration';

  @override
  String get convertToAudio => 'Convert to audio';

  @override
  String batchConvert(int count) {
    return 'Convert ($count)';
  }

  @override
  String get icloudDownloadTitle => 'Downloading from iCloud';

  @override
  String get icloudBadge => 'iCloud';

  @override
  String get videoResolution => 'Resolution';

  @override
  String get videoSource => 'Source';

  @override
  String get videoSourcePhotos => 'Photos Library';

  @override
  String get videoSourceImported => 'Imported File';

  @override
  String get videoSize => 'File size';

  @override
  String get videoDate => 'Date';

  @override
  String get videoDuration => 'Duration';

  @override
  String get videoAvailability => 'Location';

  @override
  String get availableLocally => 'On this iPhone';

  @override
  String get availableInCloud => 'Stored in iCloud';

  @override
  String get failedToLoadVideo => 'Could not download or open this video.';

  @override
  String get converterTitle => 'Convert to Audio';

  @override
  String convertingBatch(int count) {
    return '$count videos selected';
  }

  @override
  String get outputFormat => 'Format';

  @override
  String get engineNative => 'Native AVAsset (Fast)';

  @override
  String get engineFfmpeg => 'FFmpeg Audio';

  @override
  String get copyStreamLabel => 'Copy original AAC stream (instant)';

  @override
  String get copyStreamHint =>
      'No re-encoding when the video already uses AAC audio.';

  @override
  String sourceCodecDetected(String codec) {
    return 'Detected audio codec: $codec';
  }

  @override
  String get bitrate => 'Bitrate';

  @override
  String get sampleRate => 'Sample rate';

  @override
  String get trimSection => 'Trim (optional)';

  @override
  String get trimStart => 'Start';

  @override
  String get trimEnd => 'End';

  @override
  String get outputFileName => 'Output filename';

  @override
  String get preserveMetadata => 'Keep metadata & artwork';

  @override
  String get startConversion => 'Start conversion';

  @override
  String addToQueue(int count) {
    return 'Add $count to queue';
  }

  @override
  String get conversionQueue => 'Conversion Queue';

  @override
  String get activeAndQueued => 'Active & Queued';

  @override
  String get conversionHistory => 'History';

  @override
  String get clearFinished => 'Clear finished';

  @override
  String get noConversionsTitle => 'No conversions yet';

  @override
  String get noConversionsMessage =>
      'Long-press any video and choose \"Convert to audio\".';

  @override
  String get savedInFilesHint =>
      'Saved to Files → On My iPhone → MediaHub → Converted';

  @override
  String get statusQueued => 'Queued';

  @override
  String get statusDownloading => 'Downloading from iCloud…';

  @override
  String get statusConverting => 'Converting…';

  @override
  String get statusCompleted => 'Completed';

  @override
  String get statusFailed => 'Failed';

  @override
  String get statusCancelled => 'Cancelled';

  @override
  String get openInAudio => 'Play';

  @override
  String get tabMyAudio => 'My Audio';

  @override
  String get tabMusicLibrary => 'Music';

  @override
  String get tabPlaylists => 'Playlists';

  @override
  String get sourceConverted => 'Converted';

  @override
  String get sourceImported => 'Imported';

  @override
  String get noAudioTitle => 'No audio files yet';

  @override
  String get noAudioMessage =>
      'Convert a video or import audio files from the Files app.';

  @override
  String get musicPermissionTitle => 'Access Apple Music Library';

  @override
  String get musicPermissionMessage =>
      'MediaHub can browse and play downloaded DRM-free songs from your iPhone Music library.';

  @override
  String get musicSongs => 'Songs';

  @override
  String get musicAlbums => 'Albums';

  @override
  String get musicArtists => 'Artists';

  @override
  String get musicPlaylists => 'Playlists';

  @override
  String get unavailableTrack => 'Unavailable';

  @override
  String get unavailableDrmReason =>
      'This track is DRM-protected or stored in Apple Music cloud and cannot be played or converted.';

  @override
  String get noMusicFound => 'No music found on this device.';

  @override
  String get newPlaylist => 'New playlist';

  @override
  String get playlistName => 'Playlist name';

  @override
  String get noPlaylistsTitle => 'No playlists yet';

  @override
  String get noPlaylistsMessage =>
      'Create a playlist to group your audio files and Music library songs.';

  @override
  String get addTracks => 'Add tracks';

  @override
  String get playAll => 'Play all';

  @override
  String get shuffle => 'Shuffle';

  @override
  String get repeatOff => 'Repeat off';

  @override
  String get repeatAll => 'Repeat all';

  @override
  String get repeatOne => 'Repeat one';

  @override
  String get sleepTimer => 'Sleep timer';

  @override
  String get sleepTimerOff => 'Off';

  @override
  String sleepTimerMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get sleepTimerEndOfTrack => 'End of current track';

  @override
  String sleepTimerRemaining(String time) {
    return 'Sleep in $time';
  }

  @override
  String get queue => 'Up next';

  @override
  String get nowPlaying => 'Now Playing';

  @override
  String get playbackSpeed => 'Speed';

  @override
  String get addToPlaylist => 'Add to playlist';

  @override
  String get playNext => 'Play next';

  @override
  String addedToPlaylist(String name) {
    return 'Added to $name';
  }

  @override
  String get addedToQueue => 'Added to queue';

  @override
  String get emptyPlaylist => 'This playlist is empty. Tap + to add tracks.';

  @override
  String tracksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tracks',
      one: '1 track',
      zero: 'No tracks',
    );
    return '$_temp0';
  }

  @override
  String get renameTitle => 'Rename';

  @override
  String get newName => 'New name';

  @override
  String get openUrlTitle => 'Open URL';

  @override
  String get openUrlSubtitle => 'HLS, TS, MP4, MKV & more';

  @override
  String get addM3uTitle => 'Add M3U Playlist';

  @override
  String get addM3uSubtitle => 'From URL or local file';

  @override
  String get addXtreamTitle => 'Xtream Codes';

  @override
  String get addXtreamSubtitle => 'Live TV, Movies & Series';

  @override
  String get favorites => 'Favorites';

  @override
  String get recentlyWatched => 'Recently Watched';

  @override
  String get m3uPlaylists => 'M3U Playlists';

  @override
  String get xtreamAccounts => 'Xtream Accounts';

  @override
  String get urlHistory => 'History';

  @override
  String get streamUrl => 'Stream URL';

  @override
  String get streamTitleOptional => 'Title (optional)';

  @override
  String get customHeaders => 'Custom HTTP headers';

  @override
  String get userAgent => 'User-Agent';

  @override
  String get referrer => 'Referer';

  @override
  String get addHeader => 'Add header';

  @override
  String get liveStreamToggle => 'Live stream (auto-reconnect)';

  @override
  String get playStream => 'Play stream';

  @override
  String get invalidUrl => 'Please enter a valid http/https URL';

  @override
  String get playlistFromUrl => 'From URL';

  @override
  String get playlistFromFile => 'Import .m3u file';

  @override
  String get playlistUrl => 'Playlist URL';

  @override
  String get parsingPlaylist => 'Parsing playlist…';

  @override
  String channelsCount(int count) {
    return '$count channels';
  }

  @override
  String get allGroups => 'All groups';

  @override
  String get chooseGroup => 'Choose group';

  @override
  String get noChannelsFound => 'No channels match your filter.';

  @override
  String playlistUpdated(int count) {
    return 'Playlist updated ($count channels)';
  }

  @override
  String get serverUrl => 'Server URL (http://host:port)';

  @override
  String get username => 'Username';

  @override
  String get password => 'Password';

  @override
  String get accountLabel => 'Account name (optional)';

  @override
  String accountStatus(String status) {
    return 'Status: $status';
  }

  @override
  String expiresOn(String date) {
    return 'Expires: $date';
  }

  @override
  String get noExpiry => 'No expiry';

  @override
  String get liveTv => 'Live TV';

  @override
  String get movies => 'Movies';

  @override
  String get series => 'Series';

  @override
  String seasonLabel(String number) {
    return 'Season $number';
  }

  @override
  String get episodes => 'Episodes';

  @override
  String get cast => 'Cast';

  @override
  String get director => 'Director';

  @override
  String get genre => 'Genre';

  @override
  String get rating => 'Rating';

  @override
  String get noStreamsYetTitle => 'Add your first stream';

  @override
  String get noStreamsYetMessage =>
      'Open a direct stream URL, import an M3U playlist, or sign in to an Xtream Codes server.';

  @override
  String get loginFailed =>
      'Could not sign in. Check server URL and credentials.';

  @override
  String get liveBadge => 'LIVE';

  @override
  String get buffering => 'Buffering…';

  @override
  String reconnecting(int attempt, int max) {
    return 'Reconnecting ($attempt/$max)…';
  }

  @override
  String get streamError => 'Playback error';

  @override
  String get reconnect => 'Reconnect';

  @override
  String get pip => 'Picture-in-Picture';

  @override
  String get pipUnsupportedFormat =>
      'Native iOS PiP requires AVPlayer (HLS .m3u8, MP4, MOV). This format plays with libmpv.';

  @override
  String get audioTracks => 'Audio tracks';

  @override
  String get subtitleTracks => 'Subtitles';

  @override
  String get subtitlesOff => 'Off';

  @override
  String get loadExternalSubtitle => 'Load external .srt / .vtt';

  @override
  String get aspectRatio => 'Aspect ratio';

  @override
  String get fitContain => 'Fit';

  @override
  String get fitCover => 'Fill (Zoom)';

  @override
  String get fitFill => 'Stretch';

  @override
  String get rotationLocked => 'Rotation locked';

  @override
  String get rotationUnlocked => 'Rotation unlocked';

  @override
  String get brightness => 'Brightness';

  @override
  String get volume => 'Volume';

  @override
  String get noTracksAvailable => 'No selectable tracks reported yet.';

  @override
  String get appearanceSection => 'Appearance';

  @override
  String get theme => 'Theme';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeLight => 'Light';

  @override
  String get themeSystem => 'System';

  @override
  String get language => 'Language';

  @override
  String get languageSystem => 'System';

  @override
  String get hapticFeedback => 'Haptic feedback';

  @override
  String get converterDefaultsSection => 'Converter Defaults';

  @override
  String get defaultFormat => 'Default format';

  @override
  String get defaultBitrate => 'Default bitrate';

  @override
  String get defaultSampleRate => 'Default sample rate';

  @override
  String get copyStreamDefault => 'Prefer AAC stream copy';

  @override
  String get playerDefaultsSection => 'Player Defaults';

  @override
  String get defaultSpeed => 'Default playback speed';

  @override
  String get hardwareDecoder => 'Hardware decoding';

  @override
  String get hardwareDecoderHint =>
      'Uses VideoToolbox for smoother playback and lower battery use.';

  @override
  String get autoReconnectLive => 'Auto-reconnect live streams';

  @override
  String get xtreamLiveFormat => 'Xtream Live format';

  @override
  String get storageSection => 'Storage';

  @override
  String get storageConverted => 'Converted audio';

  @override
  String get storageImportedAudio => 'Imported audio';

  @override
  String get storageImportedVideos => 'Imported videos';

  @override
  String get storageCache => 'Temporary & image cache';

  @override
  String get storageTotal => 'Total used';

  @override
  String get clearCache => 'Clear cache';

  @override
  String get clearCacheHint =>
      'Removes temporary files and cached images without deleting your media.';

  @override
  String get cacheCleared => 'Cache cleared';

  @override
  String get aboutSection => 'About';

  @override
  String get viewLogs => 'View logs';

  @override
  String get noLogsYet => 'No logs recorded yet.';

  @override
  String get iosLimitations => 'iOS Limitations';

  @override
  String get limitationDrm =>
      'DRM-protected Apple Music songs and iCloud-only tracks cannot be played or converted by third-party apps.';

  @override
  String get limitationSandbox =>
      'iOS prevents apps from scanning arbitrary folders. Use Photos, Music, Files import, or \"Open in MediaHub\".';

  @override
  String get limitationPip =>
      'Native iOS Picture-in-Picture works via AVPlayer (MP4/MOV/HLS .m3u8). Raw .ts/.mkv streams play using libmpv without PiP.';

  @override
  String get limitationSideload =>
      'With a free Apple ID, sideloaded apps expire every 7 days and must be re-signed with Sideloadly or AltStore (max 3 apps).';

  @override
  String get limitationIcloud =>
      'iCloud-only videos in Photos must be downloaded first before playback or conversion.';
}
