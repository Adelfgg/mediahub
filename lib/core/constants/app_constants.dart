/// App-wide constants.
abstract final class AppConstants {
  static const appName = 'MediaHub';

  // Folder names inside the app's Documents directory (visible in the Files app).
  static const convertedFolder = 'Converted';
  static const importedAudioFolder = 'Imported Audio';
  static const importedVideosFolder = 'Imported Videos';
  static const playlistsFolder = 'Playlists';

  // Folder names inside Application Support (hidden from the Files app).
  static const subtitlesFolder = 'Subtitles';
  static const artworkFolder = 'Artwork';

  // Database file name (stored in Application Support, NOT Documents).
  static const databaseName = 'mediahub';

  static const defaultUserAgent =
      'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) '
      'AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.0 Mobile/15E148 Safari/604.1';

  static const miniPlayerHeight = 64.0;

  static const videoExtensions = {
    'mp4', 'mov', 'm4v', 'mkv', 'ts', 'm2ts', 'avi', 'webm', '3gp', 'flv', 'wmv', 'mpg', 'mpeg',
  };

  static const audioExtensions = {
    'mp3', 'm4a', 'wav', 'aac', 'flac', 'opus', 'ogg', 'oga', 'aif', 'aiff', 'caf', 'alac', 'wma', 'm4b',
  };

  static const playlistExtensions = {'m3u', 'm3u8'};

  static const subtitleExtensions = {'srt', 'vtt', 'ass', 'ssa'};

  static const playbackSpeeds = <double>[0.25, 0.5, 0.75, 1.0, 1.25, 1.5, 1.75, 2.0, 2.5, 3.0];
}
