class ParsedM3uChannel {
  const ParsedM3uChannel({
    required this.name,
    required this.streamUrl,
    this.tvgId,
    this.tvgName,
    this.logoUrl,
    this.groupTitle = 'Uncategorized',
    this.userAgent,
    this.referer,
  });

  final String name;
  final String streamUrl;
  final String? tvgId;
  final String? tvgName;
  final String? logoUrl;
  final String groupTitle;
  final String? userAgent;
  final String? referer;
}

class XtreamUserInfo {
  const XtreamUserInfo({
    required this.status,
    required this.expiresAt,
    required this.activeConnections,
    required this.maxConnections,
  });

  final String status;
  final DateTime? expiresAt;
  final String activeConnections;
  final String maxConnections;
}

class XtreamCategory {
  const XtreamCategory({required this.id, required this.name});

  final String id;
  final String name;
}

class XtreamMediaEntry {
  const XtreamMediaEntry({
    required this.id,
    required this.name,
    required this.categoryId,
    this.posterUrl,
    this.containerExtension = 'mp4',
    this.rating,
    this.plot,
  });

  final String id;
  final String name;
  final String categoryId;
  final String? posterUrl;
  final String containerExtension;
  final String? rating;
  final String? plot;
}

class XtreamEpisode {
  const XtreamEpisode({
    required this.id,
    required this.title,
    required this.seasonNumber,
    required this.episodeNumber,
    required this.containerExtension,
  });

  final String id;
  final String title;
  final int seasonNumber;
  final int episodeNumber;
  final String containerExtension;
}
