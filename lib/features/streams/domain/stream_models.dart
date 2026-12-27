/// Domain models for M3U playlists and Xtream Codes IPTV accounts.
class ParsedM3uChannel {
  const ParsedM3uChannel({
    required this.name,
    required this.url,
    this.logo,
    this.groupTitle = '',
    this.tvgId,
    this.tvgName,
    this.userAgent,
    this.referrer,
    required this.sortIndex,
  });

  final String name;
  final String url;
  final String? logo;
  final String groupTitle;
  final String? tvgId;
  final String? tvgName;
  final String? userAgent;
  final String? referrer;
  final int sortIndex;
}

class ParsedM3uPlaylist {
  const ParsedM3uPlaylist({
    required this.channels,
    this.epgUrl,
  });

  final List<ParsedM3uChannel> channels;
  final String? epgUrl;
}

class XtreamAccount {
  const XtreamAccount({
    required this.id,
    required this.label,
    required this.serverUrl,
    required this.username,
    required this.password,
    this.status,
    this.expDate,
    this.maxConnections,
    this.activeConnections,
  });

  final String id;
  final String label;
  final String serverUrl;
  final String username;
  final String password;
  final String? status;
  final DateTime? expDate;
  final int? maxConnections;
  final int? activeConnections;

  /// Normalized server base URL without trailing slash.
  String get cleanServerUrl {
    var s = serverUrl.trim();
    while (s.endsWith('/')) {
      s = s.substring(0, s.length - 1);
    }
    return s;
  }

  Uri apiUri(String? action, [Map<String, String>? extra]) {
    final base = '$cleanServerUrl/player_api.php';
    return Uri.parse(base).replace(
      queryParameters: {
        'username': username,
        'password': password,
        'action': ?action,
        ...?extra,
      },
    );
  }

  String liveUrl(int streamId, {String ext = 'm3u8'}) {
    final cleanExt = ext.startsWith('.') ? ext.substring(1) : ext;
    return '$cleanServerUrl/live/$username/$password/$streamId.$cleanExt';
  }

  String movieUrl(int streamId, String ext) {
    final cleanExt = ext.isEmpty ? 'mp4' : (ext.startsWith('.') ? ext.substring(1) : ext);
    return '$cleanServerUrl/movie/$username/$password/$streamId.$cleanExt';
  }

  String seriesEpisodeUrl(String episodeId, String ext) {
    final cleanExt = ext.isEmpty ? 'mp4' : (ext.startsWith('.') ? ext.substring(1) : ext);
    return '$cleanServerUrl/series/$username/$password/$episodeId.$cleanExt';
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'label': label,
        'serverUrl': cleanServerUrl,
        'username': username,
        'password': password,
        'status': status,
        'expDate': expDate?.toIso8601String(),
        'maxConnections': maxConnections,
        'activeConnections': activeConnections,
      };

  factory XtreamAccount.fromJson(Map<String, dynamic> json) => XtreamAccount(
        id: (json['id'] ?? '').toString(),
        label: (json['label'] ?? json['serverUrl'] ?? '').toString(),
        serverUrl: (json['serverUrl'] ?? '').toString(),
        username: (json['username'] ?? '').toString(),
        password: (json['password'] ?? '').toString(),
        status: json['status'] as String?,
        expDate: json['expDate'] is String ? DateTime.tryParse(json['expDate'] as String) : null,
        maxConnections: (json['maxConnections'] as num?)?.toInt(),
        activeConnections: (json['activeConnections'] as num?)?.toInt(),
      );

  XtreamAccount copyWith({
    String? status,
    DateTime? expDate,
    int? maxConnections,
    int? activeConnections,
  }) =>
      XtreamAccount(
        id: id,
        label: label,
        serverUrl: serverUrl,
        username: username,
        password: password,
        status: status ?? this.status,
        expDate: expDate ?? this.expDate,
        maxConnections: maxConnections ?? this.maxConnections,
        activeConnections: activeConnections ?? this.activeConnections,
      );
}

class XtreamAccountInfo {
  const XtreamAccountInfo({
    required this.authenticated,
    this.status,
    this.expDate,
    this.maxConnections,
    this.activeConnections,
    this.message,
  });

  final bool authenticated;
  final String? status;
  final DateTime? expDate;
  final int? maxConnections;
  final int? activeConnections;
  final String? message;
}

class XtreamCategory {
  const XtreamCategory({required this.id, required this.name});
  final String id;
  final String name;
}

class XtreamLiveStream {
  const XtreamLiveStream({
    required this.streamId,
    required this.name,
    this.icon,
    this.categoryId,
  });

  final int streamId;
  final String name;
  final String? icon;
  final String? categoryId;
}

class XtreamVodItem {
  const XtreamVodItem({
    required this.streamId,
    required this.name,
    this.poster,
    this.categoryId,
    this.rating,
    this.containerExtension = 'mp4',
  });

  final int streamId;
  final String name;
  final String? poster;
  final String? categoryId;
  final String? rating;
  final String containerExtension;
}

class XtreamVodDetail {
  const XtreamVodDetail({
    required this.streamId,
    required this.name,
    this.poster,
    this.backdrop,
    this.plot,
    this.cast,
    this.director,
    this.genre,
    this.rating,
    this.duration,
    this.releaseDate,
    this.containerExtension = 'mp4',
  });

  final int streamId;
  final String name;
  final String? poster;
  final String? backdrop;
  final String? plot;
  final String? cast;
  final String? director;
  final String? genre;
  final String? rating;
  final String? duration;
  final String? releaseDate;
  final String containerExtension;
}

class XtreamSeriesItem {
  const XtreamSeriesItem({
    required this.seriesId,
    required this.name,
    this.cover,
    this.categoryId,
    this.rating,
  });

  final int seriesId;
  final String name;
  final String? cover;
  final String? categoryId;
  final String? rating;
}

class XtreamEpisode {
  const XtreamEpisode({
    required this.id,
    required this.episodeNum,
    required this.title,
    this.containerExtension = 'mp4',
    this.duration,
    this.plot,
    this.cover,
  });

  final String id;
  final int episodeNum;
  final String title;
  final String containerExtension;
  final String? duration;
  final String? plot;
  final String? cover;
}

class XtreamSeriesDetail {
  const XtreamSeriesDetail({
    required this.seriesId,
    required this.name,
    this.cover,
    this.plot,
    this.genre,
    this.cast,
    this.rating,
    required this.seasons,
  });

  final int seriesId;
  final String name;
  final String? cover;
  final String? plot;
  final String? genre;
  final String? cast;
  final String? rating;

  /// Map of season number string ("1", "2", ...) -> episodes.
  final Map<String, List<XtreamEpisode>> seasons;
}
