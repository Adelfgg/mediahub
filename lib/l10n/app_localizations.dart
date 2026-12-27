import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'MediaHub'**
  String get appTitle;

  /// No description provided for @errorTitle.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get errorTitle;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @rename.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get rename;

  /// No description provided for @share.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// No description provided for @play.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get play;

  /// No description provided for @info.
  ///
  /// In en, this message translates to:
  /// **'Info'**
  String get info;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @copy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copy;

  /// No description provided for @copied.
  ///
  /// In en, this message translates to:
  /// **'Copied to clipboard'**
  String get copied;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @refresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @select.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get select;

  /// No description provided for @selectedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} selected'**
  String selectedCount(int count);

  /// No description provided for @permissionBlockedHint.
  ///
  /// In en, this message translates to:
  /// **'Access was denied. Enable it in iOS Settings.'**
  String get permissionBlockedHint;

  /// No description provided for @openSettings.
  ///
  /// In en, this message translates to:
  /// **'Open Settings'**
  String get openSettings;

  /// No description provided for @allowAccess.
  ///
  /// In en, this message translates to:
  /// **'Allow access'**
  String get allowAccess;

  /// No description provided for @importedAudioCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No files imported} =1{1 file imported} other{{count} files imported}}'**
  String importedAudioCount(int count);

  /// No description provided for @importedVideosCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No videos imported} =1{1 video imported} other{{count} videos imported}}'**
  String importedVideosCount(int count);

  /// No description provided for @unsupportedFile.
  ///
  /// In en, this message translates to:
  /// **'Unsupported file type'**
  String get unsupportedFile;

  /// No description provided for @importFailed.
  ///
  /// In en, this message translates to:
  /// **'Import failed'**
  String get importFailed;

  /// No description provided for @importFromFiles.
  ///
  /// In en, this message translates to:
  /// **'Import from Files'**
  String get importFromFiles;

  /// No description provided for @confirmDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete item?'**
  String get confirmDeleteTitle;

  /// No description provided for @confirmDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'This will permanently remove \"{name}\" from MediaHub.'**
  String confirmDeleteBody(String name);

  /// No description provided for @navVideos.
  ///
  /// In en, this message translates to:
  /// **'Videos'**
  String get navVideos;

  /// No description provided for @navAudio.
  ///
  /// In en, this message translates to:
  /// **'Audio'**
  String get navAudio;

  /// No description provided for @navStreams.
  ///
  /// In en, this message translates to:
  /// **'Streams'**
  String get navStreams;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @photosPermissionTitle.
  ///
  /// In en, this message translates to:
  /// **'Access Your Videos'**
  String get photosPermissionTitle;

  /// No description provided for @photosPermissionMessage.
  ///
  /// In en, this message translates to:
  /// **'MediaHub needs Photos access to display, play, and convert videos stored on your iPhone.'**
  String get photosPermissionMessage;

  /// No description provided for @limitedAccessBanner.
  ///
  /// In en, this message translates to:
  /// **'Showing selected videos only.'**
  String get limitedAccessBanner;

  /// No description provided for @changeSelection.
  ///
  /// In en, this message translates to:
  /// **'Change selection'**
  String get changeSelection;

  /// No description provided for @allVideos.
  ///
  /// In en, this message translates to:
  /// **'All Videos'**
  String get allVideos;

  /// No description provided for @importedVideos.
  ///
  /// In en, this message translates to:
  /// **'Imported'**
  String get importedVideos;

  /// No description provided for @noVideosTitle.
  ///
  /// In en, this message translates to:
  /// **'No videos found'**
  String get noVideosTitle;

  /// No description provided for @noVideosMessage.
  ///
  /// In en, this message translates to:
  /// **'Videos from your Photos library or imported from Files will appear here.'**
  String get noVideosMessage;

  /// No description provided for @sortDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get sortDate;

  /// No description provided for @sortName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get sortName;

  /// No description provided for @sortSize.
  ///
  /// In en, this message translates to:
  /// **'Size'**
  String get sortSize;

  /// No description provided for @sortDuration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get sortDuration;

  /// No description provided for @convertToAudio.
  ///
  /// In en, this message translates to:
  /// **'Convert to audio'**
  String get convertToAudio;

  /// No description provided for @batchConvert.
  ///
  /// In en, this message translates to:
  /// **'Convert ({count})'**
  String batchConvert(int count);

  /// No description provided for @icloudDownloadTitle.
  ///
  /// In en, this message translates to:
  /// **'Downloading from iCloud'**
  String get icloudDownloadTitle;

  /// No description provided for @icloudBadge.
  ///
  /// In en, this message translates to:
  /// **'iCloud'**
  String get icloudBadge;

  /// No description provided for @videoResolution.
  ///
  /// In en, this message translates to:
  /// **'Resolution'**
  String get videoResolution;

  /// No description provided for @videoSource.
  ///
  /// In en, this message translates to:
  /// **'Source'**
  String get videoSource;

  /// No description provided for @videoSourcePhotos.
  ///
  /// In en, this message translates to:
  /// **'Photos Library'**
  String get videoSourcePhotos;

  /// No description provided for @videoSourceImported.
  ///
  /// In en, this message translates to:
  /// **'Imported File'**
  String get videoSourceImported;

  /// No description provided for @videoSize.
  ///
  /// In en, this message translates to:
  /// **'File size'**
  String get videoSize;

  /// No description provided for @videoDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get videoDate;

  /// No description provided for @videoDuration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get videoDuration;

  /// No description provided for @videoAvailability.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get videoAvailability;

  /// No description provided for @availableLocally.
  ///
  /// In en, this message translates to:
  /// **'On this iPhone'**
  String get availableLocally;

  /// No description provided for @availableInCloud.
  ///
  /// In en, this message translates to:
  /// **'Stored in iCloud'**
  String get availableInCloud;

  /// No description provided for @failedToLoadVideo.
  ///
  /// In en, this message translates to:
  /// **'Could not download or open this video.'**
  String get failedToLoadVideo;

  /// No description provided for @converterTitle.
  ///
  /// In en, this message translates to:
  /// **'Convert to Audio'**
  String get converterTitle;

  /// No description provided for @convertingBatch.
  ///
  /// In en, this message translates to:
  /// **'{count} videos selected'**
  String convertingBatch(int count);

  /// No description provided for @outputFormat.
  ///
  /// In en, this message translates to:
  /// **'Format'**
  String get outputFormat;

  /// No description provided for @engineNative.
  ///
  /// In en, this message translates to:
  /// **'Native AVAsset (Fast)'**
  String get engineNative;

  /// No description provided for @engineFfmpeg.
  ///
  /// In en, this message translates to:
  /// **'FFmpeg Audio'**
  String get engineFfmpeg;

  /// No description provided for @copyStreamLabel.
  ///
  /// In en, this message translates to:
  /// **'Copy original AAC stream (instant)'**
  String get copyStreamLabel;

  /// No description provided for @copyStreamHint.
  ///
  /// In en, this message translates to:
  /// **'No re-encoding when the video already uses AAC audio.'**
  String get copyStreamHint;

  /// No description provided for @sourceCodecDetected.
  ///
  /// In en, this message translates to:
  /// **'Detected audio codec: {codec}'**
  String sourceCodecDetected(String codec);

  /// No description provided for @bitrate.
  ///
  /// In en, this message translates to:
  /// **'Bitrate'**
  String get bitrate;

  /// No description provided for @sampleRate.
  ///
  /// In en, this message translates to:
  /// **'Sample rate'**
  String get sampleRate;

  /// No description provided for @trimSection.
  ///
  /// In en, this message translates to:
  /// **'Trim (optional)'**
  String get trimSection;

  /// No description provided for @trimStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get trimStart;

  /// No description provided for @trimEnd.
  ///
  /// In en, this message translates to:
  /// **'End'**
  String get trimEnd;

  /// No description provided for @outputFileName.
  ///
  /// In en, this message translates to:
  /// **'Output filename'**
  String get outputFileName;

  /// No description provided for @preserveMetadata.
  ///
  /// In en, this message translates to:
  /// **'Keep metadata & artwork'**
  String get preserveMetadata;

  /// No description provided for @startConversion.
  ///
  /// In en, this message translates to:
  /// **'Start conversion'**
  String get startConversion;

  /// No description provided for @addToQueue.
  ///
  /// In en, this message translates to:
  /// **'Add {count} to queue'**
  String addToQueue(int count);

  /// No description provided for @conversionQueue.
  ///
  /// In en, this message translates to:
  /// **'Conversion Queue'**
  String get conversionQueue;

  /// No description provided for @activeAndQueued.
  ///
  /// In en, this message translates to:
  /// **'Active & Queued'**
  String get activeAndQueued;

  /// No description provided for @conversionHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get conversionHistory;

  /// No description provided for @clearFinished.
  ///
  /// In en, this message translates to:
  /// **'Clear finished'**
  String get clearFinished;

  /// No description provided for @noConversionsTitle.
  ///
  /// In en, this message translates to:
  /// **'No conversions yet'**
  String get noConversionsTitle;

  /// No description provided for @noConversionsMessage.
  ///
  /// In en, this message translates to:
  /// **'Long-press any video and choose \"Convert to audio\".'**
  String get noConversionsMessage;

  /// No description provided for @savedInFilesHint.
  ///
  /// In en, this message translates to:
  /// **'Saved to Files → On My iPhone → MediaHub → Converted'**
  String get savedInFilesHint;

  /// No description provided for @statusQueued.
  ///
  /// In en, this message translates to:
  /// **'Queued'**
  String get statusQueued;

  /// No description provided for @statusDownloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading from iCloud…'**
  String get statusDownloading;

  /// No description provided for @statusConverting.
  ///
  /// In en, this message translates to:
  /// **'Converting…'**
  String get statusConverting;

  /// No description provided for @statusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get statusCompleted;

  /// No description provided for @statusFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get statusFailed;

  /// No description provided for @statusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get statusCancelled;

  /// No description provided for @openInAudio.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get openInAudio;

  /// No description provided for @tabMyAudio.
  ///
  /// In en, this message translates to:
  /// **'My Audio'**
  String get tabMyAudio;

  /// No description provided for @tabMusicLibrary.
  ///
  /// In en, this message translates to:
  /// **'Music'**
  String get tabMusicLibrary;

  /// No description provided for @tabPlaylists.
  ///
  /// In en, this message translates to:
  /// **'Playlists'**
  String get tabPlaylists;

  /// No description provided for @sourceConverted.
  ///
  /// In en, this message translates to:
  /// **'Converted'**
  String get sourceConverted;

  /// No description provided for @sourceImported.
  ///
  /// In en, this message translates to:
  /// **'Imported'**
  String get sourceImported;

  /// No description provided for @noAudioTitle.
  ///
  /// In en, this message translates to:
  /// **'No audio files yet'**
  String get noAudioTitle;

  /// No description provided for @noAudioMessage.
  ///
  /// In en, this message translates to:
  /// **'Convert a video or import audio files from the Files app.'**
  String get noAudioMessage;

  /// No description provided for @musicPermissionTitle.
  ///
  /// In en, this message translates to:
  /// **'Access Apple Music Library'**
  String get musicPermissionTitle;

  /// No description provided for @musicPermissionMessage.
  ///
  /// In en, this message translates to:
  /// **'MediaHub can browse and play downloaded DRM-free songs from your iPhone Music library.'**
  String get musicPermissionMessage;

  /// No description provided for @musicSongs.
  ///
  /// In en, this message translates to:
  /// **'Songs'**
  String get musicSongs;

  /// No description provided for @musicAlbums.
  ///
  /// In en, this message translates to:
  /// **'Albums'**
  String get musicAlbums;

  /// No description provided for @musicArtists.
  ///
  /// In en, this message translates to:
  /// **'Artists'**
  String get musicArtists;

  /// No description provided for @musicPlaylists.
  ///
  /// In en, this message translates to:
  /// **'Playlists'**
  String get musicPlaylists;

  /// No description provided for @unavailableTrack.
  ///
  /// In en, this message translates to:
  /// **'Unavailable'**
  String get unavailableTrack;

  /// No description provided for @unavailableDrmReason.
  ///
  /// In en, this message translates to:
  /// **'This track is DRM-protected or stored in Apple Music cloud and cannot be played or converted.'**
  String get unavailableDrmReason;

  /// No description provided for @noMusicFound.
  ///
  /// In en, this message translates to:
  /// **'No music found on this device.'**
  String get noMusicFound;

  /// No description provided for @newPlaylist.
  ///
  /// In en, this message translates to:
  /// **'New playlist'**
  String get newPlaylist;

  /// No description provided for @playlistName.
  ///
  /// In en, this message translates to:
  /// **'Playlist name'**
  String get playlistName;

  /// No description provided for @noPlaylistsTitle.
  ///
  /// In en, this message translates to:
  /// **'No playlists yet'**
  String get noPlaylistsTitle;

  /// No description provided for @noPlaylistsMessage.
  ///
  /// In en, this message translates to:
  /// **'Create a playlist to group your audio files and Music library songs.'**
  String get noPlaylistsMessage;

  /// No description provided for @addTracks.
  ///
  /// In en, this message translates to:
  /// **'Add tracks'**
  String get addTracks;

  /// No description provided for @playAll.
  ///
  /// In en, this message translates to:
  /// **'Play all'**
  String get playAll;

  /// No description provided for @shuffle.
  ///
  /// In en, this message translates to:
  /// **'Shuffle'**
  String get shuffle;

  /// No description provided for @repeatOff.
  ///
  /// In en, this message translates to:
  /// **'Repeat off'**
  String get repeatOff;

  /// No description provided for @repeatAll.
  ///
  /// In en, this message translates to:
  /// **'Repeat all'**
  String get repeatAll;

  /// No description provided for @repeatOne.
  ///
  /// In en, this message translates to:
  /// **'Repeat one'**
  String get repeatOne;

  /// No description provided for @sleepTimer.
  ///
  /// In en, this message translates to:
  /// **'Sleep timer'**
  String get sleepTimer;

  /// No description provided for @sleepTimerOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get sleepTimerOff;

  /// No description provided for @sleepTimerMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String sleepTimerMinutes(int minutes);

  /// No description provided for @sleepTimerEndOfTrack.
  ///
  /// In en, this message translates to:
  /// **'End of current track'**
  String get sleepTimerEndOfTrack;

  /// No description provided for @sleepTimerRemaining.
  ///
  /// In en, this message translates to:
  /// **'Sleep in {time}'**
  String sleepTimerRemaining(String time);

  /// No description provided for @queue.
  ///
  /// In en, this message translates to:
  /// **'Up next'**
  String get queue;

  /// No description provided for @nowPlaying.
  ///
  /// In en, this message translates to:
  /// **'Now Playing'**
  String get nowPlaying;

  /// No description provided for @playbackSpeed.
  ///
  /// In en, this message translates to:
  /// **'Speed'**
  String get playbackSpeed;

  /// No description provided for @addToPlaylist.
  ///
  /// In en, this message translates to:
  /// **'Add to playlist'**
  String get addToPlaylist;

  /// No description provided for @playNext.
  ///
  /// In en, this message translates to:
  /// **'Play next'**
  String get playNext;

  /// No description provided for @addedToPlaylist.
  ///
  /// In en, this message translates to:
  /// **'Added to {name}'**
  String addedToPlaylist(String name);

  /// No description provided for @addedToQueue.
  ///
  /// In en, this message translates to:
  /// **'Added to queue'**
  String get addedToQueue;

  /// No description provided for @emptyPlaylist.
  ///
  /// In en, this message translates to:
  /// **'This playlist is empty. Tap + to add tracks.'**
  String get emptyPlaylist;

  /// No description provided for @tracksCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No tracks} =1{1 track} other{{count} tracks}}'**
  String tracksCount(int count);

  /// No description provided for @renameTitle.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get renameTitle;

  /// No description provided for @newName.
  ///
  /// In en, this message translates to:
  /// **'New name'**
  String get newName;

  /// No description provided for @openUrlTitle.
  ///
  /// In en, this message translates to:
  /// **'Open URL'**
  String get openUrlTitle;

  /// No description provided for @openUrlSubtitle.
  ///
  /// In en, this message translates to:
  /// **'HLS, TS, MP4, MKV & more'**
  String get openUrlSubtitle;

  /// No description provided for @addM3uTitle.
  ///
  /// In en, this message translates to:
  /// **'Add M3U Playlist'**
  String get addM3uTitle;

  /// No description provided for @addM3uSubtitle.
  ///
  /// In en, this message translates to:
  /// **'From URL or local file'**
  String get addM3uSubtitle;

  /// No description provided for @addXtreamTitle.
  ///
  /// In en, this message translates to:
  /// **'Xtream Codes'**
  String get addXtreamTitle;

  /// No description provided for @addXtreamSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Live TV, Movies & Series'**
  String get addXtreamSubtitle;

  /// No description provided for @favorites.
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get favorites;

  /// No description provided for @recentlyWatched.
  ///
  /// In en, this message translates to:
  /// **'Recently Watched'**
  String get recentlyWatched;

  /// No description provided for @m3uPlaylists.
  ///
  /// In en, this message translates to:
  /// **'M3U Playlists'**
  String get m3uPlaylists;

  /// No description provided for @xtreamAccounts.
  ///
  /// In en, this message translates to:
  /// **'Xtream Accounts'**
  String get xtreamAccounts;

  /// No description provided for @urlHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get urlHistory;

  /// No description provided for @streamUrl.
  ///
  /// In en, this message translates to:
  /// **'Stream URL'**
  String get streamUrl;

  /// No description provided for @streamTitleOptional.
  ///
  /// In en, this message translates to:
  /// **'Title (optional)'**
  String get streamTitleOptional;

  /// No description provided for @customHeaders.
  ///
  /// In en, this message translates to:
  /// **'Custom HTTP headers'**
  String get customHeaders;

  /// No description provided for @userAgent.
  ///
  /// In en, this message translates to:
  /// **'User-Agent'**
  String get userAgent;

  /// No description provided for @referrer.
  ///
  /// In en, this message translates to:
  /// **'Referer'**
  String get referrer;

  /// No description provided for @addHeader.
  ///
  /// In en, this message translates to:
  /// **'Add header'**
  String get addHeader;

  /// No description provided for @liveStreamToggle.
  ///
  /// In en, this message translates to:
  /// **'Live stream (auto-reconnect)'**
  String get liveStreamToggle;

  /// No description provided for @playStream.
  ///
  /// In en, this message translates to:
  /// **'Play stream'**
  String get playStream;

  /// No description provided for @invalidUrl.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid http/https URL'**
  String get invalidUrl;

  /// No description provided for @playlistFromUrl.
  ///
  /// In en, this message translates to:
  /// **'From URL'**
  String get playlistFromUrl;

  /// No description provided for @playlistFromFile.
  ///
  /// In en, this message translates to:
  /// **'Import .m3u file'**
  String get playlistFromFile;

  /// No description provided for @playlistUrl.
  ///
  /// In en, this message translates to:
  /// **'Playlist URL'**
  String get playlistUrl;

  /// No description provided for @parsingPlaylist.
  ///
  /// In en, this message translates to:
  /// **'Parsing playlist…'**
  String get parsingPlaylist;

  /// No description provided for @channelsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} channels'**
  String channelsCount(int count);

  /// No description provided for @allGroups.
  ///
  /// In en, this message translates to:
  /// **'All groups'**
  String get allGroups;

  /// No description provided for @chooseGroup.
  ///
  /// In en, this message translates to:
  /// **'Choose group'**
  String get chooseGroup;

  /// No description provided for @noChannelsFound.
  ///
  /// In en, this message translates to:
  /// **'No channels match your filter.'**
  String get noChannelsFound;

  /// No description provided for @playlistUpdated.
  ///
  /// In en, this message translates to:
  /// **'Playlist updated ({count} channels)'**
  String playlistUpdated(int count);

  /// No description provided for @serverUrl.
  ///
  /// In en, this message translates to:
  /// **'Server URL (http://host:port)'**
  String get serverUrl;

  /// No description provided for @username.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get username;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @accountLabel.
  ///
  /// In en, this message translates to:
  /// **'Account name (optional)'**
  String get accountLabel;

  /// No description provided for @accountStatus.
  ///
  /// In en, this message translates to:
  /// **'Status: {status}'**
  String accountStatus(String status);

  /// No description provided for @expiresOn.
  ///
  /// In en, this message translates to:
  /// **'Expires: {date}'**
  String expiresOn(String date);

  /// No description provided for @noExpiry.
  ///
  /// In en, this message translates to:
  /// **'No expiry'**
  String get noExpiry;

  /// No description provided for @liveTv.
  ///
  /// In en, this message translates to:
  /// **'Live TV'**
  String get liveTv;

  /// No description provided for @movies.
  ///
  /// In en, this message translates to:
  /// **'Movies'**
  String get movies;

  /// No description provided for @series.
  ///
  /// In en, this message translates to:
  /// **'Series'**
  String get series;

  /// No description provided for @seasonLabel.
  ///
  /// In en, this message translates to:
  /// **'Season {number}'**
  String seasonLabel(String number);

  /// No description provided for @episodes.
  ///
  /// In en, this message translates to:
  /// **'Episodes'**
  String get episodes;

  /// No description provided for @cast.
  ///
  /// In en, this message translates to:
  /// **'Cast'**
  String get cast;

  /// No description provided for @director.
  ///
  /// In en, this message translates to:
  /// **'Director'**
  String get director;

  /// No description provided for @genre.
  ///
  /// In en, this message translates to:
  /// **'Genre'**
  String get genre;

  /// No description provided for @rating.
  ///
  /// In en, this message translates to:
  /// **'Rating'**
  String get rating;

  /// No description provided for @noStreamsYetTitle.
  ///
  /// In en, this message translates to:
  /// **'Add your first stream'**
  String get noStreamsYetTitle;

  /// No description provided for @noStreamsYetMessage.
  ///
  /// In en, this message translates to:
  /// **'Open a direct stream URL, import an M3U playlist, or sign in to an Xtream Codes server.'**
  String get noStreamsYetMessage;

  /// No description provided for @loginFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not sign in. Check server URL and credentials.'**
  String get loginFailed;

  /// No description provided for @liveBadge.
  ///
  /// In en, this message translates to:
  /// **'LIVE'**
  String get liveBadge;

  /// No description provided for @buffering.
  ///
  /// In en, this message translates to:
  /// **'Buffering…'**
  String get buffering;

  /// No description provided for @reconnecting.
  ///
  /// In en, this message translates to:
  /// **'Reconnecting ({attempt}/{max})…'**
  String reconnecting(int attempt, int max);

  /// No description provided for @streamError.
  ///
  /// In en, this message translates to:
  /// **'Playback error'**
  String get streamError;

  /// No description provided for @reconnect.
  ///
  /// In en, this message translates to:
  /// **'Reconnect'**
  String get reconnect;

  /// No description provided for @pip.
  ///
  /// In en, this message translates to:
  /// **'Picture-in-Picture'**
  String get pip;

  /// No description provided for @pipUnsupportedFormat.
  ///
  /// In en, this message translates to:
  /// **'Native iOS PiP requires AVPlayer (HLS .m3u8, MP4, MOV). This format plays with libmpv.'**
  String get pipUnsupportedFormat;

  /// No description provided for @audioTracks.
  ///
  /// In en, this message translates to:
  /// **'Audio tracks'**
  String get audioTracks;

  /// No description provided for @subtitleTracks.
  ///
  /// In en, this message translates to:
  /// **'Subtitles'**
  String get subtitleTracks;

  /// No description provided for @subtitlesOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get subtitlesOff;

  /// No description provided for @loadExternalSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Load external .srt / .vtt'**
  String get loadExternalSubtitle;

  /// No description provided for @aspectRatio.
  ///
  /// In en, this message translates to:
  /// **'Aspect ratio'**
  String get aspectRatio;

  /// No description provided for @fitContain.
  ///
  /// In en, this message translates to:
  /// **'Fit'**
  String get fitContain;

  /// No description provided for @fitCover.
  ///
  /// In en, this message translates to:
  /// **'Fill (Zoom)'**
  String get fitCover;

  /// No description provided for @fitFill.
  ///
  /// In en, this message translates to:
  /// **'Stretch'**
  String get fitFill;

  /// No description provided for @rotationLocked.
  ///
  /// In en, this message translates to:
  /// **'Rotation locked'**
  String get rotationLocked;

  /// No description provided for @rotationUnlocked.
  ///
  /// In en, this message translates to:
  /// **'Rotation unlocked'**
  String get rotationUnlocked;

  /// No description provided for @brightness.
  ///
  /// In en, this message translates to:
  /// **'Brightness'**
  String get brightness;

  /// No description provided for @volume.
  ///
  /// In en, this message translates to:
  /// **'Volume'**
  String get volume;

  /// No description provided for @noTracksAvailable.
  ///
  /// In en, this message translates to:
  /// **'No selectable tracks reported yet.'**
  String get noTracksAvailable;

  /// No description provided for @appearanceSection.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearanceSection;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get languageSystem;

  /// No description provided for @hapticFeedback.
  ///
  /// In en, this message translates to:
  /// **'Haptic feedback'**
  String get hapticFeedback;

  /// No description provided for @converterDefaultsSection.
  ///
  /// In en, this message translates to:
  /// **'Converter Defaults'**
  String get converterDefaultsSection;

  /// No description provided for @defaultFormat.
  ///
  /// In en, this message translates to:
  /// **'Default format'**
  String get defaultFormat;

  /// No description provided for @defaultBitrate.
  ///
  /// In en, this message translates to:
  /// **'Default bitrate'**
  String get defaultBitrate;

  /// No description provided for @defaultSampleRate.
  ///
  /// In en, this message translates to:
  /// **'Default sample rate'**
  String get defaultSampleRate;

  /// No description provided for @copyStreamDefault.
  ///
  /// In en, this message translates to:
  /// **'Prefer AAC stream copy'**
  String get copyStreamDefault;

  /// No description provided for @playerDefaultsSection.
  ///
  /// In en, this message translates to:
  /// **'Player Defaults'**
  String get playerDefaultsSection;

  /// No description provided for @defaultSpeed.
  ///
  /// In en, this message translates to:
  /// **'Default playback speed'**
  String get defaultSpeed;

  /// No description provided for @hardwareDecoder.
  ///
  /// In en, this message translates to:
  /// **'Hardware decoding'**
  String get hardwareDecoder;

  /// No description provided for @hardwareDecoderHint.
  ///
  /// In en, this message translates to:
  /// **'Uses VideoToolbox for smoother playback and lower battery use.'**
  String get hardwareDecoderHint;

  /// No description provided for @autoReconnectLive.
  ///
  /// In en, this message translates to:
  /// **'Auto-reconnect live streams'**
  String get autoReconnectLive;

  /// No description provided for @xtreamLiveFormat.
  ///
  /// In en, this message translates to:
  /// **'Xtream Live format'**
  String get xtreamLiveFormat;

  /// No description provided for @storageSection.
  ///
  /// In en, this message translates to:
  /// **'Storage'**
  String get storageSection;

  /// No description provided for @storageConverted.
  ///
  /// In en, this message translates to:
  /// **'Converted audio'**
  String get storageConverted;

  /// No description provided for @storageImportedAudio.
  ///
  /// In en, this message translates to:
  /// **'Imported audio'**
  String get storageImportedAudio;

  /// No description provided for @storageImportedVideos.
  ///
  /// In en, this message translates to:
  /// **'Imported videos'**
  String get storageImportedVideos;

  /// No description provided for @storageCache.
  ///
  /// In en, this message translates to:
  /// **'Temporary & image cache'**
  String get storageCache;

  /// No description provided for @storageTotal.
  ///
  /// In en, this message translates to:
  /// **'Total used'**
  String get storageTotal;

  /// No description provided for @clearCache.
  ///
  /// In en, this message translates to:
  /// **'Clear cache'**
  String get clearCache;

  /// No description provided for @clearCacheHint.
  ///
  /// In en, this message translates to:
  /// **'Removes temporary files and cached images without deleting your media.'**
  String get clearCacheHint;

  /// No description provided for @cacheCleared.
  ///
  /// In en, this message translates to:
  /// **'Cache cleared'**
  String get cacheCleared;

  /// No description provided for @aboutSection.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get aboutSection;

  /// No description provided for @viewLogs.
  ///
  /// In en, this message translates to:
  /// **'View logs'**
  String get viewLogs;

  /// No description provided for @noLogsYet.
  ///
  /// In en, this message translates to:
  /// **'No logs recorded yet.'**
  String get noLogsYet;

  /// No description provided for @iosLimitations.
  ///
  /// In en, this message translates to:
  /// **'iOS Limitations'**
  String get iosLimitations;

  /// No description provided for @limitationDrm.
  ///
  /// In en, this message translates to:
  /// **'DRM-protected Apple Music songs and iCloud-only tracks cannot be played or converted by third-party apps.'**
  String get limitationDrm;

  /// No description provided for @limitationSandbox.
  ///
  /// In en, this message translates to:
  /// **'iOS prevents apps from scanning arbitrary folders. Use Photos, Music, Files import, or \"Open in MediaHub\".'**
  String get limitationSandbox;

  /// No description provided for @limitationPip.
  ///
  /// In en, this message translates to:
  /// **'Native iOS Picture-in-Picture works via AVPlayer (MP4/MOV/HLS .m3u8). Raw .ts/.mkv streams play using libmpv without PiP.'**
  String get limitationPip;

  /// No description provided for @limitationSideload.
  ///
  /// In en, this message translates to:
  /// **'With a free Apple ID, sideloaded apps expire every 7 days and must be re-signed with Sideloadly or AltStore (max 3 apps).'**
  String get limitationSideload;

  /// No description provided for @limitationIcloud.
  ///
  /// In en, this message translates to:
  /// **'iCloud-only videos in Photos must be downloaded first before playback or conversion.'**
  String get limitationIcloud;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
