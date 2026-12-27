import 'package:drift/drift.dart';

/// Last playback position per media item (local file key or stream URL).
@DataClassName('WatchProgressRow')
class WatchProgressEntries extends Table {
  TextColumn get mediaKey => text()();
  IntColumn get positionMs => integer()();
  IntColumn get durationMs => integer().withDefault(const Constant(0))();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {mediaKey};
}

/// History of URLs opened from "Open URL".
@DataClassName('UrlHistoryRow')
class UrlHistoryEntries extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get url => text().unique()();
  TextColumn get title => text().nullable()();
  TextColumn get headersJson => text().nullable()();
  DateTimeColumn get openedAt => dateTime()();
}

/// An imported M3U playlist (remote URL or local file copy).
@DataClassName('M3uPlaylistRow')
class M3uPlaylists extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  TextColumn get sourceUrl => text().nullable()();
  TextColumn get localPath => text().nullable()();
  TextColumn get userAgent => text().nullable()();
  TextColumn get epgUrl => text().nullable()();
  IntColumn get channelCount => integer().withDefault(const Constant(0))();
  DateTimeColumn get updatedAt => dateTime()();
}

/// Channels of an M3U playlist. Indexed for fast group/search queries with 10k+ rows.
@DataClassName('M3uChannelRow')
@TableIndex(name: 'idx_channels_playlist_group', columns: {#playlistId, #groupTitle})
@TableIndex(name: 'idx_channels_playlist_name', columns: {#playlistId, #name})
class M3uChannels extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get playlistId =>
      integer().references(M3uPlaylists, #id, onDelete: KeyAction.cascade)();
  TextColumn get name => text()();
  TextColumn get url => text()();
  TextColumn get logo => text().nullable()();
  TextColumn get groupTitle => text().withDefault(const Constant(''))();
  TextColumn get tvgId => text().nullable()();
  TextColumn get tvgName => text().nullable()();
  TextColumn get userAgent => text().nullable()();
  TextColumn get referrer => text().nullable()();
  IntColumn get sortIndex => integer()();
}

/// Favorite channels / streams (M3U or Xtream), keyed by URL.
@DataClassName('FavoriteChannelRow')
class FavoriteChannels extends Table {
  TextColumn get url => text()();
  TextColumn get name => text()();
  TextColumn get logo => text().nullable()();
  TextColumn get groupTitle => text().nullable()();
  TextColumn get headersJson => text().nullable()();
  BoolColumn get isLive => boolean().withDefault(const Constant(true))();
  DateTimeColumn get addedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {url};
}

/// Recently watched channels / streams.
@DataClassName('RecentChannelRow')
class RecentChannels extends Table {
  TextColumn get url => text()();
  TextColumn get name => text()();
  TextColumn get logo => text().nullable()();
  TextColumn get headersJson => text().nullable()();
  BoolColumn get isLive => boolean().withDefault(const Constant(true))();
  DateTimeColumn get watchedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {url};
}

/// Audio files owned by the app (converted or imported). Paths are relative to Documents.
@DataClassName('AudioLibraryRow')
class AudioLibraryItems extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get relativePath => text().unique()();
  TextColumn get title => text()();
  TextColumn get artist => text().nullable()();
  TextColumn get album => text().nullable()();
  IntColumn get durationMs => integer().withDefault(const Constant(0))();
  IntColumn get sizeBytes => integer().withDefault(const Constant(0))();
  TextColumn get format => text()();

  /// 'converted' | 'imported'
  TextColumn get source => text()();
  DateTimeColumn get addedAt => dateTime()();
}

/// User audio playlists.
@DataClassName('AudioPlaylistRow')
class AudioPlaylists extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  DateTimeColumn get createdAt => dateTime()();
}

/// Entries of a user playlist. [trackUri] is either `file:<relativePath>` or
/// `music:<persistentId>` for Music-library songs.
@DataClassName('AudioPlaylistEntryRow')
class AudioPlaylistEntries extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get playlistId =>
      integer().references(AudioPlaylists, #id, onDelete: KeyAction.cascade)();
  TextColumn get trackUri => text()();
  TextColumn get title => text()();
  TextColumn get artist => text().nullable()();
  IntColumn get durationMs => integer().withDefault(const Constant(0))();
  IntColumn get sortIndex => integer()();
}

/// Conversion history.
@DataClassName('ConversionRecordRow')
class ConversionRecords extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get sourceName => text()();
  TextColumn get outputRelativePath => text().nullable()();
  TextColumn get format => text()();
  IntColumn get bitrateKbps => integer().nullable()();
  IntColumn get sampleRate => integer().nullable()();

  /// 'completed' | 'failed' | 'cancelled'
  TextColumn get status => text()();
  TextColumn get errorMessage => text().nullable()();
  IntColumn get elapsedMs => integer().nullable()();
  DateTimeColumn get createdAt => dateTime()();
}
