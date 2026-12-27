// dart format width=80
// ignore_for_file: type=lint
part of 'app_database.dart';

class $WatchProgressEntriesTable extends WatchProgressEntries
    with TableInfo<$WatchProgressEntriesTable, WatchProgressRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WatchProgressEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _mediaKeyMeta = const VerificationMeta(
    'mediaKey',
  );
  @override
  late final GeneratedColumn<String> mediaKey = GeneratedColumn<String>(
    'media_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _positionMsMeta = const VerificationMeta(
    'positionMs',
  );
  @override
  late final GeneratedColumn<int> positionMs = GeneratedColumn<int>(
    'position_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _durationMsMeta = const VerificationMeta(
    'durationMs',
  );
  @override
  late final GeneratedColumn<int> durationMs = GeneratedColumn<int>(
    'duration_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    mediaKey,
    positionMs,
    durationMs,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'watch_progress_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<WatchProgressRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('media_key')) {
      context.handle(
        _mediaKeyMeta,
        mediaKey.isAcceptableOrUnknown(data['media_key']!, _mediaKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_mediaKeyMeta);
    }
    if (data.containsKey('position_ms')) {
      context.handle(
        _positionMsMeta,
        positionMs.isAcceptableOrUnknown(data['position_ms']!, _positionMsMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMsMeta);
    }
    if (data.containsKey('duration_ms')) {
      context.handle(
        _durationMsMeta,
        durationMs.isAcceptableOrUnknown(data['duration_ms']!, _durationMsMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {mediaKey};
  @override
  WatchProgressRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WatchProgressRow(
      mediaKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}media_key'],
      )!,
      positionMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position_ms'],
      )!,
      durationMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_ms'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $WatchProgressEntriesTable createAlias(String alias) {
    return $WatchProgressEntriesTable(attachedDatabase, alias);
  }
}

class WatchProgressRow extends DataClass
    implements Insertable<WatchProgressRow> {
  final String mediaKey;
  final int positionMs;
  final int durationMs;
  final DateTime updatedAt;
  const WatchProgressRow({
    required this.mediaKey,
    required this.positionMs,
    required this.durationMs,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['media_key'] = Variable<String>(mediaKey);
    map['position_ms'] = Variable<int>(positionMs);
    map['duration_ms'] = Variable<int>(durationMs);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  WatchProgressEntriesCompanion toCompanion(bool nullToAbsent) {
    return WatchProgressEntriesCompanion(
      mediaKey: Value(mediaKey),
      positionMs: Value(positionMs),
      durationMs: Value(durationMs),
      updatedAt: Value(updatedAt),
    );
  }

  factory WatchProgressRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WatchProgressRow(
      mediaKey: serializer.fromJson<String>(json['mediaKey']),
      positionMs: serializer.fromJson<int>(json['positionMs']),
      durationMs: serializer.fromJson<int>(json['durationMs']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'mediaKey': serializer.toJson<String>(mediaKey),
      'positionMs': serializer.toJson<int>(positionMs),
      'durationMs': serializer.toJson<int>(durationMs),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  WatchProgressRow copyWith({
    String? mediaKey,
    int? positionMs,
    int? durationMs,
    DateTime? updatedAt,
  }) => WatchProgressRow(
    mediaKey: mediaKey ?? this.mediaKey,
    positionMs: positionMs ?? this.positionMs,
    durationMs: durationMs ?? this.durationMs,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  WatchProgressRow copyWithCompanion(WatchProgressEntriesCompanion data) {
    return WatchProgressRow(
      mediaKey: data.mediaKey.present ? data.mediaKey.value : this.mediaKey,
      positionMs: data.positionMs.present
          ? data.positionMs.value
          : this.positionMs,
      durationMs: data.durationMs.present
          ? data.durationMs.value
          : this.durationMs,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WatchProgressRow(')
          ..write('mediaKey: $mediaKey, ')
          ..write('positionMs: $positionMs, ')
          ..write('durationMs: $durationMs, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(mediaKey, positionMs, durationMs, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WatchProgressRow &&
          other.mediaKey == this.mediaKey &&
          other.positionMs == this.positionMs &&
          other.durationMs == this.durationMs &&
          other.updatedAt == this.updatedAt);
}

class WatchProgressEntriesCompanion extends UpdateCompanion<WatchProgressRow> {
  final Value<String> mediaKey;
  final Value<int> positionMs;
  final Value<int> durationMs;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const WatchProgressEntriesCompanion({
    this.mediaKey = const Value.absent(),
    this.positionMs = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WatchProgressEntriesCompanion.insert({
    required String mediaKey,
    required int positionMs,
    this.durationMs = const Value.absent(),
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : mediaKey = Value(mediaKey),
       positionMs = Value(positionMs),
       updatedAt = Value(updatedAt);
  static Insertable<WatchProgressRow> custom({
    Expression<String>? mediaKey,
    Expression<int>? positionMs,
    Expression<int>? durationMs,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (mediaKey != null) 'media_key': mediaKey,
      if (positionMs != null) 'position_ms': positionMs,
      if (durationMs != null) 'duration_ms': durationMs,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WatchProgressEntriesCompanion copyWith({
    Value<String>? mediaKey,
    Value<int>? positionMs,
    Value<int>? durationMs,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return WatchProgressEntriesCompanion(
      mediaKey: mediaKey ?? this.mediaKey,
      positionMs: positionMs ?? this.positionMs,
      durationMs: durationMs ?? this.durationMs,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (mediaKey.present) {
      map['media_key'] = Variable<String>(mediaKey.value);
    }
    if (positionMs.present) {
      map['position_ms'] = Variable<int>(positionMs.value);
    }
    if (durationMs.present) {
      map['duration_ms'] = Variable<int>(durationMs.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WatchProgressEntriesCompanion(')
          ..write('mediaKey: $mediaKey, ')
          ..write('positionMs: $positionMs, ')
          ..write('durationMs: $durationMs, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $UrlHistoryEntriesTable extends UrlHistoryEntries
    with TableInfo<$UrlHistoryEntriesTable, UrlHistoryRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UrlHistoryEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _urlMeta = const VerificationMeta('url');
  @override
  late final GeneratedColumn<String> url = GeneratedColumn<String>(
    'url',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _headersJsonMeta = const VerificationMeta(
    'headersJson',
  );
  @override
  late final GeneratedColumn<String> headersJson = GeneratedColumn<String>(
    'headers_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _openedAtMeta = const VerificationMeta(
    'openedAt',
  );
  @override
  late final GeneratedColumn<DateTime> openedAt = GeneratedColumn<DateTime>(
    'opened_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, url, title, headersJson, openedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'url_history_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<UrlHistoryRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('url')) {
      context.handle(
        _urlMeta,
        url.isAcceptableOrUnknown(data['url']!, _urlMeta),
      );
    } else if (isInserting) {
      context.missing(_urlMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    }
    if (data.containsKey('headers_json')) {
      context.handle(
        _headersJsonMeta,
        headersJson.isAcceptableOrUnknown(
          data['headers_json']!,
          _headersJsonMeta,
        ),
      );
    }
    if (data.containsKey('opened_at')) {
      context.handle(
        _openedAtMeta,
        openedAt.isAcceptableOrUnknown(data['opened_at']!, _openedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_openedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  UrlHistoryRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UrlHistoryRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      url: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}url'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      ),
      headersJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}headers_json'],
      ),
      openedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}opened_at'],
      )!,
    );
  }

  @override
  $UrlHistoryEntriesTable createAlias(String alias) {
    return $UrlHistoryEntriesTable(attachedDatabase, alias);
  }
}

class UrlHistoryRow extends DataClass implements Insertable<UrlHistoryRow> {
  final int id;
  final String url;
  final String? title;
  final String? headersJson;
  final DateTime openedAt;
  const UrlHistoryRow({
    required this.id,
    required this.url,
    this.title,
    this.headersJson,
    required this.openedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['url'] = Variable<String>(url);
    if (!nullToAbsent || title != null) {
      map['title'] = Variable<String>(title);
    }
    if (!nullToAbsent || headersJson != null) {
      map['headers_json'] = Variable<String>(headersJson);
    }
    map['opened_at'] = Variable<DateTime>(openedAt);
    return map;
  }

  UrlHistoryEntriesCompanion toCompanion(bool nullToAbsent) {
    return UrlHistoryEntriesCompanion(
      id: Value(id),
      url: Value(url),
      title: title == null && nullToAbsent
          ? const Value.absent()
          : Value(title),
      headersJson: headersJson == null && nullToAbsent
          ? const Value.absent()
          : Value(headersJson),
      openedAt: Value(openedAt),
    );
  }

  factory UrlHistoryRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UrlHistoryRow(
      id: serializer.fromJson<int>(json['id']),
      url: serializer.fromJson<String>(json['url']),
      title: serializer.fromJson<String?>(json['title']),
      headersJson: serializer.fromJson<String?>(json['headersJson']),
      openedAt: serializer.fromJson<DateTime>(json['openedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'url': serializer.toJson<String>(url),
      'title': serializer.toJson<String?>(title),
      'headersJson': serializer.toJson<String?>(headersJson),
      'openedAt': serializer.toJson<DateTime>(openedAt),
    };
  }

  UrlHistoryRow copyWith({
    int? id,
    String? url,
    Value<String?> title = const Value.absent(),
    Value<String?> headersJson = const Value.absent(),
    DateTime? openedAt,
  }) => UrlHistoryRow(
    id: id ?? this.id,
    url: url ?? this.url,
    title: title.present ? title.value : this.title,
    headersJson: headersJson.present ? headersJson.value : this.headersJson,
    openedAt: openedAt ?? this.openedAt,
  );
  UrlHistoryRow copyWithCompanion(UrlHistoryEntriesCompanion data) {
    return UrlHistoryRow(
      id: data.id.present ? data.id.value : this.id,
      url: data.url.present ? data.url.value : this.url,
      title: data.title.present ? data.title.value : this.title,
      headersJson: data.headersJson.present
          ? data.headersJson.value
          : this.headersJson,
      openedAt: data.openedAt.present ? data.openedAt.value : this.openedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UrlHistoryRow(')
          ..write('id: $id, ')
          ..write('url: $url, ')
          ..write('title: $title, ')
          ..write('headersJson: $headersJson, ')
          ..write('openedAt: $openedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, url, title, headersJson, openedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UrlHistoryRow &&
          other.id == this.id &&
          other.url == this.url &&
          other.title == this.title &&
          other.headersJson == this.headersJson &&
          other.openedAt == this.openedAt);
}

class UrlHistoryEntriesCompanion extends UpdateCompanion<UrlHistoryRow> {
  final Value<int> id;
  final Value<String> url;
  final Value<String?> title;
  final Value<String?> headersJson;
  final Value<DateTime> openedAt;
  const UrlHistoryEntriesCompanion({
    this.id = const Value.absent(),
    this.url = const Value.absent(),
    this.title = const Value.absent(),
    this.headersJson = const Value.absent(),
    this.openedAt = const Value.absent(),
  });
  UrlHistoryEntriesCompanion.insert({
    this.id = const Value.absent(),
    required String url,
    this.title = const Value.absent(),
    this.headersJson = const Value.absent(),
    required DateTime openedAt,
  }) : url = Value(url),
       openedAt = Value(openedAt);
  static Insertable<UrlHistoryRow> custom({
    Expression<int>? id,
    Expression<String>? url,
    Expression<String>? title,
    Expression<String>? headersJson,
    Expression<DateTime>? openedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (url != null) 'url': url,
      if (title != null) 'title': title,
      if (headersJson != null) 'headers_json': headersJson,
      if (openedAt != null) 'opened_at': openedAt,
    });
  }

  UrlHistoryEntriesCompanion copyWith({
    Value<int>? id,
    Value<String>? url,
    Value<String?>? title,
    Value<String?>? headersJson,
    Value<DateTime>? openedAt,
  }) {
    return UrlHistoryEntriesCompanion(
      id: id ?? this.id,
      url: url ?? this.url,
      title: title ?? this.title,
      headersJson: headersJson ?? this.headersJson,
      openedAt: openedAt ?? this.openedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (url.present) {
      map['url'] = Variable<String>(url.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (headersJson.present) {
      map['headers_json'] = Variable<String>(headersJson.value);
    }
    if (openedAt.present) {
      map['opened_at'] = Variable<DateTime>(openedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UrlHistoryEntriesCompanion(')
          ..write('id: $id, ')
          ..write('url: $url, ')
          ..write('title: $title, ')
          ..write('headersJson: $headersJson, ')
          ..write('openedAt: $openedAt')
          ..write(')'))
        .toString();
  }
}

class $M3uPlaylistsTable extends M3uPlaylists
    with TableInfo<$M3uPlaylistsTable, M3uPlaylistRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $M3uPlaylistsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceUrlMeta = const VerificationMeta(
    'sourceUrl',
  );
  @override
  late final GeneratedColumn<String> sourceUrl = GeneratedColumn<String>(
    'source_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _localPathMeta = const VerificationMeta(
    'localPath',
  );
  @override
  late final GeneratedColumn<String> localPath = GeneratedColumn<String>(
    'local_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _userAgentMeta = const VerificationMeta(
    'userAgent',
  );
  @override
  late final GeneratedColumn<String> userAgent = GeneratedColumn<String>(
    'user_agent',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _epgUrlMeta = const VerificationMeta('epgUrl');
  @override
  late final GeneratedColumn<String> epgUrl = GeneratedColumn<String>(
    'epg_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _channelCountMeta = const VerificationMeta(
    'channelCount',
  );
  @override
  late final GeneratedColumn<int> channelCount = GeneratedColumn<int>(
    'channel_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    sourceUrl,
    localPath,
    userAgent,
    epgUrl,
    channelCount,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'm3u_playlists';
  @override
  VerificationContext validateIntegrity(
    Insertable<M3uPlaylistRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('source_url')) {
      context.handle(
        _sourceUrlMeta,
        sourceUrl.isAcceptableOrUnknown(data['source_url']!, _sourceUrlMeta),
      );
    }
    if (data.containsKey('local_path')) {
      context.handle(
        _localPathMeta,
        localPath.isAcceptableOrUnknown(data['local_path']!, _localPathMeta),
      );
    }
    if (data.containsKey('user_agent')) {
      context.handle(
        _userAgentMeta,
        userAgent.isAcceptableOrUnknown(data['user_agent']!, _userAgentMeta),
      );
    }
    if (data.containsKey('epg_url')) {
      context.handle(
        _epgUrlMeta,
        epgUrl.isAcceptableOrUnknown(data['epg_url']!, _epgUrlMeta),
      );
    }
    if (data.containsKey('channel_count')) {
      context.handle(
        _channelCountMeta,
        channelCount.isAcceptableOrUnknown(
          data['channel_count']!,
          _channelCountMeta,
        ),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  M3uPlaylistRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return M3uPlaylistRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      sourceUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_url'],
      ),
      localPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_path'],
      ),
      userAgent: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_agent'],
      ),
      epgUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}epg_url'],
      ),
      channelCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}channel_count'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $M3uPlaylistsTable createAlias(String alias) {
    return $M3uPlaylistsTable(attachedDatabase, alias);
  }
}

class M3uPlaylistRow extends DataClass implements Insertable<M3uPlaylistRow> {
  final int id;
  final String name;
  final String? sourceUrl;
  final String? localPath;
  final String? userAgent;
  final String? epgUrl;
  final int channelCount;
  final DateTime updatedAt;
  const M3uPlaylistRow({
    required this.id,
    required this.name,
    this.sourceUrl,
    this.localPath,
    this.userAgent,
    this.epgUrl,
    required this.channelCount,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || sourceUrl != null) {
      map['source_url'] = Variable<String>(sourceUrl);
    }
    if (!nullToAbsent || localPath != null) {
      map['local_path'] = Variable<String>(localPath);
    }
    if (!nullToAbsent || userAgent != null) {
      map['user_agent'] = Variable<String>(userAgent);
    }
    if (!nullToAbsent || epgUrl != null) {
      map['epg_url'] = Variable<String>(epgUrl);
    }
    map['channel_count'] = Variable<int>(channelCount);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  M3uPlaylistsCompanion toCompanion(bool nullToAbsent) {
    return M3uPlaylistsCompanion(
      id: Value(id),
      name: Value(name),
      sourceUrl: sourceUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceUrl),
      localPath: localPath == null && nullToAbsent
          ? const Value.absent()
          : Value(localPath),
      userAgent: userAgent == null && nullToAbsent
          ? const Value.absent()
          : Value(userAgent),
      epgUrl: epgUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(epgUrl),
      channelCount: Value(channelCount),
      updatedAt: Value(updatedAt),
    );
  }

  factory M3uPlaylistRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return M3uPlaylistRow(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      sourceUrl: serializer.fromJson<String?>(json['sourceUrl']),
      localPath: serializer.fromJson<String?>(json['localPath']),
      userAgent: serializer.fromJson<String?>(json['userAgent']),
      epgUrl: serializer.fromJson<String?>(json['epgUrl']),
      channelCount: serializer.fromJson<int>(json['channelCount']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'sourceUrl': serializer.toJson<String?>(sourceUrl),
      'localPath': serializer.toJson<String?>(localPath),
      'userAgent': serializer.toJson<String?>(userAgent),
      'epgUrl': serializer.toJson<String?>(epgUrl),
      'channelCount': serializer.toJson<int>(channelCount),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  M3uPlaylistRow copyWith({
    int? id,
    String? name,
    Value<String?> sourceUrl = const Value.absent(),
    Value<String?> localPath = const Value.absent(),
    Value<String?> userAgent = const Value.absent(),
    Value<String?> epgUrl = const Value.absent(),
    int? channelCount,
    DateTime? updatedAt,
  }) => M3uPlaylistRow(
    id: id ?? this.id,
    name: name ?? this.name,
    sourceUrl: sourceUrl.present ? sourceUrl.value : this.sourceUrl,
    localPath: localPath.present ? localPath.value : this.localPath,
    userAgent: userAgent.present ? userAgent.value : this.userAgent,
    epgUrl: epgUrl.present ? epgUrl.value : this.epgUrl,
    channelCount: channelCount ?? this.channelCount,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  M3uPlaylistRow copyWithCompanion(M3uPlaylistsCompanion data) {
    return M3uPlaylistRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      sourceUrl: data.sourceUrl.present ? data.sourceUrl.value : this.sourceUrl,
      localPath: data.localPath.present ? data.localPath.value : this.localPath,
      userAgent: data.userAgent.present ? data.userAgent.value : this.userAgent,
      epgUrl: data.epgUrl.present ? data.epgUrl.value : this.epgUrl,
      channelCount: data.channelCount.present
          ? data.channelCount.value
          : this.channelCount,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('M3uPlaylistRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('sourceUrl: $sourceUrl, ')
          ..write('localPath: $localPath, ')
          ..write('userAgent: $userAgent, ')
          ..write('epgUrl: $epgUrl, ')
          ..write('channelCount: $channelCount, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    sourceUrl,
    localPath,
    userAgent,
    epgUrl,
    channelCount,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is M3uPlaylistRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.sourceUrl == this.sourceUrl &&
          other.localPath == this.localPath &&
          other.userAgent == this.userAgent &&
          other.epgUrl == this.epgUrl &&
          other.channelCount == this.channelCount &&
          other.updatedAt == this.updatedAt);
}

class M3uPlaylistsCompanion extends UpdateCompanion<M3uPlaylistRow> {
  final Value<int> id;
  final Value<String> name;
  final Value<String?> sourceUrl;
  final Value<String?> localPath;
  final Value<String?> userAgent;
  final Value<String?> epgUrl;
  final Value<int> channelCount;
  final Value<DateTime> updatedAt;
  const M3uPlaylistsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.sourceUrl = const Value.absent(),
    this.localPath = const Value.absent(),
    this.userAgent = const Value.absent(),
    this.epgUrl = const Value.absent(),
    this.channelCount = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  M3uPlaylistsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.sourceUrl = const Value.absent(),
    this.localPath = const Value.absent(),
    this.userAgent = const Value.absent(),
    this.epgUrl = const Value.absent(),
    this.channelCount = const Value.absent(),
    required DateTime updatedAt,
  }) : name = Value(name),
       updatedAt = Value(updatedAt);
  static Insertable<M3uPlaylistRow> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? sourceUrl,
    Expression<String>? localPath,
    Expression<String>? userAgent,
    Expression<String>? epgUrl,
    Expression<int>? channelCount,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (sourceUrl != null) 'source_url': sourceUrl,
      if (localPath != null) 'local_path': localPath,
      if (userAgent != null) 'user_agent': userAgent,
      if (epgUrl != null) 'epg_url': epgUrl,
      if (channelCount != null) 'channel_count': channelCount,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  M3uPlaylistsCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String?>? sourceUrl,
    Value<String?>? localPath,
    Value<String?>? userAgent,
    Value<String?>? epgUrl,
    Value<int>? channelCount,
    Value<DateTime>? updatedAt,
  }) {
    return M3uPlaylistsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      sourceUrl: sourceUrl ?? this.sourceUrl,
      localPath: localPath ?? this.localPath,
      userAgent: userAgent ?? this.userAgent,
      epgUrl: epgUrl ?? this.epgUrl,
      channelCount: channelCount ?? this.channelCount,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (sourceUrl.present) {
      map['source_url'] = Variable<String>(sourceUrl.value);
    }
    if (localPath.present) {
      map['local_path'] = Variable<String>(localPath.value);
    }
    if (userAgent.present) {
      map['user_agent'] = Variable<String>(userAgent.value);
    }
    if (epgUrl.present) {
      map['epg_url'] = Variable<String>(epgUrl.value);
    }
    if (channelCount.present) {
      map['channel_count'] = Variable<int>(channelCount.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('M3uPlaylistsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('sourceUrl: $sourceUrl, ')
          ..write('localPath: $localPath, ')
          ..write('userAgent: $userAgent, ')
          ..write('epgUrl: $epgUrl, ')
          ..write('channelCount: $channelCount, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $M3uChannelsTable extends M3uChannels
    with TableInfo<$M3uChannelsTable, M3uChannelRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $M3uChannelsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _playlistIdMeta = const VerificationMeta(
    'playlistId',
  );
  @override
  late final GeneratedColumn<int> playlistId = GeneratedColumn<int>(
    'playlist_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES m3u_playlists (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _urlMeta = const VerificationMeta('url');
  @override
  late final GeneratedColumn<String> url = GeneratedColumn<String>(
    'url',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _logoMeta = const VerificationMeta('logo');
  @override
  late final GeneratedColumn<String> logo = GeneratedColumn<String>(
    'logo',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _groupTitleMeta = const VerificationMeta(
    'groupTitle',
  );
  @override
  late final GeneratedColumn<String> groupTitle = GeneratedColumn<String>(
    'group_title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _tvgIdMeta = const VerificationMeta('tvgId');
  @override
  late final GeneratedColumn<String> tvgId = GeneratedColumn<String>(
    'tvg_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _tvgNameMeta = const VerificationMeta(
    'tvgName',
  );
  @override
  late final GeneratedColumn<String> tvgName = GeneratedColumn<String>(
    'tvg_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _userAgentMeta = const VerificationMeta(
    'userAgent',
  );
  @override
  late final GeneratedColumn<String> userAgent = GeneratedColumn<String>(
    'user_agent',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _referrerMeta = const VerificationMeta(
    'referrer',
  );
  @override
  late final GeneratedColumn<String> referrer = GeneratedColumn<String>(
    'referrer',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sortIndexMeta = const VerificationMeta(
    'sortIndex',
  );
  @override
  late final GeneratedColumn<int> sortIndex = GeneratedColumn<int>(
    'sort_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    playlistId,
    name,
    url,
    logo,
    groupTitle,
    tvgId,
    tvgName,
    userAgent,
    referrer,
    sortIndex,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'm3u_channels';
  @override
  VerificationContext validateIntegrity(
    Insertable<M3uChannelRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('playlist_id')) {
      context.handle(
        _playlistIdMeta,
        playlistId.isAcceptableOrUnknown(data['playlist_id']!, _playlistIdMeta),
      );
    } else if (isInserting) {
      context.missing(_playlistIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('url')) {
      context.handle(
        _urlMeta,
        url.isAcceptableOrUnknown(data['url']!, _urlMeta),
      );
    } else if (isInserting) {
      context.missing(_urlMeta);
    }
    if (data.containsKey('logo')) {
      context.handle(
        _logoMeta,
        logo.isAcceptableOrUnknown(data['logo']!, _logoMeta),
      );
    }
    if (data.containsKey('group_title')) {
      context.handle(
        _groupTitleMeta,
        groupTitle.isAcceptableOrUnknown(data['group_title']!, _groupTitleMeta),
      );
    }
    if (data.containsKey('tvg_id')) {
      context.handle(
        _tvgIdMeta,
        tvgId.isAcceptableOrUnknown(data['tvg_id']!, _tvgIdMeta),
      );
    }
    if (data.containsKey('tvg_name')) {
      context.handle(
        _tvgNameMeta,
        tvgName.isAcceptableOrUnknown(data['tvg_name']!, _tvgNameMeta),
      );
    }
    if (data.containsKey('user_agent')) {
      context.handle(
        _userAgentMeta,
        userAgent.isAcceptableOrUnknown(data['user_agent']!, _userAgentMeta),
      );
    }
    if (data.containsKey('referrer')) {
      context.handle(
        _referrerMeta,
        referrer.isAcceptableOrUnknown(data['referrer']!, _referrerMeta),
      );
    }
    if (data.containsKey('sort_index')) {
      context.handle(
        _sortIndexMeta,
        sortIndex.isAcceptableOrUnknown(data['sort_index']!, _sortIndexMeta),
      );
    } else if (isInserting) {
      context.missing(_sortIndexMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  M3uChannelRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return M3uChannelRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      playlistId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}playlist_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      url: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}url'],
      )!,
      logo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}logo'],
      ),
      groupTitle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}group_title'],
      )!,
      tvgId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tvg_id'],
      ),
      tvgName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tvg_name'],
      ),
      userAgent: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_agent'],
      ),
      referrer: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}referrer'],
      ),
      sortIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_index'],
      )!,
    );
  }

  @override
  $M3uChannelsTable createAlias(String alias) {
    return $M3uChannelsTable(attachedDatabase, alias);
  }
}

class M3uChannelRow extends DataClass implements Insertable<M3uChannelRow> {
  final int id;
  final int playlistId;
  final String name;
  final String url;
  final String? logo;
  final String groupTitle;
  final String? tvgId;
  final String? tvgName;
  final String? userAgent;
  final String? referrer;
  final int sortIndex;
  const M3uChannelRow({
    required this.id,
    required this.playlistId,
    required this.name,
    required this.url,
    this.logo,
    required this.groupTitle,
    this.tvgId,
    this.tvgName,
    this.userAgent,
    this.referrer,
    required this.sortIndex,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['playlist_id'] = Variable<int>(playlistId);
    map['name'] = Variable<String>(name);
    map['url'] = Variable<String>(url);
    if (!nullToAbsent || logo != null) {
      map['logo'] = Variable<String>(logo);
    }
    map['group_title'] = Variable<String>(groupTitle);
    if (!nullToAbsent || tvgId != null) {
      map['tvg_id'] = Variable<String>(tvgId);
    }
    if (!nullToAbsent || tvgName != null) {
      map['tvg_name'] = Variable<String>(tvgName);
    }
    if (!nullToAbsent || userAgent != null) {
      map['user_agent'] = Variable<String>(userAgent);
    }
    if (!nullToAbsent || referrer != null) {
      map['referrer'] = Variable<String>(referrer);
    }
    map['sort_index'] = Variable<int>(sortIndex);
    return map;
  }

  M3uChannelsCompanion toCompanion(bool nullToAbsent) {
    return M3uChannelsCompanion(
      id: Value(id),
      playlistId: Value(playlistId),
      name: Value(name),
      url: Value(url),
      logo: logo == null && nullToAbsent ? const Value.absent() : Value(logo),
      groupTitle: Value(groupTitle),
      tvgId: tvgId == null && nullToAbsent
          ? const Value.absent()
          : Value(tvgId),
      tvgName: tvgName == null && nullToAbsent
          ? const Value.absent()
          : Value(tvgName),
      userAgent: userAgent == null && nullToAbsent
          ? const Value.absent()
          : Value(userAgent),
      referrer: referrer == null && nullToAbsent
          ? const Value.absent()
          : Value(referrer),
      sortIndex: Value(sortIndex),
    );
  }

  factory M3uChannelRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return M3uChannelRow(
      id: serializer.fromJson<int>(json['id']),
      playlistId: serializer.fromJson<int>(json['playlistId']),
      name: serializer.fromJson<String>(json['name']),
      url: serializer.fromJson<String>(json['url']),
      logo: serializer.fromJson<String?>(json['logo']),
      groupTitle: serializer.fromJson<String>(json['groupTitle']),
      tvgId: serializer.fromJson<String?>(json['tvgId']),
      tvgName: serializer.fromJson<String?>(json['tvgName']),
      userAgent: serializer.fromJson<String?>(json['userAgent']),
      referrer: serializer.fromJson<String?>(json['referrer']),
      sortIndex: serializer.fromJson<int>(json['sortIndex']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'playlistId': serializer.toJson<int>(playlistId),
      'name': serializer.toJson<String>(name),
      'url': serializer.toJson<String>(url),
      'logo': serializer.toJson<String?>(logo),
      'groupTitle': serializer.toJson<String>(groupTitle),
      'tvgId': serializer.toJson<String?>(tvgId),
      'tvgName': serializer.toJson<String?>(tvgName),
      'userAgent': serializer.toJson<String?>(userAgent),
      'referrer': serializer.toJson<String?>(referrer),
      'sortIndex': serializer.toJson<int>(sortIndex),
    };
  }

  M3uChannelRow copyWith({
    int? id,
    int? playlistId,
    String? name,
    String? url,
    Value<String?> logo = const Value.absent(),
    String? groupTitle,
    Value<String?> tvgId = const Value.absent(),
    Value<String?> tvgName = const Value.absent(),
    Value<String?> userAgent = const Value.absent(),
    Value<String?> referrer = const Value.absent(),
    int? sortIndex,
  }) => M3uChannelRow(
    id: id ?? this.id,
    playlistId: playlistId ?? this.playlistId,
    name: name ?? this.name,
    url: url ?? this.url,
    logo: logo.present ? logo.value : this.logo,
    groupTitle: groupTitle ?? this.groupTitle,
    tvgId: tvgId.present ? tvgId.value : this.tvgId,
    tvgName: tvgName.present ? tvgName.value : this.tvgName,
    userAgent: userAgent.present ? userAgent.value : this.userAgent,
    referrer: referrer.present ? referrer.value : this.referrer,
    sortIndex: sortIndex ?? this.sortIndex,
  );
  M3uChannelRow copyWithCompanion(M3uChannelsCompanion data) {
    return M3uChannelRow(
      id: data.id.present ? data.id.value : this.id,
      playlistId: data.playlistId.present
          ? data.playlistId.value
          : this.playlistId,
      name: data.name.present ? data.name.value : this.name,
      url: data.url.present ? data.url.value : this.url,
      logo: data.logo.present ? data.logo.value : this.logo,
      groupTitle: data.groupTitle.present
          ? data.groupTitle.value
          : this.groupTitle,
      tvgId: data.tvgId.present ? data.tvgId.value : this.tvgId,
      tvgName: data.tvgName.present ? data.tvgName.value : this.tvgName,
      userAgent: data.userAgent.present ? data.userAgent.value : this.userAgent,
      referrer: data.referrer.present ? data.referrer.value : this.referrer,
      sortIndex: data.sortIndex.present ? data.sortIndex.value : this.sortIndex,
    );
  }

  @override
  String toString() {
    return (StringBuffer('M3uChannelRow(')
          ..write('id: $id, ')
          ..write('playlistId: $playlistId, ')
          ..write('name: $name, ')
          ..write('url: $url, ')
          ..write('logo: $logo, ')
          ..write('groupTitle: $groupTitle, ')
          ..write('tvgId: $tvgId, ')
          ..write('tvgName: $tvgName, ')
          ..write('userAgent: $userAgent, ')
          ..write('referrer: $referrer, ')
          ..write('sortIndex: $sortIndex')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    playlistId,
    name,
    url,
    logo,
    groupTitle,
    tvgId,
    tvgName,
    userAgent,
    referrer,
    sortIndex,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is M3uChannelRow &&
          other.id == this.id &&
          other.playlistId == this.playlistId &&
          other.name == this.name &&
          other.url == this.url &&
          other.logo == this.logo &&
          other.groupTitle == this.groupTitle &&
          other.tvgId == this.tvgId &&
          other.tvgName == this.tvgName &&
          other.userAgent == this.userAgent &&
          other.referrer == this.referrer &&
          other.sortIndex == this.sortIndex);
}

class M3uChannelsCompanion extends UpdateCompanion<M3uChannelRow> {
  final Value<int> id;
  final Value<int> playlistId;
  final Value<String> name;
  final Value<String> url;
  final Value<String?> logo;
  final Value<String> groupTitle;
  final Value<String?> tvgId;
  final Value<String?> tvgName;
  final Value<String?> userAgent;
  final Value<String?> referrer;
  final Value<int> sortIndex;
  const M3uChannelsCompanion({
    this.id = const Value.absent(),
    this.playlistId = const Value.absent(),
    this.name = const Value.absent(),
    this.url = const Value.absent(),
    this.logo = const Value.absent(),
    this.groupTitle = const Value.absent(),
    this.tvgId = const Value.absent(),
    this.tvgName = const Value.absent(),
    this.userAgent = const Value.absent(),
    this.referrer = const Value.absent(),
    this.sortIndex = const Value.absent(),
  });
  M3uChannelsCompanion.insert({
    this.id = const Value.absent(),
    required int playlistId,
    required String name,
    required String url,
    this.logo = const Value.absent(),
    this.groupTitle = const Value.absent(),
    this.tvgId = const Value.absent(),
    this.tvgName = const Value.absent(),
    this.userAgent = const Value.absent(),
    this.referrer = const Value.absent(),
    required int sortIndex,
  }) : playlistId = Value(playlistId),
       name = Value(name),
       url = Value(url),
       sortIndex = Value(sortIndex);
  static Insertable<M3uChannelRow> custom({
    Expression<int>? id,
    Expression<int>? playlistId,
    Expression<String>? name,
    Expression<String>? url,
    Expression<String>? logo,
    Expression<String>? groupTitle,
    Expression<String>? tvgId,
    Expression<String>? tvgName,
    Expression<String>? userAgent,
    Expression<String>? referrer,
    Expression<int>? sortIndex,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (playlistId != null) 'playlist_id': playlistId,
      if (name != null) 'name': name,
      if (url != null) 'url': url,
      if (logo != null) 'logo': logo,
      if (groupTitle != null) 'group_title': groupTitle,
      if (tvgId != null) 'tvg_id': tvgId,
      if (tvgName != null) 'tvg_name': tvgName,
      if (userAgent != null) 'user_agent': userAgent,
      if (referrer != null) 'referrer': referrer,
      if (sortIndex != null) 'sort_index': sortIndex,
    });
  }

  M3uChannelsCompanion copyWith({
    Value<int>? id,
    Value<int>? playlistId,
    Value<String>? name,
    Value<String>? url,
    Value<String?>? logo,
    Value<String>? groupTitle,
    Value<String?>? tvgId,
    Value<String?>? tvgName,
    Value<String?>? userAgent,
    Value<String?>? referrer,
    Value<int>? sortIndex,
  }) {
    return M3uChannelsCompanion(
      id: id ?? this.id,
      playlistId: playlistId ?? this.playlistId,
      name: name ?? this.name,
      url: url ?? this.url,
      logo: logo ?? this.logo,
      groupTitle: groupTitle ?? this.groupTitle,
      tvgId: tvgId ?? this.tvgId,
      tvgName: tvgName ?? this.tvgName,
      userAgent: userAgent ?? this.userAgent,
      referrer: referrer ?? this.referrer,
      sortIndex: sortIndex ?? this.sortIndex,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (playlistId.present) {
      map['playlist_id'] = Variable<int>(playlistId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (url.present) {
      map['url'] = Variable<String>(url.value);
    }
    if (logo.present) {
      map['logo'] = Variable<String>(logo.value);
    }
    if (groupTitle.present) {
      map['group_title'] = Variable<String>(groupTitle.value);
    }
    if (tvgId.present) {
      map['tvg_id'] = Variable<String>(tvgId.value);
    }
    if (tvgName.present) {
      map['tvg_name'] = Variable<String>(tvgName.value);
    }
    if (userAgent.present) {
      map['user_agent'] = Variable<String>(userAgent.value);
    }
    if (referrer.present) {
      map['referrer'] = Variable<String>(referrer.value);
    }
    if (sortIndex.present) {
      map['sort_index'] = Variable<int>(sortIndex.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('M3uChannelsCompanion(')
          ..write('id: $id, ')
          ..write('playlistId: $playlistId, ')
          ..write('name: $name, ')
          ..write('url: $url, ')
          ..write('logo: $logo, ')
          ..write('groupTitle: $groupTitle, ')
          ..write('tvgId: $tvgId, ')
          ..write('tvgName: $tvgName, ')
          ..write('userAgent: $userAgent, ')
          ..write('referrer: $referrer, ')
          ..write('sortIndex: $sortIndex')
          ..write(')'))
        .toString();
  }
}

class $FavoriteChannelsTable extends FavoriteChannels
    with TableInfo<$FavoriteChannelsTable, FavoriteChannelRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FavoriteChannelsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _urlMeta = const VerificationMeta('url');
  @override
  late final GeneratedColumn<String> url = GeneratedColumn<String>(
    'url',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _logoMeta = const VerificationMeta('logo');
  @override
  late final GeneratedColumn<String> logo = GeneratedColumn<String>(
    'logo',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _groupTitleMeta = const VerificationMeta(
    'groupTitle',
  );
  @override
  late final GeneratedColumn<String> groupTitle = GeneratedColumn<String>(
    'group_title',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _headersJsonMeta = const VerificationMeta(
    'headersJson',
  );
  @override
  late final GeneratedColumn<String> headersJson = GeneratedColumn<String>(
    'headers_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isLiveMeta = const VerificationMeta('isLive');
  @override
  late final GeneratedColumn<bool> isLive = GeneratedColumn<bool>(
    'is_live',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_live" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _addedAtMeta = const VerificationMeta(
    'addedAt',
  );
  @override
  late final GeneratedColumn<DateTime> addedAt = GeneratedColumn<DateTime>(
    'added_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    url,
    name,
    logo,
    groupTitle,
    headersJson,
    isLive,
    addedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'favorite_channels';
  @override
  VerificationContext validateIntegrity(
    Insertable<FavoriteChannelRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('url')) {
      context.handle(
        _urlMeta,
        url.isAcceptableOrUnknown(data['url']!, _urlMeta),
      );
    } else if (isInserting) {
      context.missing(_urlMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('logo')) {
      context.handle(
        _logoMeta,
        logo.isAcceptableOrUnknown(data['logo']!, _logoMeta),
      );
    }
    if (data.containsKey('group_title')) {
      context.handle(
        _groupTitleMeta,
        groupTitle.isAcceptableOrUnknown(data['group_title']!, _groupTitleMeta),
      );
    }
    if (data.containsKey('headers_json')) {
      context.handle(
        _headersJsonMeta,
        headersJson.isAcceptableOrUnknown(
          data['headers_json']!,
          _headersJsonMeta,
        ),
      );
    }
    if (data.containsKey('is_live')) {
      context.handle(
        _isLiveMeta,
        isLive.isAcceptableOrUnknown(data['is_live']!, _isLiveMeta),
      );
    }
    if (data.containsKey('added_at')) {
      context.handle(
        _addedAtMeta,
        addedAt.isAcceptableOrUnknown(data['added_at']!, _addedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_addedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {url};
  @override
  FavoriteChannelRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FavoriteChannelRow(
      url: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}url'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      logo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}logo'],
      ),
      groupTitle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}group_title'],
      ),
      headersJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}headers_json'],
      ),
      isLive: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_live'],
      )!,
      addedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}added_at'],
      )!,
    );
  }

  @override
  $FavoriteChannelsTable createAlias(String alias) {
    return $FavoriteChannelsTable(attachedDatabase, alias);
  }
}

class FavoriteChannelRow extends DataClass
    implements Insertable<FavoriteChannelRow> {
  final String url;
  final String name;
  final String? logo;
  final String? groupTitle;
  final String? headersJson;
  final bool isLive;
  final DateTime addedAt;
  const FavoriteChannelRow({
    required this.url,
    required this.name,
    this.logo,
    this.groupTitle,
    this.headersJson,
    required this.isLive,
    required this.addedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['url'] = Variable<String>(url);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || logo != null) {
      map['logo'] = Variable<String>(logo);
    }
    if (!nullToAbsent || groupTitle != null) {
      map['group_title'] = Variable<String>(groupTitle);
    }
    if (!nullToAbsent || headersJson != null) {
      map['headers_json'] = Variable<String>(headersJson);
    }
    map['is_live'] = Variable<bool>(isLive);
    map['added_at'] = Variable<DateTime>(addedAt);
    return map;
  }

  FavoriteChannelsCompanion toCompanion(bool nullToAbsent) {
    return FavoriteChannelsCompanion(
      url: Value(url),
      name: Value(name),
      logo: logo == null && nullToAbsent ? const Value.absent() : Value(logo),
      groupTitle: groupTitle == null && nullToAbsent
          ? const Value.absent()
          : Value(groupTitle),
      headersJson: headersJson == null && nullToAbsent
          ? const Value.absent()
          : Value(headersJson),
      isLive: Value(isLive),
      addedAt: Value(addedAt),
    );
  }

  factory FavoriteChannelRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FavoriteChannelRow(
      url: serializer.fromJson<String>(json['url']),
      name: serializer.fromJson<String>(json['name']),
      logo: serializer.fromJson<String?>(json['logo']),
      groupTitle: serializer.fromJson<String?>(json['groupTitle']),
      headersJson: serializer.fromJson<String?>(json['headersJson']),
      isLive: serializer.fromJson<bool>(json['isLive']),
      addedAt: serializer.fromJson<DateTime>(json['addedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'url': serializer.toJson<String>(url),
      'name': serializer.toJson<String>(name),
      'logo': serializer.toJson<String?>(logo),
      'groupTitle': serializer.toJson<String?>(groupTitle),
      'headersJson': serializer.toJson<String?>(headersJson),
      'isLive': serializer.toJson<bool>(isLive),
      'addedAt': serializer.toJson<DateTime>(addedAt),
    };
  }

  FavoriteChannelRow copyWith({
    String? url,
    String? name,
    Value<String?> logo = const Value.absent(),
    Value<String?> groupTitle = const Value.absent(),
    Value<String?> headersJson = const Value.absent(),
    bool? isLive,
    DateTime? addedAt,
  }) => FavoriteChannelRow(
    url: url ?? this.url,
    name: name ?? this.name,
    logo: logo.present ? logo.value : this.logo,
    groupTitle: groupTitle.present ? groupTitle.value : this.groupTitle,
    headersJson: headersJson.present ? headersJson.value : this.headersJson,
    isLive: isLive ?? this.isLive,
    addedAt: addedAt ?? this.addedAt,
  );
  FavoriteChannelRow copyWithCompanion(FavoriteChannelsCompanion data) {
    return FavoriteChannelRow(
      url: data.url.present ? data.url.value : this.url,
      name: data.name.present ? data.name.value : this.name,
      logo: data.logo.present ? data.logo.value : this.logo,
      groupTitle: data.groupTitle.present
          ? data.groupTitle.value
          : this.groupTitle,
      headersJson: data.headersJson.present
          ? data.headersJson.value
          : this.headersJson,
      isLive: data.isLive.present ? data.isLive.value : this.isLive,
      addedAt: data.addedAt.present ? data.addedAt.value : this.addedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FavoriteChannelRow(')
          ..write('url: $url, ')
          ..write('name: $name, ')
          ..write('logo: $logo, ')
          ..write('groupTitle: $groupTitle, ')
          ..write('headersJson: $headersJson, ')
          ..write('isLive: $isLive, ')
          ..write('addedAt: $addedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(url, name, logo, groupTitle, headersJson, isLive, addedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FavoriteChannelRow &&
          other.url == this.url &&
          other.name == this.name &&
          other.logo == this.logo &&
          other.groupTitle == this.groupTitle &&
          other.headersJson == this.headersJson &&
          other.isLive == this.isLive &&
          other.addedAt == this.addedAt);
}

class FavoriteChannelsCompanion extends UpdateCompanion<FavoriteChannelRow> {
  final Value<String> url;
  final Value<String> name;
  final Value<String?> logo;
  final Value<String?> groupTitle;
  final Value<String?> headersJson;
  final Value<bool> isLive;
  final Value<DateTime> addedAt;
  final Value<int> rowid;
  const FavoriteChannelsCompanion({
    this.url = const Value.absent(),
    this.name = const Value.absent(),
    this.logo = const Value.absent(),
    this.groupTitle = const Value.absent(),
    this.headersJson = const Value.absent(),
    this.isLive = const Value.absent(),
    this.addedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FavoriteChannelsCompanion.insert({
    required String url,
    required String name,
    this.logo = const Value.absent(),
    this.groupTitle = const Value.absent(),
    this.headersJson = const Value.absent(),
    this.isLive = const Value.absent(),
    required DateTime addedAt,
    this.rowid = const Value.absent(),
  }) : url = Value(url),
       name = Value(name),
       addedAt = Value(addedAt);
  static Insertable<FavoriteChannelRow> custom({
    Expression<String>? url,
    Expression<String>? name,
    Expression<String>? logo,
    Expression<String>? groupTitle,
    Expression<String>? headersJson,
    Expression<bool>? isLive,
    Expression<DateTime>? addedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (url != null) 'url': url,
      if (name != null) 'name': name,
      if (logo != null) 'logo': logo,
      if (groupTitle != null) 'group_title': groupTitle,
      if (headersJson != null) 'headers_json': headersJson,
      if (isLive != null) 'is_live': isLive,
      if (addedAt != null) 'added_at': addedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FavoriteChannelsCompanion copyWith({
    Value<String>? url,
    Value<String>? name,
    Value<String?>? logo,
    Value<String?>? groupTitle,
    Value<String?>? headersJson,
    Value<bool>? isLive,
    Value<DateTime>? addedAt,
    Value<int>? rowid,
  }) {
    return FavoriteChannelsCompanion(
      url: url ?? this.url,
      name: name ?? this.name,
      logo: logo ?? this.logo,
      groupTitle: groupTitle ?? this.groupTitle,
      headersJson: headersJson ?? this.headersJson,
      isLive: isLive ?? this.isLive,
      addedAt: addedAt ?? this.addedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (url.present) {
      map['url'] = Variable<String>(url.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (logo.present) {
      map['logo'] = Variable<String>(logo.value);
    }
    if (groupTitle.present) {
      map['group_title'] = Variable<String>(groupTitle.value);
    }
    if (headersJson.present) {
      map['headers_json'] = Variable<String>(headersJson.value);
    }
    if (isLive.present) {
      map['is_live'] = Variable<bool>(isLive.value);
    }
    if (addedAt.present) {
      map['added_at'] = Variable<DateTime>(addedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FavoriteChannelsCompanion(')
          ..write('url: $url, ')
          ..write('name: $name, ')
          ..write('logo: $logo, ')
          ..write('groupTitle: $groupTitle, ')
          ..write('headersJson: $headersJson, ')
          ..write('isLive: $isLive, ')
          ..write('addedAt: $addedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RecentChannelsTable extends RecentChannels
    with TableInfo<$RecentChannelsTable, RecentChannelRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RecentChannelsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _urlMeta = const VerificationMeta('url');
  @override
  late final GeneratedColumn<String> url = GeneratedColumn<String>(
    'url',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _logoMeta = const VerificationMeta('logo');
  @override
  late final GeneratedColumn<String> logo = GeneratedColumn<String>(
    'logo',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _headersJsonMeta = const VerificationMeta(
    'headersJson',
  );
  @override
  late final GeneratedColumn<String> headersJson = GeneratedColumn<String>(
    'headers_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isLiveMeta = const VerificationMeta('isLive');
  @override
  late final GeneratedColumn<bool> isLive = GeneratedColumn<bool>(
    'is_live',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_live" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _watchedAtMeta = const VerificationMeta(
    'watchedAt',
  );
  @override
  late final GeneratedColumn<DateTime> watchedAt = GeneratedColumn<DateTime>(
    'watched_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    url,
    name,
    logo,
    headersJson,
    isLive,
    watchedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'recent_channels';
  @override
  VerificationContext validateIntegrity(
    Insertable<RecentChannelRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('url')) {
      context.handle(
        _urlMeta,
        url.isAcceptableOrUnknown(data['url']!, _urlMeta),
      );
    } else if (isInserting) {
      context.missing(_urlMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('logo')) {
      context.handle(
        _logoMeta,
        logo.isAcceptableOrUnknown(data['logo']!, _logoMeta),
      );
    }
    if (data.containsKey('headers_json')) {
      context.handle(
        _headersJsonMeta,
        headersJson.isAcceptableOrUnknown(
          data['headers_json']!,
          _headersJsonMeta,
        ),
      );
    }
    if (data.containsKey('is_live')) {
      context.handle(
        _isLiveMeta,
        isLive.isAcceptableOrUnknown(data['is_live']!, _isLiveMeta),
      );
    }
    if (data.containsKey('watched_at')) {
      context.handle(
        _watchedAtMeta,
        watchedAt.isAcceptableOrUnknown(data['watched_at']!, _watchedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_watchedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {url};
  @override
  RecentChannelRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RecentChannelRow(
      url: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}url'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      logo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}logo'],
      ),
      headersJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}headers_json'],
      ),
      isLive: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_live'],
      )!,
      watchedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}watched_at'],
      )!,
    );
  }

  @override
  $RecentChannelsTable createAlias(String alias) {
    return $RecentChannelsTable(attachedDatabase, alias);
  }
}

class RecentChannelRow extends DataClass
    implements Insertable<RecentChannelRow> {
  final String url;
  final String name;
  final String? logo;
  final String? headersJson;
  final bool isLive;
  final DateTime watchedAt;
  const RecentChannelRow({
    required this.url,
    required this.name,
    this.logo,
    this.headersJson,
    required this.isLive,
    required this.watchedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['url'] = Variable<String>(url);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || logo != null) {
      map['logo'] = Variable<String>(logo);
    }
    if (!nullToAbsent || headersJson != null) {
      map['headers_json'] = Variable<String>(headersJson);
    }
    map['is_live'] = Variable<bool>(isLive);
    map['watched_at'] = Variable<DateTime>(watchedAt);
    return map;
  }

  RecentChannelsCompanion toCompanion(bool nullToAbsent) {
    return RecentChannelsCompanion(
      url: Value(url),
      name: Value(name),
      logo: logo == null && nullToAbsent ? const Value.absent() : Value(logo),
      headersJson: headersJson == null && nullToAbsent
          ? const Value.absent()
          : Value(headersJson),
      isLive: Value(isLive),
      watchedAt: Value(watchedAt),
    );
  }

  factory RecentChannelRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RecentChannelRow(
      url: serializer.fromJson<String>(json['url']),
      name: serializer.fromJson<String>(json['name']),
      logo: serializer.fromJson<String?>(json['logo']),
      headersJson: serializer.fromJson<String?>(json['headersJson']),
      isLive: serializer.fromJson<bool>(json['isLive']),
      watchedAt: serializer.fromJson<DateTime>(json['watchedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'url': serializer.toJson<String>(url),
      'name': serializer.toJson<String>(name),
      'logo': serializer.toJson<String?>(logo),
      'headersJson': serializer.toJson<String?>(headersJson),
      'isLive': serializer.toJson<bool>(isLive),
      'watchedAt': serializer.toJson<DateTime>(watchedAt),
    };
  }

  RecentChannelRow copyWith({
    String? url,
    String? name,
    Value<String?> logo = const Value.absent(),
    Value<String?> headersJson = const Value.absent(),
    bool? isLive,
    DateTime? watchedAt,
  }) => RecentChannelRow(
    url: url ?? this.url,
    name: name ?? this.name,
    logo: logo.present ? logo.value : this.logo,
    headersJson: headersJson.present ? headersJson.value : this.headersJson,
    isLive: isLive ?? this.isLive,
    watchedAt: watchedAt ?? this.watchedAt,
  );
  RecentChannelRow copyWithCompanion(RecentChannelsCompanion data) {
    return RecentChannelRow(
      url: data.url.present ? data.url.value : this.url,
      name: data.name.present ? data.name.value : this.name,
      logo: data.logo.present ? data.logo.value : this.logo,
      headersJson: data.headersJson.present
          ? data.headersJson.value
          : this.headersJson,
      isLive: data.isLive.present ? data.isLive.value : this.isLive,
      watchedAt: data.watchedAt.present ? data.watchedAt.value : this.watchedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RecentChannelRow(')
          ..write('url: $url, ')
          ..write('name: $name, ')
          ..write('logo: $logo, ')
          ..write('headersJson: $headersJson, ')
          ..write('isLive: $isLive, ')
          ..write('watchedAt: $watchedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(url, name, logo, headersJson, isLive, watchedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RecentChannelRow &&
          other.url == this.url &&
          other.name == this.name &&
          other.logo == this.logo &&
          other.headersJson == this.headersJson &&
          other.isLive == this.isLive &&
          other.watchedAt == this.watchedAt);
}

class RecentChannelsCompanion extends UpdateCompanion<RecentChannelRow> {
  final Value<String> url;
  final Value<String> name;
  final Value<String?> logo;
  final Value<String?> headersJson;
  final Value<bool> isLive;
  final Value<DateTime> watchedAt;
  final Value<int> rowid;
  const RecentChannelsCompanion({
    this.url = const Value.absent(),
    this.name = const Value.absent(),
    this.logo = const Value.absent(),
    this.headersJson = const Value.absent(),
    this.isLive = const Value.absent(),
    this.watchedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RecentChannelsCompanion.insert({
    required String url,
    required String name,
    this.logo = const Value.absent(),
    this.headersJson = const Value.absent(),
    this.isLive = const Value.absent(),
    required DateTime watchedAt,
    this.rowid = const Value.absent(),
  }) : url = Value(url),
       name = Value(name),
       watchedAt = Value(watchedAt);
  static Insertable<RecentChannelRow> custom({
    Expression<String>? url,
    Expression<String>? name,
    Expression<String>? logo,
    Expression<String>? headersJson,
    Expression<bool>? isLive,
    Expression<DateTime>? watchedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (url != null) 'url': url,
      if (name != null) 'name': name,
      if (logo != null) 'logo': logo,
      if (headersJson != null) 'headers_json': headersJson,
      if (isLive != null) 'is_live': isLive,
      if (watchedAt != null) 'watched_at': watchedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RecentChannelsCompanion copyWith({
    Value<String>? url,
    Value<String>? name,
    Value<String?>? logo,
    Value<String?>? headersJson,
    Value<bool>? isLive,
    Value<DateTime>? watchedAt,
    Value<int>? rowid,
  }) {
    return RecentChannelsCompanion(
      url: url ?? this.url,
      name: name ?? this.name,
      logo: logo ?? this.logo,
      headersJson: headersJson ?? this.headersJson,
      isLive: isLive ?? this.isLive,
      watchedAt: watchedAt ?? this.watchedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (url.present) {
      map['url'] = Variable<String>(url.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (logo.present) {
      map['logo'] = Variable<String>(logo.value);
    }
    if (headersJson.present) {
      map['headers_json'] = Variable<String>(headersJson.value);
    }
    if (isLive.present) {
      map['is_live'] = Variable<bool>(isLive.value);
    }
    if (watchedAt.present) {
      map['watched_at'] = Variable<DateTime>(watchedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RecentChannelsCompanion(')
          ..write('url: $url, ')
          ..write('name: $name, ')
          ..write('logo: $logo, ')
          ..write('headersJson: $headersJson, ')
          ..write('isLive: $isLive, ')
          ..write('watchedAt: $watchedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AudioLibraryItemsTable extends AudioLibraryItems
    with TableInfo<$AudioLibraryItemsTable, AudioLibraryRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AudioLibraryItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _relativePathMeta = const VerificationMeta(
    'relativePath',
  );
  @override
  late final GeneratedColumn<String> relativePath = GeneratedColumn<String>(
    'relative_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _artistMeta = const VerificationMeta('artist');
  @override
  late final GeneratedColumn<String> artist = GeneratedColumn<String>(
    'artist',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _albumMeta = const VerificationMeta('album');
  @override
  late final GeneratedColumn<String> album = GeneratedColumn<String>(
    'album',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _durationMsMeta = const VerificationMeta(
    'durationMs',
  );
  @override
  late final GeneratedColumn<int> durationMs = GeneratedColumn<int>(
    'duration_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _sizeBytesMeta = const VerificationMeta(
    'sizeBytes',
  );
  @override
  late final GeneratedColumn<int> sizeBytes = GeneratedColumn<int>(
    'size_bytes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _formatMeta = const VerificationMeta('format');
  @override
  late final GeneratedColumn<String> format = GeneratedColumn<String>(
    'format',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _addedAtMeta = const VerificationMeta(
    'addedAt',
  );
  @override
  late final GeneratedColumn<DateTime> addedAt = GeneratedColumn<DateTime>(
    'added_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    relativePath,
    title,
    artist,
    album,
    durationMs,
    sizeBytes,
    format,
    source,
    addedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'audio_library_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<AudioLibraryRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('relative_path')) {
      context.handle(
        _relativePathMeta,
        relativePath.isAcceptableOrUnknown(
          data['relative_path']!,
          _relativePathMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_relativePathMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('artist')) {
      context.handle(
        _artistMeta,
        artist.isAcceptableOrUnknown(data['artist']!, _artistMeta),
      );
    }
    if (data.containsKey('album')) {
      context.handle(
        _albumMeta,
        album.isAcceptableOrUnknown(data['album']!, _albumMeta),
      );
    }
    if (data.containsKey('duration_ms')) {
      context.handle(
        _durationMsMeta,
        durationMs.isAcceptableOrUnknown(data['duration_ms']!, _durationMsMeta),
      );
    }
    if (data.containsKey('size_bytes')) {
      context.handle(
        _sizeBytesMeta,
        sizeBytes.isAcceptableOrUnknown(data['size_bytes']!, _sizeBytesMeta),
      );
    }
    if (data.containsKey('format')) {
      context.handle(
        _formatMeta,
        format.isAcceptableOrUnknown(data['format']!, _formatMeta),
      );
    } else if (isInserting) {
      context.missing(_formatMeta);
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceMeta);
    }
    if (data.containsKey('added_at')) {
      context.handle(
        _addedAtMeta,
        addedAt.isAcceptableOrUnknown(data['added_at']!, _addedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_addedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AudioLibraryRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AudioLibraryRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      relativePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}relative_path'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      artist: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}artist'],
      ),
      album: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}album'],
      ),
      durationMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_ms'],
      )!,
      sizeBytes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}size_bytes'],
      )!,
      format: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}format'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      addedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}added_at'],
      )!,
    );
  }

  @override
  $AudioLibraryItemsTable createAlias(String alias) {
    return $AudioLibraryItemsTable(attachedDatabase, alias);
  }
}

class AudioLibraryRow extends DataClass implements Insertable<AudioLibraryRow> {
  final int id;
  final String relativePath;
  final String title;
  final String? artist;
  final String? album;
  final int durationMs;
  final int sizeBytes;
  final String format;

  /// 'converted' | 'imported'
  final String source;
  final DateTime addedAt;
  const AudioLibraryRow({
    required this.id,
    required this.relativePath,
    required this.title,
    this.artist,
    this.album,
    required this.durationMs,
    required this.sizeBytes,
    required this.format,
    required this.source,
    required this.addedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['relative_path'] = Variable<String>(relativePath);
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || artist != null) {
      map['artist'] = Variable<String>(artist);
    }
    if (!nullToAbsent || album != null) {
      map['album'] = Variable<String>(album);
    }
    map['duration_ms'] = Variable<int>(durationMs);
    map['size_bytes'] = Variable<int>(sizeBytes);
    map['format'] = Variable<String>(format);
    map['source'] = Variable<String>(source);
    map['added_at'] = Variable<DateTime>(addedAt);
    return map;
  }

  AudioLibraryItemsCompanion toCompanion(bool nullToAbsent) {
    return AudioLibraryItemsCompanion(
      id: Value(id),
      relativePath: Value(relativePath),
      title: Value(title),
      artist: artist == null && nullToAbsent
          ? const Value.absent()
          : Value(artist),
      album: album == null && nullToAbsent
          ? const Value.absent()
          : Value(album),
      durationMs: Value(durationMs),
      sizeBytes: Value(sizeBytes),
      format: Value(format),
      source: Value(source),
      addedAt: Value(addedAt),
    );
  }

  factory AudioLibraryRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AudioLibraryRow(
      id: serializer.fromJson<int>(json['id']),
      relativePath: serializer.fromJson<String>(json['relativePath']),
      title: serializer.fromJson<String>(json['title']),
      artist: serializer.fromJson<String?>(json['artist']),
      album: serializer.fromJson<String?>(json['album']),
      durationMs: serializer.fromJson<int>(json['durationMs']),
      sizeBytes: serializer.fromJson<int>(json['sizeBytes']),
      format: serializer.fromJson<String>(json['format']),
      source: serializer.fromJson<String>(json['source']),
      addedAt: serializer.fromJson<DateTime>(json['addedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'relativePath': serializer.toJson<String>(relativePath),
      'title': serializer.toJson<String>(title),
      'artist': serializer.toJson<String?>(artist),
      'album': serializer.toJson<String?>(album),
      'durationMs': serializer.toJson<int>(durationMs),
      'sizeBytes': serializer.toJson<int>(sizeBytes),
      'format': serializer.toJson<String>(format),
      'source': serializer.toJson<String>(source),
      'addedAt': serializer.toJson<DateTime>(addedAt),
    };
  }

  AudioLibraryRow copyWith({
    int? id,
    String? relativePath,
    String? title,
    Value<String?> artist = const Value.absent(),
    Value<String?> album = const Value.absent(),
    int? durationMs,
    int? sizeBytes,
    String? format,
    String? source,
    DateTime? addedAt,
  }) => AudioLibraryRow(
    id: id ?? this.id,
    relativePath: relativePath ?? this.relativePath,
    title: title ?? this.title,
    artist: artist.present ? artist.value : this.artist,
    album: album.present ? album.value : this.album,
    durationMs: durationMs ?? this.durationMs,
    sizeBytes: sizeBytes ?? this.sizeBytes,
    format: format ?? this.format,
    source: source ?? this.source,
    addedAt: addedAt ?? this.addedAt,
  );
  AudioLibraryRow copyWithCompanion(AudioLibraryItemsCompanion data) {
    return AudioLibraryRow(
      id: data.id.present ? data.id.value : this.id,
      relativePath: data.relativePath.present
          ? data.relativePath.value
          : this.relativePath,
      title: data.title.present ? data.title.value : this.title,
      artist: data.artist.present ? data.artist.value : this.artist,
      album: data.album.present ? data.album.value : this.album,
      durationMs: data.durationMs.present
          ? data.durationMs.value
          : this.durationMs,
      sizeBytes: data.sizeBytes.present ? data.sizeBytes.value : this.sizeBytes,
      format: data.format.present ? data.format.value : this.format,
      source: data.source.present ? data.source.value : this.source,
      addedAt: data.addedAt.present ? data.addedAt.value : this.addedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AudioLibraryRow(')
          ..write('id: $id, ')
          ..write('relativePath: $relativePath, ')
          ..write('title: $title, ')
          ..write('artist: $artist, ')
          ..write('album: $album, ')
          ..write('durationMs: $durationMs, ')
          ..write('sizeBytes: $sizeBytes, ')
          ..write('format: $format, ')
          ..write('source: $source, ')
          ..write('addedAt: $addedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    relativePath,
    title,
    artist,
    album,
    durationMs,
    sizeBytes,
    format,
    source,
    addedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AudioLibraryRow &&
          other.id == this.id &&
          other.relativePath == this.relativePath &&
          other.title == this.title &&
          other.artist == this.artist &&
          other.album == this.album &&
          other.durationMs == this.durationMs &&
          other.sizeBytes == this.sizeBytes &&
          other.format == this.format &&
          other.source == this.source &&
          other.addedAt == this.addedAt);
}

class AudioLibraryItemsCompanion extends UpdateCompanion<AudioLibraryRow> {
  final Value<int> id;
  final Value<String> relativePath;
  final Value<String> title;
  final Value<String?> artist;
  final Value<String?> album;
  final Value<int> durationMs;
  final Value<int> sizeBytes;
  final Value<String> format;
  final Value<String> source;
  final Value<DateTime> addedAt;
  const AudioLibraryItemsCompanion({
    this.id = const Value.absent(),
    this.relativePath = const Value.absent(),
    this.title = const Value.absent(),
    this.artist = const Value.absent(),
    this.album = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.sizeBytes = const Value.absent(),
    this.format = const Value.absent(),
    this.source = const Value.absent(),
    this.addedAt = const Value.absent(),
  });
  AudioLibraryItemsCompanion.insert({
    this.id = const Value.absent(),
    required String relativePath,
    required String title,
    this.artist = const Value.absent(),
    this.album = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.sizeBytes = const Value.absent(),
    required String format,
    required String source,
    required DateTime addedAt,
  }) : relativePath = Value(relativePath),
       title = Value(title),
       format = Value(format),
       source = Value(source),
       addedAt = Value(addedAt);
  static Insertable<AudioLibraryRow> custom({
    Expression<int>? id,
    Expression<String>? relativePath,
    Expression<String>? title,
    Expression<String>? artist,
    Expression<String>? album,
    Expression<int>? durationMs,
    Expression<int>? sizeBytes,
    Expression<String>? format,
    Expression<String>? source,
    Expression<DateTime>? addedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (relativePath != null) 'relative_path': relativePath,
      if (title != null) 'title': title,
      if (artist != null) 'artist': artist,
      if (album != null) 'album': album,
      if (durationMs != null) 'duration_ms': durationMs,
      if (sizeBytes != null) 'size_bytes': sizeBytes,
      if (format != null) 'format': format,
      if (source != null) 'source': source,
      if (addedAt != null) 'added_at': addedAt,
    });
  }

  AudioLibraryItemsCompanion copyWith({
    Value<int>? id,
    Value<String>? relativePath,
    Value<String>? title,
    Value<String?>? artist,
    Value<String?>? album,
    Value<int>? durationMs,
    Value<int>? sizeBytes,
    Value<String>? format,
    Value<String>? source,
    Value<DateTime>? addedAt,
  }) {
    return AudioLibraryItemsCompanion(
      id: id ?? this.id,
      relativePath: relativePath ?? this.relativePath,
      title: title ?? this.title,
      artist: artist ?? this.artist,
      album: album ?? this.album,
      durationMs: durationMs ?? this.durationMs,
      sizeBytes: sizeBytes ?? this.sizeBytes,
      format: format ?? this.format,
      source: source ?? this.source,
      addedAt: addedAt ?? this.addedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (relativePath.present) {
      map['relative_path'] = Variable<String>(relativePath.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (artist.present) {
      map['artist'] = Variable<String>(artist.value);
    }
    if (album.present) {
      map['album'] = Variable<String>(album.value);
    }
    if (durationMs.present) {
      map['duration_ms'] = Variable<int>(durationMs.value);
    }
    if (sizeBytes.present) {
      map['size_bytes'] = Variable<int>(sizeBytes.value);
    }
    if (format.present) {
      map['format'] = Variable<String>(format.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (addedAt.present) {
      map['added_at'] = Variable<DateTime>(addedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AudioLibraryItemsCompanion(')
          ..write('id: $id, ')
          ..write('relativePath: $relativePath, ')
          ..write('title: $title, ')
          ..write('artist: $artist, ')
          ..write('album: $album, ')
          ..write('durationMs: $durationMs, ')
          ..write('sizeBytes: $sizeBytes, ')
          ..write('format: $format, ')
          ..write('source: $source, ')
          ..write('addedAt: $addedAt')
          ..write(')'))
        .toString();
  }
}

class $AudioPlaylistsTable extends AudioPlaylists
    with TableInfo<$AudioPlaylistsTable, AudioPlaylistRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AudioPlaylistsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, name, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'audio_playlists';
  @override
  VerificationContext validateIntegrity(
    Insertable<AudioPlaylistRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AudioPlaylistRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AudioPlaylistRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $AudioPlaylistsTable createAlias(String alias) {
    return $AudioPlaylistsTable(attachedDatabase, alias);
  }
}

class AudioPlaylistRow extends DataClass
    implements Insertable<AudioPlaylistRow> {
  final int id;
  final String name;
  final DateTime createdAt;
  const AudioPlaylistRow({
    required this.id,
    required this.name,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  AudioPlaylistsCompanion toCompanion(bool nullToAbsent) {
    return AudioPlaylistsCompanion(
      id: Value(id),
      name: Value(name),
      createdAt: Value(createdAt),
    );
  }

  factory AudioPlaylistRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AudioPlaylistRow(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  AudioPlaylistRow copyWith({int? id, String? name, DateTime? createdAt}) =>
      AudioPlaylistRow(
        id: id ?? this.id,
        name: name ?? this.name,
        createdAt: createdAt ?? this.createdAt,
      );
  AudioPlaylistRow copyWithCompanion(AudioPlaylistsCompanion data) {
    return AudioPlaylistRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AudioPlaylistRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AudioPlaylistRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.createdAt == this.createdAt);
}

class AudioPlaylistsCompanion extends UpdateCompanion<AudioPlaylistRow> {
  final Value<int> id;
  final Value<String> name;
  final Value<DateTime> createdAt;
  const AudioPlaylistsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  AudioPlaylistsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required DateTime createdAt,
  }) : name = Value(name),
       createdAt = Value(createdAt);
  static Insertable<AudioPlaylistRow> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  AudioPlaylistsCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<DateTime>? createdAt,
  }) {
    return AudioPlaylistsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AudioPlaylistsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $AudioPlaylistEntriesTable extends AudioPlaylistEntries
    with TableInfo<$AudioPlaylistEntriesTable, AudioPlaylistEntryRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AudioPlaylistEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _playlistIdMeta = const VerificationMeta(
    'playlistId',
  );
  @override
  late final GeneratedColumn<int> playlistId = GeneratedColumn<int>(
    'playlist_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES audio_playlists (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _trackUriMeta = const VerificationMeta(
    'trackUri',
  );
  @override
  late final GeneratedColumn<String> trackUri = GeneratedColumn<String>(
    'track_uri',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _artistMeta = const VerificationMeta('artist');
  @override
  late final GeneratedColumn<String> artist = GeneratedColumn<String>(
    'artist',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _durationMsMeta = const VerificationMeta(
    'durationMs',
  );
  @override
  late final GeneratedColumn<int> durationMs = GeneratedColumn<int>(
    'duration_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _sortIndexMeta = const VerificationMeta(
    'sortIndex',
  );
  @override
  late final GeneratedColumn<int> sortIndex = GeneratedColumn<int>(
    'sort_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    playlistId,
    trackUri,
    title,
    artist,
    durationMs,
    sortIndex,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'audio_playlist_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<AudioPlaylistEntryRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('playlist_id')) {
      context.handle(
        _playlistIdMeta,
        playlistId.isAcceptableOrUnknown(data['playlist_id']!, _playlistIdMeta),
      );
    } else if (isInserting) {
      context.missing(_playlistIdMeta);
    }
    if (data.containsKey('track_uri')) {
      context.handle(
        _trackUriMeta,
        trackUri.isAcceptableOrUnknown(data['track_uri']!, _trackUriMeta),
      );
    } else if (isInserting) {
      context.missing(_trackUriMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('artist')) {
      context.handle(
        _artistMeta,
        artist.isAcceptableOrUnknown(data['artist']!, _artistMeta),
      );
    }
    if (data.containsKey('duration_ms')) {
      context.handle(
        _durationMsMeta,
        durationMs.isAcceptableOrUnknown(data['duration_ms']!, _durationMsMeta),
      );
    }
    if (data.containsKey('sort_index')) {
      context.handle(
        _sortIndexMeta,
        sortIndex.isAcceptableOrUnknown(data['sort_index']!, _sortIndexMeta),
      );
    } else if (isInserting) {
      context.missing(_sortIndexMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AudioPlaylistEntryRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AudioPlaylistEntryRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      playlistId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}playlist_id'],
      )!,
      trackUri: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}track_uri'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      artist: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}artist'],
      ),
      durationMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_ms'],
      )!,
      sortIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_index'],
      )!,
    );
  }

  @override
  $AudioPlaylistEntriesTable createAlias(String alias) {
    return $AudioPlaylistEntriesTable(attachedDatabase, alias);
  }
}

class AudioPlaylistEntryRow extends DataClass
    implements Insertable<AudioPlaylistEntryRow> {
  final int id;
  final int playlistId;
  final String trackUri;
  final String title;
  final String? artist;
  final int durationMs;
  final int sortIndex;
  const AudioPlaylistEntryRow({
    required this.id,
    required this.playlistId,
    required this.trackUri,
    required this.title,
    this.artist,
    required this.durationMs,
    required this.sortIndex,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['playlist_id'] = Variable<int>(playlistId);
    map['track_uri'] = Variable<String>(trackUri);
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || artist != null) {
      map['artist'] = Variable<String>(artist);
    }
    map['duration_ms'] = Variable<int>(durationMs);
    map['sort_index'] = Variable<int>(sortIndex);
    return map;
  }

  AudioPlaylistEntriesCompanion toCompanion(bool nullToAbsent) {
    return AudioPlaylistEntriesCompanion(
      id: Value(id),
      playlistId: Value(playlistId),
      trackUri: Value(trackUri),
      title: Value(title),
      artist: artist == null && nullToAbsent
          ? const Value.absent()
          : Value(artist),
      durationMs: Value(durationMs),
      sortIndex: Value(sortIndex),
    );
  }

  factory AudioPlaylistEntryRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AudioPlaylistEntryRow(
      id: serializer.fromJson<int>(json['id']),
      playlistId: serializer.fromJson<int>(json['playlistId']),
      trackUri: serializer.fromJson<String>(json['trackUri']),
      title: serializer.fromJson<String>(json['title']),
      artist: serializer.fromJson<String?>(json['artist']),
      durationMs: serializer.fromJson<int>(json['durationMs']),
      sortIndex: serializer.fromJson<int>(json['sortIndex']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'playlistId': serializer.toJson<int>(playlistId),
      'trackUri': serializer.toJson<String>(trackUri),
      'title': serializer.toJson<String>(title),
      'artist': serializer.toJson<String?>(artist),
      'durationMs': serializer.toJson<int>(durationMs),
      'sortIndex': serializer.toJson<int>(sortIndex),
    };
  }

  AudioPlaylistEntryRow copyWith({
    int? id,
    int? playlistId,
    String? trackUri,
    String? title,
    Value<String?> artist = const Value.absent(),
    int? durationMs,
    int? sortIndex,
  }) => AudioPlaylistEntryRow(
    id: id ?? this.id,
    playlistId: playlistId ?? this.playlistId,
    trackUri: trackUri ?? this.trackUri,
    title: title ?? this.title,
    artist: artist.present ? artist.value : this.artist,
    durationMs: durationMs ?? this.durationMs,
    sortIndex: sortIndex ?? this.sortIndex,
  );
  AudioPlaylistEntryRow copyWithCompanion(AudioPlaylistEntriesCompanion data) {
    return AudioPlaylistEntryRow(
      id: data.id.present ? data.id.value : this.id,
      playlistId: data.playlistId.present
          ? data.playlistId.value
          : this.playlistId,
      trackUri: data.trackUri.present ? data.trackUri.value : this.trackUri,
      title: data.title.present ? data.title.value : this.title,
      artist: data.artist.present ? data.artist.value : this.artist,
      durationMs: data.durationMs.present
          ? data.durationMs.value
          : this.durationMs,
      sortIndex: data.sortIndex.present ? data.sortIndex.value : this.sortIndex,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AudioPlaylistEntryRow(')
          ..write('id: $id, ')
          ..write('playlistId: $playlistId, ')
          ..write('trackUri: $trackUri, ')
          ..write('title: $title, ')
          ..write('artist: $artist, ')
          ..write('durationMs: $durationMs, ')
          ..write('sortIndex: $sortIndex')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    playlistId,
    trackUri,
    title,
    artist,
    durationMs,
    sortIndex,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AudioPlaylistEntryRow &&
          other.id == this.id &&
          other.playlistId == this.playlistId &&
          other.trackUri == this.trackUri &&
          other.title == this.title &&
          other.artist == this.artist &&
          other.durationMs == this.durationMs &&
          other.sortIndex == this.sortIndex);
}

class AudioPlaylistEntriesCompanion
    extends UpdateCompanion<AudioPlaylistEntryRow> {
  final Value<int> id;
  final Value<int> playlistId;
  final Value<String> trackUri;
  final Value<String> title;
  final Value<String?> artist;
  final Value<int> durationMs;
  final Value<int> sortIndex;
  const AudioPlaylistEntriesCompanion({
    this.id = const Value.absent(),
    this.playlistId = const Value.absent(),
    this.trackUri = const Value.absent(),
    this.title = const Value.absent(),
    this.artist = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.sortIndex = const Value.absent(),
  });
  AudioPlaylistEntriesCompanion.insert({
    this.id = const Value.absent(),
    required int playlistId,
    required String trackUri,
    required String title,
    this.artist = const Value.absent(),
    this.durationMs = const Value.absent(),
    required int sortIndex,
  }) : playlistId = Value(playlistId),
       trackUri = Value(trackUri),
       title = Value(title),
       sortIndex = Value(sortIndex);
  static Insertable<AudioPlaylistEntryRow> custom({
    Expression<int>? id,
    Expression<int>? playlistId,
    Expression<String>? trackUri,
    Expression<String>? title,
    Expression<String>? artist,
    Expression<int>? durationMs,
    Expression<int>? sortIndex,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (playlistId != null) 'playlist_id': playlistId,
      if (trackUri != null) 'track_uri': trackUri,
      if (title != null) 'title': title,
      if (artist != null) 'artist': artist,
      if (durationMs != null) 'duration_ms': durationMs,
      if (sortIndex != null) 'sort_index': sortIndex,
    });
  }

  AudioPlaylistEntriesCompanion copyWith({
    Value<int>? id,
    Value<int>? playlistId,
    Value<String>? trackUri,
    Value<String>? title,
    Value<String?>? artist,
    Value<int>? durationMs,
    Value<int>? sortIndex,
  }) {
    return AudioPlaylistEntriesCompanion(
      id: id ?? this.id,
      playlistId: playlistId ?? this.playlistId,
      trackUri: trackUri ?? this.trackUri,
      title: title ?? this.title,
      artist: artist ?? this.artist,
      durationMs: durationMs ?? this.durationMs,
      sortIndex: sortIndex ?? this.sortIndex,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (playlistId.present) {
      map['playlist_id'] = Variable<int>(playlistId.value);
    }
    if (trackUri.present) {
      map['track_uri'] = Variable<String>(trackUri.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (artist.present) {
      map['artist'] = Variable<String>(artist.value);
    }
    if (durationMs.present) {
      map['duration_ms'] = Variable<int>(durationMs.value);
    }
    if (sortIndex.present) {
      map['sort_index'] = Variable<int>(sortIndex.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AudioPlaylistEntriesCompanion(')
          ..write('id: $id, ')
          ..write('playlistId: $playlistId, ')
          ..write('trackUri: $trackUri, ')
          ..write('title: $title, ')
          ..write('artist: $artist, ')
          ..write('durationMs: $durationMs, ')
          ..write('sortIndex: $sortIndex')
          ..write(')'))
        .toString();
  }
}

class $ConversionRecordsTable extends ConversionRecords
    with TableInfo<$ConversionRecordsTable, ConversionRecordRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ConversionRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _sourceNameMeta = const VerificationMeta(
    'sourceName',
  );
  @override
  late final GeneratedColumn<String> sourceName = GeneratedColumn<String>(
    'source_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _outputRelativePathMeta =
      const VerificationMeta('outputRelativePath');
  @override
  late final GeneratedColumn<String> outputRelativePath =
      GeneratedColumn<String>(
        'output_relative_path',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _formatMeta = const VerificationMeta('format');
  @override
  late final GeneratedColumn<String> format = GeneratedColumn<String>(
    'format',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bitrateKbpsMeta = const VerificationMeta(
    'bitrateKbps',
  );
  @override
  late final GeneratedColumn<int> bitrateKbps = GeneratedColumn<int>(
    'bitrate_kbps',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sampleRateMeta = const VerificationMeta(
    'sampleRate',
  );
  @override
  late final GeneratedColumn<int> sampleRate = GeneratedColumn<int>(
    'sample_rate',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _errorMessageMeta = const VerificationMeta(
    'errorMessage',
  );
  @override
  late final GeneratedColumn<String> errorMessage = GeneratedColumn<String>(
    'error_message',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _elapsedMsMeta = const VerificationMeta(
    'elapsedMs',
  );
  @override
  late final GeneratedColumn<int> elapsedMs = GeneratedColumn<int>(
    'elapsed_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    sourceName,
    outputRelativePath,
    format,
    bitrateKbps,
    sampleRate,
    status,
    errorMessage,
    elapsedMs,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'conversion_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<ConversionRecordRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('source_name')) {
      context.handle(
        _sourceNameMeta,
        sourceName.isAcceptableOrUnknown(data['source_name']!, _sourceNameMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceNameMeta);
    }
    if (data.containsKey('output_relative_path')) {
      context.handle(
        _outputRelativePathMeta,
        outputRelativePath.isAcceptableOrUnknown(
          data['output_relative_path']!,
          _outputRelativePathMeta,
        ),
      );
    }
    if (data.containsKey('format')) {
      context.handle(
        _formatMeta,
        format.isAcceptableOrUnknown(data['format']!, _formatMeta),
      );
    } else if (isInserting) {
      context.missing(_formatMeta);
    }
    if (data.containsKey('bitrate_kbps')) {
      context.handle(
        _bitrateKbpsMeta,
        bitrateKbps.isAcceptableOrUnknown(
          data['bitrate_kbps']!,
          _bitrateKbpsMeta,
        ),
      );
    }
    if (data.containsKey('sample_rate')) {
      context.handle(
        _sampleRateMeta,
        sampleRate.isAcceptableOrUnknown(data['sample_rate']!, _sampleRateMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('error_message')) {
      context.handle(
        _errorMessageMeta,
        errorMessage.isAcceptableOrUnknown(
          data['error_message']!,
          _errorMessageMeta,
        ),
      );
    }
    if (data.containsKey('elapsed_ms')) {
      context.handle(
        _elapsedMsMeta,
        elapsedMs.isAcceptableOrUnknown(data['elapsed_ms']!, _elapsedMsMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ConversionRecordRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ConversionRecordRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      sourceName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_name'],
      )!,
      outputRelativePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}output_relative_path'],
      ),
      format: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}format'],
      )!,
      bitrateKbps: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}bitrate_kbps'],
      ),
      sampleRate: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sample_rate'],
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      errorMessage: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}error_message'],
      ),
      elapsedMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}elapsed_ms'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $ConversionRecordsTable createAlias(String alias) {
    return $ConversionRecordsTable(attachedDatabase, alias);
  }
}

class ConversionRecordRow extends DataClass
    implements Insertable<ConversionRecordRow> {
  final int id;
  final String sourceName;
  final String? outputRelativePath;
  final String format;
  final int? bitrateKbps;
  final int? sampleRate;

  /// 'completed' | 'failed' | 'cancelled'
  final String status;
  final String? errorMessage;
  final int? elapsedMs;
  final DateTime createdAt;
  const ConversionRecordRow({
    required this.id,
    required this.sourceName,
    this.outputRelativePath,
    required this.format,
    this.bitrateKbps,
    this.sampleRate,
    required this.status,
    this.errorMessage,
    this.elapsedMs,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['source_name'] = Variable<String>(sourceName);
    if (!nullToAbsent || outputRelativePath != null) {
      map['output_relative_path'] = Variable<String>(outputRelativePath);
    }
    map['format'] = Variable<String>(format);
    if (!nullToAbsent || bitrateKbps != null) {
      map['bitrate_kbps'] = Variable<int>(bitrateKbps);
    }
    if (!nullToAbsent || sampleRate != null) {
      map['sample_rate'] = Variable<int>(sampleRate);
    }
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || errorMessage != null) {
      map['error_message'] = Variable<String>(errorMessage);
    }
    if (!nullToAbsent || elapsedMs != null) {
      map['elapsed_ms'] = Variable<int>(elapsedMs);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  ConversionRecordsCompanion toCompanion(bool nullToAbsent) {
    return ConversionRecordsCompanion(
      id: Value(id),
      sourceName: Value(sourceName),
      outputRelativePath: outputRelativePath == null && nullToAbsent
          ? const Value.absent()
          : Value(outputRelativePath),
      format: Value(format),
      bitrateKbps: bitrateKbps == null && nullToAbsent
          ? const Value.absent()
          : Value(bitrateKbps),
      sampleRate: sampleRate == null && nullToAbsent
          ? const Value.absent()
          : Value(sampleRate),
      status: Value(status),
      errorMessage: errorMessage == null && nullToAbsent
          ? const Value.absent()
          : Value(errorMessage),
      elapsedMs: elapsedMs == null && nullToAbsent
          ? const Value.absent()
          : Value(elapsedMs),
      createdAt: Value(createdAt),
    );
  }

  factory ConversionRecordRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ConversionRecordRow(
      id: serializer.fromJson<int>(json['id']),
      sourceName: serializer.fromJson<String>(json['sourceName']),
      outputRelativePath: serializer.fromJson<String?>(
        json['outputRelativePath'],
      ),
      format: serializer.fromJson<String>(json['format']),
      bitrateKbps: serializer.fromJson<int?>(json['bitrateKbps']),
      sampleRate: serializer.fromJson<int?>(json['sampleRate']),
      status: serializer.fromJson<String>(json['status']),
      errorMessage: serializer.fromJson<String?>(json['errorMessage']),
      elapsedMs: serializer.fromJson<int?>(json['elapsedMs']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'sourceName': serializer.toJson<String>(sourceName),
      'outputRelativePath': serializer.toJson<String?>(outputRelativePath),
      'format': serializer.toJson<String>(format),
      'bitrateKbps': serializer.toJson<int?>(bitrateKbps),
      'sampleRate': serializer.toJson<int?>(sampleRate),
      'status': serializer.toJson<String>(status),
      'errorMessage': serializer.toJson<String?>(errorMessage),
      'elapsedMs': serializer.toJson<int?>(elapsedMs),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  ConversionRecordRow copyWith({
    int? id,
    String? sourceName,
    Value<String?> outputRelativePath = const Value.absent(),
    String? format,
    Value<int?> bitrateKbps = const Value.absent(),
    Value<int?> sampleRate = const Value.absent(),
    String? status,
    Value<String?> errorMessage = const Value.absent(),
    Value<int?> elapsedMs = const Value.absent(),
    DateTime? createdAt,
  }) => ConversionRecordRow(
    id: id ?? this.id,
    sourceName: sourceName ?? this.sourceName,
    outputRelativePath: outputRelativePath.present
        ? outputRelativePath.value
        : this.outputRelativePath,
    format: format ?? this.format,
    bitrateKbps: bitrateKbps.present ? bitrateKbps.value : this.bitrateKbps,
    sampleRate: sampleRate.present ? sampleRate.value : this.sampleRate,
    status: status ?? this.status,
    errorMessage: errorMessage.present ? errorMessage.value : this.errorMessage,
    elapsedMs: elapsedMs.present ? elapsedMs.value : this.elapsedMs,
    createdAt: createdAt ?? this.createdAt,
  );
  ConversionRecordRow copyWithCompanion(ConversionRecordsCompanion data) {
    return ConversionRecordRow(
      id: data.id.present ? data.id.value : this.id,
      sourceName: data.sourceName.present
          ? data.sourceName.value
          : this.sourceName,
      outputRelativePath: data.outputRelativePath.present
          ? data.outputRelativePath.value
          : this.outputRelativePath,
      format: data.format.present ? data.format.value : this.format,
      bitrateKbps: data.bitrateKbps.present
          ? data.bitrateKbps.value
          : this.bitrateKbps,
      sampleRate: data.sampleRate.present
          ? data.sampleRate.value
          : this.sampleRate,
      status: data.status.present ? data.status.value : this.status,
      errorMessage: data.errorMessage.present
          ? data.errorMessage.value
          : this.errorMessage,
      elapsedMs: data.elapsedMs.present ? data.elapsedMs.value : this.elapsedMs,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ConversionRecordRow(')
          ..write('id: $id, ')
          ..write('sourceName: $sourceName, ')
          ..write('outputRelativePath: $outputRelativePath, ')
          ..write('format: $format, ')
          ..write('bitrateKbps: $bitrateKbps, ')
          ..write('sampleRate: $sampleRate, ')
          ..write('status: $status, ')
          ..write('errorMessage: $errorMessage, ')
          ..write('elapsedMs: $elapsedMs, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    sourceName,
    outputRelativePath,
    format,
    bitrateKbps,
    sampleRate,
    status,
    errorMessage,
    elapsedMs,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ConversionRecordRow &&
          other.id == this.id &&
          other.sourceName == this.sourceName &&
          other.outputRelativePath == this.outputRelativePath &&
          other.format == this.format &&
          other.bitrateKbps == this.bitrateKbps &&
          other.sampleRate == this.sampleRate &&
          other.status == this.status &&
          other.errorMessage == this.errorMessage &&
          other.elapsedMs == this.elapsedMs &&
          other.createdAt == this.createdAt);
}

class ConversionRecordsCompanion extends UpdateCompanion<ConversionRecordRow> {
  final Value<int> id;
  final Value<String> sourceName;
  final Value<String?> outputRelativePath;
  final Value<String> format;
  final Value<int?> bitrateKbps;
  final Value<int?> sampleRate;
  final Value<String> status;
  final Value<String?> errorMessage;
  final Value<int?> elapsedMs;
  final Value<DateTime> createdAt;
  const ConversionRecordsCompanion({
    this.id = const Value.absent(),
    this.sourceName = const Value.absent(),
    this.outputRelativePath = const Value.absent(),
    this.format = const Value.absent(),
    this.bitrateKbps = const Value.absent(),
    this.sampleRate = const Value.absent(),
    this.status = const Value.absent(),
    this.errorMessage = const Value.absent(),
    this.elapsedMs = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  ConversionRecordsCompanion.insert({
    this.id = const Value.absent(),
    required String sourceName,
    this.outputRelativePath = const Value.absent(),
    required String format,
    this.bitrateKbps = const Value.absent(),
    this.sampleRate = const Value.absent(),
    required String status,
    this.errorMessage = const Value.absent(),
    this.elapsedMs = const Value.absent(),
    required DateTime createdAt,
  }) : sourceName = Value(sourceName),
       format = Value(format),
       status = Value(status),
       createdAt = Value(createdAt);
  static Insertable<ConversionRecordRow> custom({
    Expression<int>? id,
    Expression<String>? sourceName,
    Expression<String>? outputRelativePath,
    Expression<String>? format,
    Expression<int>? bitrateKbps,
    Expression<int>? sampleRate,
    Expression<String>? status,
    Expression<String>? errorMessage,
    Expression<int>? elapsedMs,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sourceName != null) 'source_name': sourceName,
      if (outputRelativePath != null)
        'output_relative_path': outputRelativePath,
      if (format != null) 'format': format,
      if (bitrateKbps != null) 'bitrate_kbps': bitrateKbps,
      if (sampleRate != null) 'sample_rate': sampleRate,
      if (status != null) 'status': status,
      if (errorMessage != null) 'error_message': errorMessage,
      if (elapsedMs != null) 'elapsed_ms': elapsedMs,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  ConversionRecordsCompanion copyWith({
    Value<int>? id,
    Value<String>? sourceName,
    Value<String?>? outputRelativePath,
    Value<String>? format,
    Value<int?>? bitrateKbps,
    Value<int?>? sampleRate,
    Value<String>? status,
    Value<String?>? errorMessage,
    Value<int?>? elapsedMs,
    Value<DateTime>? createdAt,
  }) {
    return ConversionRecordsCompanion(
      id: id ?? this.id,
      sourceName: sourceName ?? this.sourceName,
      outputRelativePath: outputRelativePath ?? this.outputRelativePath,
      format: format ?? this.format,
      bitrateKbps: bitrateKbps ?? this.bitrateKbps,
      sampleRate: sampleRate ?? this.sampleRate,
      status: status ?? this.status,
      errorMessage: errorMessage ?? this.errorMessage,
      elapsedMs: elapsedMs ?? this.elapsedMs,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (sourceName.present) {
      map['source_name'] = Variable<String>(sourceName.value);
    }
    if (outputRelativePath.present) {
      map['output_relative_path'] = Variable<String>(outputRelativePath.value);
    }
    if (format.present) {
      map['format'] = Variable<String>(format.value);
    }
    if (bitrateKbps.present) {
      map['bitrate_kbps'] = Variable<int>(bitrateKbps.value);
    }
    if (sampleRate.present) {
      map['sample_rate'] = Variable<int>(sampleRate.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (errorMessage.present) {
      map['error_message'] = Variable<String>(errorMessage.value);
    }
    if (elapsedMs.present) {
      map['elapsed_ms'] = Variable<int>(elapsedMs.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ConversionRecordsCompanion(')
          ..write('id: $id, ')
          ..write('sourceName: $sourceName, ')
          ..write('outputRelativePath: $outputRelativePath, ')
          ..write('format: $format, ')
          ..write('bitrateKbps: $bitrateKbps, ')
          ..write('sampleRate: $sampleRate, ')
          ..write('status: $status, ')
          ..write('errorMessage: $errorMessage, ')
          ..write('elapsedMs: $elapsedMs, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $WatchProgressEntriesTable watchProgressEntries =
      $WatchProgressEntriesTable(this);
  late final $UrlHistoryEntriesTable urlHistoryEntries =
      $UrlHistoryEntriesTable(this);
  late final $M3uPlaylistsTable m3uPlaylists = $M3uPlaylistsTable(this);
  late final $M3uChannelsTable m3uChannels = $M3uChannelsTable(this);
  late final $FavoriteChannelsTable favoriteChannels = $FavoriteChannelsTable(
    this,
  );
  late final $RecentChannelsTable recentChannels = $RecentChannelsTable(this);
  late final $AudioLibraryItemsTable audioLibraryItems =
      $AudioLibraryItemsTable(this);
  late final $AudioPlaylistsTable audioPlaylists = $AudioPlaylistsTable(this);
  late final $AudioPlaylistEntriesTable audioPlaylistEntries =
      $AudioPlaylistEntriesTable(this);
  late final $ConversionRecordsTable conversionRecords =
      $ConversionRecordsTable(this);
  late final Index idxChannelsPlaylistGroup = Index(
    'idx_channels_playlist_group',
    'CREATE INDEX idx_channels_playlist_group ON m3u_channels (playlist_id, group_title)',
  );
  late final Index idxChannelsPlaylistName = Index(
    'idx_channels_playlist_name',
    'CREATE INDEX idx_channels_playlist_name ON m3u_channels (playlist_id, name)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    watchProgressEntries,
    urlHistoryEntries,
    m3uPlaylists,
    m3uChannels,
    favoriteChannels,
    recentChannels,
    audioLibraryItems,
    audioPlaylists,
    audioPlaylistEntries,
    conversionRecords,
    idxChannelsPlaylistGroup,
    idxChannelsPlaylistName,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'm3u_playlists',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('m3u_channels', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'audio_playlists',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('audio_playlist_entries', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$WatchProgressEntriesTableCreateCompanionBuilder =
    WatchProgressEntriesCompanion Function({
      required String mediaKey,
      required int positionMs,
      Value<int> durationMs,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$WatchProgressEntriesTableUpdateCompanionBuilder =
    WatchProgressEntriesCompanion Function({
      Value<String> mediaKey,
      Value<int> positionMs,
      Value<int> durationMs,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$WatchProgressEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $WatchProgressEntriesTable> {
  $$WatchProgressEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get mediaKey => $composableBuilder(
    column: $table.mediaKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get positionMs => $composableBuilder(
    column: $table.positionMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$WatchProgressEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $WatchProgressEntriesTable> {
  $$WatchProgressEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get mediaKey => $composableBuilder(
    column: $table.mediaKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get positionMs => $composableBuilder(
    column: $table.positionMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WatchProgressEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $WatchProgressEntriesTable> {
  $$WatchProgressEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get mediaKey =>
      $composableBuilder(column: $table.mediaKey, builder: (column) => column);

  GeneratedColumn<int> get positionMs => $composableBuilder(
    column: $table.positionMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$WatchProgressEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WatchProgressEntriesTable,
          WatchProgressRow,
          $$WatchProgressEntriesTableFilterComposer,
          $$WatchProgressEntriesTableOrderingComposer,
          $$WatchProgressEntriesTableAnnotationComposer,
          $$WatchProgressEntriesTableCreateCompanionBuilder,
          $$WatchProgressEntriesTableUpdateCompanionBuilder,
          (
            WatchProgressRow,
            BaseReferences<
              _$AppDatabase,
              $WatchProgressEntriesTable,
              WatchProgressRow
            >,
          ),
          WatchProgressRow,
          PrefetchHooks Function()
        > {
  $$WatchProgressEntriesTableTableManager(
    _$AppDatabase db,
    $WatchProgressEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WatchProgressEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WatchProgressEntriesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$WatchProgressEntriesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> mediaKey = const Value.absent(),
                Value<int> positionMs = const Value.absent(),
                Value<int> durationMs = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WatchProgressEntriesCompanion(
                mediaKey: mediaKey,
                positionMs: positionMs,
                durationMs: durationMs,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String mediaKey,
                required int positionMs,
                Value<int> durationMs = const Value.absent(),
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => WatchProgressEntriesCompanion.insert(
                mediaKey: mediaKey,
                positionMs: positionMs,
                durationMs: durationMs,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WatchProgressEntriesTable, WatchProgressRow>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $WatchProgressEntriesTable,
                    WatchProgressRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$WatchProgressEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WatchProgressEntriesTable,
      WatchProgressRow,
      $$WatchProgressEntriesTableFilterComposer,
      $$WatchProgressEntriesTableOrderingComposer,
      $$WatchProgressEntriesTableAnnotationComposer,
      $$WatchProgressEntriesTableCreateCompanionBuilder,
      $$WatchProgressEntriesTableUpdateCompanionBuilder,
      (
        WatchProgressRow,
        BaseReferences<
          _$AppDatabase,
          $WatchProgressEntriesTable,
          WatchProgressRow
        >,
      ),
      WatchProgressRow,
      PrefetchHooks Function()
    >;
typedef $$UrlHistoryEntriesTableCreateCompanionBuilder =
    UrlHistoryEntriesCompanion Function({
      Value<int> id,
      required String url,
      Value<String?> title,
      Value<String?> headersJson,
      required DateTime openedAt,
    });
typedef $$UrlHistoryEntriesTableUpdateCompanionBuilder =
    UrlHistoryEntriesCompanion Function({
      Value<int> id,
      Value<String> url,
      Value<String?> title,
      Value<String?> headersJson,
      Value<DateTime> openedAt,
    });

class $$UrlHistoryEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $UrlHistoryEntriesTable> {
  $$UrlHistoryEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get url => $composableBuilder(
    column: $table.url,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get headersJson => $composableBuilder(
    column: $table.headersJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get openedAt => $composableBuilder(
    column: $table.openedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$UrlHistoryEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $UrlHistoryEntriesTable> {
  $$UrlHistoryEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get url => $composableBuilder(
    column: $table.url,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get headersJson => $composableBuilder(
    column: $table.headersJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get openedAt => $composableBuilder(
    column: $table.openedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$UrlHistoryEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $UrlHistoryEntriesTable> {
  $$UrlHistoryEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get url =>
      $composableBuilder(column: $table.url, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get headersJson => $composableBuilder(
    column: $table.headersJson,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get openedAt =>
      $composableBuilder(column: $table.openedAt, builder: (column) => column);
}

class $$UrlHistoryEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $UrlHistoryEntriesTable,
          UrlHistoryRow,
          $$UrlHistoryEntriesTableFilterComposer,
          $$UrlHistoryEntriesTableOrderingComposer,
          $$UrlHistoryEntriesTableAnnotationComposer,
          $$UrlHistoryEntriesTableCreateCompanionBuilder,
          $$UrlHistoryEntriesTableUpdateCompanionBuilder,
          (
            UrlHistoryRow,
            BaseReferences<
              _$AppDatabase,
              $UrlHistoryEntriesTable,
              UrlHistoryRow
            >,
          ),
          UrlHistoryRow,
          PrefetchHooks Function()
        > {
  $$UrlHistoryEntriesTableTableManager(
    _$AppDatabase db,
    $UrlHistoryEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UrlHistoryEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UrlHistoryEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UrlHistoryEntriesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> url = const Value.absent(),
                Value<String?> title = const Value.absent(),
                Value<String?> headersJson = const Value.absent(),
                Value<DateTime> openedAt = const Value.absent(),
              }) => UrlHistoryEntriesCompanion(
                id: id,
                url: url,
                title: title,
                headersJson: headersJson,
                openedAt: openedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String url,
                Value<String?> title = const Value.absent(),
                Value<String?> headersJson = const Value.absent(),
                required DateTime openedAt,
              }) => UrlHistoryEntriesCompanion.insert(
                id: id,
                url: url,
                title: title,
                headersJson: headersJson,
                openedAt: openedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$UrlHistoryEntriesTable, UrlHistoryRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $UrlHistoryEntriesTable,
                    UrlHistoryRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$UrlHistoryEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $UrlHistoryEntriesTable,
      UrlHistoryRow,
      $$UrlHistoryEntriesTableFilterComposer,
      $$UrlHistoryEntriesTableOrderingComposer,
      $$UrlHistoryEntriesTableAnnotationComposer,
      $$UrlHistoryEntriesTableCreateCompanionBuilder,
      $$UrlHistoryEntriesTableUpdateCompanionBuilder,
      (
        UrlHistoryRow,
        BaseReferences<_$AppDatabase, $UrlHistoryEntriesTable, UrlHistoryRow>,
      ),
      UrlHistoryRow,
      PrefetchHooks Function()
    >;
typedef $$M3uPlaylistsTableCreateCompanionBuilder =
    M3uPlaylistsCompanion Function({
      Value<int> id,
      required String name,
      Value<String?> sourceUrl,
      Value<String?> localPath,
      Value<String?> userAgent,
      Value<String?> epgUrl,
      Value<int> channelCount,
      required DateTime updatedAt,
    });
typedef $$M3uPlaylistsTableUpdateCompanionBuilder =
    M3uPlaylistsCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<String?> sourceUrl,
      Value<String?> localPath,
      Value<String?> userAgent,
      Value<String?> epgUrl,
      Value<int> channelCount,
      Value<DateTime> updatedAt,
    });

final class $$M3uPlaylistsTableReferences
    extends BaseReferences<_$AppDatabase, $M3uPlaylistsTable, M3uPlaylistRow> {
  $$M3uPlaylistsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$M3uChannelsTable, List<M3uChannelRow>>
  _m3uChannelsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.m3uChannels,
    aliasName: 'm3u_playlists__id__m3u_channels__playlist_id',
  );

  $$M3uChannelsTableProcessedTableManager get m3uChannelsRefs {
    final manager = $$M3uChannelsTableTableManager(
      $_db,
      $_db.m3uChannels,
    ).filter((f) => f.playlistId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_m3uChannelsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$M3uPlaylistsTableFilterComposer
    extends Composer<_$AppDatabase, $M3uPlaylistsTable> {
  $$M3uPlaylistsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceUrl => $composableBuilder(
    column: $table.sourceUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get localPath => $composableBuilder(
    column: $table.localPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userAgent => $composableBuilder(
    column: $table.userAgent,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get epgUrl => $composableBuilder(
    column: $table.epgUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get channelCount => $composableBuilder(
    column: $table.channelCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> m3uChannelsRefs(
    Expression<bool> Function($$M3uChannelsTableFilterComposer f) f,
  ) {
    final $$M3uChannelsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.m3uChannels,
      getReferencedColumn: (t) => t.playlistId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$M3uChannelsTableFilterComposer(
            $db: $db,
            $table: $db.m3uChannels,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$M3uPlaylistsTableOrderingComposer
    extends Composer<_$AppDatabase, $M3uPlaylistsTable> {
  $$M3uPlaylistsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceUrl => $composableBuilder(
    column: $table.sourceUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localPath => $composableBuilder(
    column: $table.localPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userAgent => $composableBuilder(
    column: $table.userAgent,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get epgUrl => $composableBuilder(
    column: $table.epgUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get channelCount => $composableBuilder(
    column: $table.channelCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$M3uPlaylistsTableAnnotationComposer
    extends Composer<_$AppDatabase, $M3uPlaylistsTable> {
  $$M3uPlaylistsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get sourceUrl =>
      $composableBuilder(column: $table.sourceUrl, builder: (column) => column);

  GeneratedColumn<String> get localPath =>
      $composableBuilder(column: $table.localPath, builder: (column) => column);

  GeneratedColumn<String> get userAgent =>
      $composableBuilder(column: $table.userAgent, builder: (column) => column);

  GeneratedColumn<String> get epgUrl =>
      $composableBuilder(column: $table.epgUrl, builder: (column) => column);

  GeneratedColumn<int> get channelCount => $composableBuilder(
    column: $table.channelCount,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  Expression<T> m3uChannelsRefs<T extends Object>(
    Expression<T> Function($$M3uChannelsTableAnnotationComposer a) f,
  ) {
    final $$M3uChannelsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.m3uChannels,
      getReferencedColumn: (t) => t.playlistId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$M3uChannelsTableAnnotationComposer(
            $db: $db,
            $table: $db.m3uChannels,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$M3uPlaylistsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $M3uPlaylistsTable,
          M3uPlaylistRow,
          $$M3uPlaylistsTableFilterComposer,
          $$M3uPlaylistsTableOrderingComposer,
          $$M3uPlaylistsTableAnnotationComposer,
          $$M3uPlaylistsTableCreateCompanionBuilder,
          $$M3uPlaylistsTableUpdateCompanionBuilder,
          (M3uPlaylistRow, $$M3uPlaylistsTableReferences),
          M3uPlaylistRow,
          PrefetchHooks Function({bool m3uChannelsRefs})
        > {
  $$M3uPlaylistsTableTableManager(_$AppDatabase db, $M3uPlaylistsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$M3uPlaylistsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$M3uPlaylistsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$M3uPlaylistsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> sourceUrl = const Value.absent(),
                Value<String?> localPath = const Value.absent(),
                Value<String?> userAgent = const Value.absent(),
                Value<String?> epgUrl = const Value.absent(),
                Value<int> channelCount = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => M3uPlaylistsCompanion(
                id: id,
                name: name,
                sourceUrl: sourceUrl,
                localPath: localPath,
                userAgent: userAgent,
                epgUrl: epgUrl,
                channelCount: channelCount,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                Value<String?> sourceUrl = const Value.absent(),
                Value<String?> localPath = const Value.absent(),
                Value<String?> userAgent = const Value.absent(),
                Value<String?> epgUrl = const Value.absent(),
                Value<int> channelCount = const Value.absent(),
                required DateTime updatedAt,
              }) => M3uPlaylistsCompanion.insert(
                id: id,
                name: name,
                sourceUrl: sourceUrl,
                localPath: localPath,
                userAgent: userAgent,
                epgUrl: epgUrl,
                channelCount: channelCount,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$M3uPlaylistsTable, M3uPlaylistRow>(table),
                  $$M3uPlaylistsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({m3uChannelsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (m3uChannelsRefs) db.m3uChannels],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (m3uChannelsRefs)
                    await $_getPrefetchedDataByColumns<
                      M3uPlaylistRow,
                      $M3uPlaylistsTable,
                      M3uChannelRow,
                      $M3uChannelsTable
                    >(
                      currentTable: table,
                      referencedTable: $$M3uPlaylistsTableReferences
                          ._m3uChannelsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$M3uPlaylistsTableReferences(
                            db,
                            table,
                            p0,
                          ).m3uChannelsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'playlist_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$M3uPlaylistsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $M3uPlaylistsTable,
      M3uPlaylistRow,
      $$M3uPlaylistsTableFilterComposer,
      $$M3uPlaylistsTableOrderingComposer,
      $$M3uPlaylistsTableAnnotationComposer,
      $$M3uPlaylistsTableCreateCompanionBuilder,
      $$M3uPlaylistsTableUpdateCompanionBuilder,
      (M3uPlaylistRow, $$M3uPlaylistsTableReferences),
      M3uPlaylistRow,
      PrefetchHooks Function({bool m3uChannelsRefs})
    >;
typedef $$M3uChannelsTableCreateCompanionBuilder =
    M3uChannelsCompanion Function({
      Value<int> id,
      required int playlistId,
      required String name,
      required String url,
      Value<String?> logo,
      Value<String> groupTitle,
      Value<String?> tvgId,
      Value<String?> tvgName,
      Value<String?> userAgent,
      Value<String?> referrer,
      required int sortIndex,
    });
typedef $$M3uChannelsTableUpdateCompanionBuilder =
    M3uChannelsCompanion Function({
      Value<int> id,
      Value<int> playlistId,
      Value<String> name,
      Value<String> url,
      Value<String?> logo,
      Value<String> groupTitle,
      Value<String?> tvgId,
      Value<String?> tvgName,
      Value<String?> userAgent,
      Value<String?> referrer,
      Value<int> sortIndex,
    });

final class $$M3uChannelsTableReferences
    extends BaseReferences<_$AppDatabase, $M3uChannelsTable, M3uChannelRow> {
  $$M3uChannelsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $M3uPlaylistsTable _playlistIdTable(_$AppDatabase db) => db
      .m3uPlaylists
      .createAlias('m3u_channels__playlist_id__m3u_playlists__id');

  $$M3uPlaylistsTableProcessedTableManager get playlistId {
    final $_column = $_itemColumn<int>('playlist_id')!;

    final manager = $$M3uPlaylistsTableTableManager(
      $_db,
      $_db.m3uPlaylists,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_playlistIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$M3uChannelsTableFilterComposer
    extends Composer<_$AppDatabase, $M3uChannelsTable> {
  $$M3uChannelsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get url => $composableBuilder(
    column: $table.url,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get logo => $composableBuilder(
    column: $table.logo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get groupTitle => $composableBuilder(
    column: $table.groupTitle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tvgId => $composableBuilder(
    column: $table.tvgId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tvgName => $composableBuilder(
    column: $table.tvgName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userAgent => $composableBuilder(
    column: $table.userAgent,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get referrer => $composableBuilder(
    column: $table.referrer,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortIndex => $composableBuilder(
    column: $table.sortIndex,
    builder: (column) => ColumnFilters(column),
  );

  $$M3uPlaylistsTableFilterComposer get playlistId {
    final $$M3uPlaylistsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.playlistId,
      referencedTable: $db.m3uPlaylists,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$M3uPlaylistsTableFilterComposer(
            $db: $db,
            $table: $db.m3uPlaylists,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$M3uChannelsTableOrderingComposer
    extends Composer<_$AppDatabase, $M3uChannelsTable> {
  $$M3uChannelsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get url => $composableBuilder(
    column: $table.url,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get logo => $composableBuilder(
    column: $table.logo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get groupTitle => $composableBuilder(
    column: $table.groupTitle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tvgId => $composableBuilder(
    column: $table.tvgId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tvgName => $composableBuilder(
    column: $table.tvgName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userAgent => $composableBuilder(
    column: $table.userAgent,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get referrer => $composableBuilder(
    column: $table.referrer,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortIndex => $composableBuilder(
    column: $table.sortIndex,
    builder: (column) => ColumnOrderings(column),
  );

  $$M3uPlaylistsTableOrderingComposer get playlistId {
    final $$M3uPlaylistsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.playlistId,
      referencedTable: $db.m3uPlaylists,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$M3uPlaylistsTableOrderingComposer(
            $db: $db,
            $table: $db.m3uPlaylists,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$M3uChannelsTableAnnotationComposer
    extends Composer<_$AppDatabase, $M3uChannelsTable> {
  $$M3uChannelsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get url =>
      $composableBuilder(column: $table.url, builder: (column) => column);

  GeneratedColumn<String> get logo =>
      $composableBuilder(column: $table.logo, builder: (column) => column);

  GeneratedColumn<String> get groupTitle => $composableBuilder(
    column: $table.groupTitle,
    builder: (column) => column,
  );

  GeneratedColumn<String> get tvgId =>
      $composableBuilder(column: $table.tvgId, builder: (column) => column);

  GeneratedColumn<String> get tvgName =>
      $composableBuilder(column: $table.tvgName, builder: (column) => column);

  GeneratedColumn<String> get userAgent =>
      $composableBuilder(column: $table.userAgent, builder: (column) => column);

  GeneratedColumn<String> get referrer =>
      $composableBuilder(column: $table.referrer, builder: (column) => column);

  GeneratedColumn<int> get sortIndex =>
      $composableBuilder(column: $table.sortIndex, builder: (column) => column);

  $$M3uPlaylistsTableAnnotationComposer get playlistId {
    final $$M3uPlaylistsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.playlistId,
      referencedTable: $db.m3uPlaylists,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$M3uPlaylistsTableAnnotationComposer(
            $db: $db,
            $table: $db.m3uPlaylists,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$M3uChannelsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $M3uChannelsTable,
          M3uChannelRow,
          $$M3uChannelsTableFilterComposer,
          $$M3uChannelsTableOrderingComposer,
          $$M3uChannelsTableAnnotationComposer,
          $$M3uChannelsTableCreateCompanionBuilder,
          $$M3uChannelsTableUpdateCompanionBuilder,
          (M3uChannelRow, $$M3uChannelsTableReferences),
          M3uChannelRow,
          PrefetchHooks Function({bool playlistId})
        > {
  $$M3uChannelsTableTableManager(_$AppDatabase db, $M3uChannelsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$M3uChannelsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$M3uChannelsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$M3uChannelsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> playlistId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> url = const Value.absent(),
                Value<String?> logo = const Value.absent(),
                Value<String> groupTitle = const Value.absent(),
                Value<String?> tvgId = const Value.absent(),
                Value<String?> tvgName = const Value.absent(),
                Value<String?> userAgent = const Value.absent(),
                Value<String?> referrer = const Value.absent(),
                Value<int> sortIndex = const Value.absent(),
              }) => M3uChannelsCompanion(
                id: id,
                playlistId: playlistId,
                name: name,
                url: url,
                logo: logo,
                groupTitle: groupTitle,
                tvgId: tvgId,
                tvgName: tvgName,
                userAgent: userAgent,
                referrer: referrer,
                sortIndex: sortIndex,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int playlistId,
                required String name,
                required String url,
                Value<String?> logo = const Value.absent(),
                Value<String> groupTitle = const Value.absent(),
                Value<String?> tvgId = const Value.absent(),
                Value<String?> tvgName = const Value.absent(),
                Value<String?> userAgent = const Value.absent(),
                Value<String?> referrer = const Value.absent(),
                required int sortIndex,
              }) => M3uChannelsCompanion.insert(
                id: id,
                playlistId: playlistId,
                name: name,
                url: url,
                logo: logo,
                groupTitle: groupTitle,
                tvgId: tvgId,
                tvgName: tvgName,
                userAgent: userAgent,
                referrer: referrer,
                sortIndex: sortIndex,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$M3uChannelsTable, M3uChannelRow>(table),
                  $$M3uChannelsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({playlistId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (playlistId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.playlistId,
                                referencedTable: $$M3uChannelsTableReferences
                                    ._playlistIdTable(db),
                                referencedColumn: $$M3uChannelsTableReferences
                                    ._playlistIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$M3uChannelsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $M3uChannelsTable,
      M3uChannelRow,
      $$M3uChannelsTableFilterComposer,
      $$M3uChannelsTableOrderingComposer,
      $$M3uChannelsTableAnnotationComposer,
      $$M3uChannelsTableCreateCompanionBuilder,
      $$M3uChannelsTableUpdateCompanionBuilder,
      (M3uChannelRow, $$M3uChannelsTableReferences),
      M3uChannelRow,
      PrefetchHooks Function({bool playlistId})
    >;
typedef $$FavoriteChannelsTableCreateCompanionBuilder =
    FavoriteChannelsCompanion Function({
      required String url,
      required String name,
      Value<String?> logo,
      Value<String?> groupTitle,
      Value<String?> headersJson,
      Value<bool> isLive,
      required DateTime addedAt,
      Value<int> rowid,
    });
typedef $$FavoriteChannelsTableUpdateCompanionBuilder =
    FavoriteChannelsCompanion Function({
      Value<String> url,
      Value<String> name,
      Value<String?> logo,
      Value<String?> groupTitle,
      Value<String?> headersJson,
      Value<bool> isLive,
      Value<DateTime> addedAt,
      Value<int> rowid,
    });

class $$FavoriteChannelsTableFilterComposer
    extends Composer<_$AppDatabase, $FavoriteChannelsTable> {
  $$FavoriteChannelsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get url => $composableBuilder(
    column: $table.url,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get logo => $composableBuilder(
    column: $table.logo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get groupTitle => $composableBuilder(
    column: $table.groupTitle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get headersJson => $composableBuilder(
    column: $table.headersJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isLive => $composableBuilder(
    column: $table.isLive,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get addedAt => $composableBuilder(
    column: $table.addedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$FavoriteChannelsTableOrderingComposer
    extends Composer<_$AppDatabase, $FavoriteChannelsTable> {
  $$FavoriteChannelsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get url => $composableBuilder(
    column: $table.url,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get logo => $composableBuilder(
    column: $table.logo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get groupTitle => $composableBuilder(
    column: $table.groupTitle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get headersJson => $composableBuilder(
    column: $table.headersJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isLive => $composableBuilder(
    column: $table.isLive,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get addedAt => $composableBuilder(
    column: $table.addedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$FavoriteChannelsTableAnnotationComposer
    extends Composer<_$AppDatabase, $FavoriteChannelsTable> {
  $$FavoriteChannelsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get url =>
      $composableBuilder(column: $table.url, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get logo =>
      $composableBuilder(column: $table.logo, builder: (column) => column);

  GeneratedColumn<String> get groupTitle => $composableBuilder(
    column: $table.groupTitle,
    builder: (column) => column,
  );

  GeneratedColumn<String> get headersJson => $composableBuilder(
    column: $table.headersJson,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isLive =>
      $composableBuilder(column: $table.isLive, builder: (column) => column);

  GeneratedColumn<DateTime> get addedAt =>
      $composableBuilder(column: $table.addedAt, builder: (column) => column);
}

class $$FavoriteChannelsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FavoriteChannelsTable,
          FavoriteChannelRow,
          $$FavoriteChannelsTableFilterComposer,
          $$FavoriteChannelsTableOrderingComposer,
          $$FavoriteChannelsTableAnnotationComposer,
          $$FavoriteChannelsTableCreateCompanionBuilder,
          $$FavoriteChannelsTableUpdateCompanionBuilder,
          (
            FavoriteChannelRow,
            BaseReferences<
              _$AppDatabase,
              $FavoriteChannelsTable,
              FavoriteChannelRow
            >,
          ),
          FavoriteChannelRow,
          PrefetchHooks Function()
        > {
  $$FavoriteChannelsTableTableManager(
    _$AppDatabase db,
    $FavoriteChannelsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FavoriteChannelsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FavoriteChannelsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FavoriteChannelsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> url = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> logo = const Value.absent(),
                Value<String?> groupTitle = const Value.absent(),
                Value<String?> headersJson = const Value.absent(),
                Value<bool> isLive = const Value.absent(),
                Value<DateTime> addedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FavoriteChannelsCompanion(
                url: url,
                name: name,
                logo: logo,
                groupTitle: groupTitle,
                headersJson: headersJson,
                isLive: isLive,
                addedAt: addedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String url,
                required String name,
                Value<String?> logo = const Value.absent(),
                Value<String?> groupTitle = const Value.absent(),
                Value<String?> headersJson = const Value.absent(),
                Value<bool> isLive = const Value.absent(),
                required DateTime addedAt,
                Value<int> rowid = const Value.absent(),
              }) => FavoriteChannelsCompanion.insert(
                url: url,
                name: name,
                logo: logo,
                groupTitle: groupTitle,
                headersJson: headersJson,
                isLive: isLive,
                addedAt: addedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FavoriteChannelsTable, FavoriteChannelRow>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $FavoriteChannelsTable,
                    FavoriteChannelRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$FavoriteChannelsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FavoriteChannelsTable,
      FavoriteChannelRow,
      $$FavoriteChannelsTableFilterComposer,
      $$FavoriteChannelsTableOrderingComposer,
      $$FavoriteChannelsTableAnnotationComposer,
      $$FavoriteChannelsTableCreateCompanionBuilder,
      $$FavoriteChannelsTableUpdateCompanionBuilder,
      (
        FavoriteChannelRow,
        BaseReferences<
          _$AppDatabase,
          $FavoriteChannelsTable,
          FavoriteChannelRow
        >,
      ),
      FavoriteChannelRow,
      PrefetchHooks Function()
    >;
typedef $$RecentChannelsTableCreateCompanionBuilder =
    RecentChannelsCompanion Function({
      required String url,
      required String name,
      Value<String?> logo,
      Value<String?> headersJson,
      Value<bool> isLive,
      required DateTime watchedAt,
      Value<int> rowid,
    });
typedef $$RecentChannelsTableUpdateCompanionBuilder =
    RecentChannelsCompanion Function({
      Value<String> url,
      Value<String> name,
      Value<String?> logo,
      Value<String?> headersJson,
      Value<bool> isLive,
      Value<DateTime> watchedAt,
      Value<int> rowid,
    });

class $$RecentChannelsTableFilterComposer
    extends Composer<_$AppDatabase, $RecentChannelsTable> {
  $$RecentChannelsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get url => $composableBuilder(
    column: $table.url,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get logo => $composableBuilder(
    column: $table.logo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get headersJson => $composableBuilder(
    column: $table.headersJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isLive => $composableBuilder(
    column: $table.isLive,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get watchedAt => $composableBuilder(
    column: $table.watchedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RecentChannelsTableOrderingComposer
    extends Composer<_$AppDatabase, $RecentChannelsTable> {
  $$RecentChannelsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get url => $composableBuilder(
    column: $table.url,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get logo => $composableBuilder(
    column: $table.logo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get headersJson => $composableBuilder(
    column: $table.headersJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isLive => $composableBuilder(
    column: $table.isLive,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get watchedAt => $composableBuilder(
    column: $table.watchedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RecentChannelsTableAnnotationComposer
    extends Composer<_$AppDatabase, $RecentChannelsTable> {
  $$RecentChannelsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get url =>
      $composableBuilder(column: $table.url, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get logo =>
      $composableBuilder(column: $table.logo, builder: (column) => column);

  GeneratedColumn<String> get headersJson => $composableBuilder(
    column: $table.headersJson,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isLive =>
      $composableBuilder(column: $table.isLive, builder: (column) => column);

  GeneratedColumn<DateTime> get watchedAt =>
      $composableBuilder(column: $table.watchedAt, builder: (column) => column);
}

class $$RecentChannelsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RecentChannelsTable,
          RecentChannelRow,
          $$RecentChannelsTableFilterComposer,
          $$RecentChannelsTableOrderingComposer,
          $$RecentChannelsTableAnnotationComposer,
          $$RecentChannelsTableCreateCompanionBuilder,
          $$RecentChannelsTableUpdateCompanionBuilder,
          (
            RecentChannelRow,
            BaseReferences<
              _$AppDatabase,
              $RecentChannelsTable,
              RecentChannelRow
            >,
          ),
          RecentChannelRow,
          PrefetchHooks Function()
        > {
  $$RecentChannelsTableTableManager(
    _$AppDatabase db,
    $RecentChannelsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RecentChannelsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RecentChannelsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RecentChannelsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> url = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> logo = const Value.absent(),
                Value<String?> headersJson = const Value.absent(),
                Value<bool> isLive = const Value.absent(),
                Value<DateTime> watchedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RecentChannelsCompanion(
                url: url,
                name: name,
                logo: logo,
                headersJson: headersJson,
                isLive: isLive,
                watchedAt: watchedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String url,
                required String name,
                Value<String?> logo = const Value.absent(),
                Value<String?> headersJson = const Value.absent(),
                Value<bool> isLive = const Value.absent(),
                required DateTime watchedAt,
                Value<int> rowid = const Value.absent(),
              }) => RecentChannelsCompanion.insert(
                url: url,
                name: name,
                logo: logo,
                headersJson: headersJson,
                isLive: isLive,
                watchedAt: watchedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RecentChannelsTable, RecentChannelRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $RecentChannelsTable,
                    RecentChannelRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RecentChannelsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RecentChannelsTable,
      RecentChannelRow,
      $$RecentChannelsTableFilterComposer,
      $$RecentChannelsTableOrderingComposer,
      $$RecentChannelsTableAnnotationComposer,
      $$RecentChannelsTableCreateCompanionBuilder,
      $$RecentChannelsTableUpdateCompanionBuilder,
      (
        RecentChannelRow,
        BaseReferences<_$AppDatabase, $RecentChannelsTable, RecentChannelRow>,
      ),
      RecentChannelRow,
      PrefetchHooks Function()
    >;
typedef $$AudioLibraryItemsTableCreateCompanionBuilder =
    AudioLibraryItemsCompanion Function({
      Value<int> id,
      required String relativePath,
      required String title,
      Value<String?> artist,
      Value<String?> album,
      Value<int> durationMs,
      Value<int> sizeBytes,
      required String format,
      required String source,
      required DateTime addedAt,
    });
typedef $$AudioLibraryItemsTableUpdateCompanionBuilder =
    AudioLibraryItemsCompanion Function({
      Value<int> id,
      Value<String> relativePath,
      Value<String> title,
      Value<String?> artist,
      Value<String?> album,
      Value<int> durationMs,
      Value<int> sizeBytes,
      Value<String> format,
      Value<String> source,
      Value<DateTime> addedAt,
    });

class $$AudioLibraryItemsTableFilterComposer
    extends Composer<_$AppDatabase, $AudioLibraryItemsTable> {
  $$AudioLibraryItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get relativePath => $composableBuilder(
    column: $table.relativePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get artist => $composableBuilder(
    column: $table.artist,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get album => $composableBuilder(
    column: $table.album,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sizeBytes => $composableBuilder(
    column: $table.sizeBytes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get format => $composableBuilder(
    column: $table.format,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get addedAt => $composableBuilder(
    column: $table.addedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AudioLibraryItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $AudioLibraryItemsTable> {
  $$AudioLibraryItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get relativePath => $composableBuilder(
    column: $table.relativePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get artist => $composableBuilder(
    column: $table.artist,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get album => $composableBuilder(
    column: $table.album,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sizeBytes => $composableBuilder(
    column: $table.sizeBytes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get format => $composableBuilder(
    column: $table.format,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get addedAt => $composableBuilder(
    column: $table.addedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AudioLibraryItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AudioLibraryItemsTable> {
  $$AudioLibraryItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get relativePath => $composableBuilder(
    column: $table.relativePath,
    builder: (column) => column,
  );

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get artist =>
      $composableBuilder(column: $table.artist, builder: (column) => column);

  GeneratedColumn<String> get album =>
      $composableBuilder(column: $table.album, builder: (column) => column);

  GeneratedColumn<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sizeBytes =>
      $composableBuilder(column: $table.sizeBytes, builder: (column) => column);

  GeneratedColumn<String> get format =>
      $composableBuilder(column: $table.format, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<DateTime> get addedAt =>
      $composableBuilder(column: $table.addedAt, builder: (column) => column);
}

class $$AudioLibraryItemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AudioLibraryItemsTable,
          AudioLibraryRow,
          $$AudioLibraryItemsTableFilterComposer,
          $$AudioLibraryItemsTableOrderingComposer,
          $$AudioLibraryItemsTableAnnotationComposer,
          $$AudioLibraryItemsTableCreateCompanionBuilder,
          $$AudioLibraryItemsTableUpdateCompanionBuilder,
          (
            AudioLibraryRow,
            BaseReferences<
              _$AppDatabase,
              $AudioLibraryItemsTable,
              AudioLibraryRow
            >,
          ),
          AudioLibraryRow,
          PrefetchHooks Function()
        > {
  $$AudioLibraryItemsTableTableManager(
    _$AppDatabase db,
    $AudioLibraryItemsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AudioLibraryItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AudioLibraryItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AudioLibraryItemsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> relativePath = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String?> artist = const Value.absent(),
                Value<String?> album = const Value.absent(),
                Value<int> durationMs = const Value.absent(),
                Value<int> sizeBytes = const Value.absent(),
                Value<String> format = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<DateTime> addedAt = const Value.absent(),
              }) => AudioLibraryItemsCompanion(
                id: id,
                relativePath: relativePath,
                title: title,
                artist: artist,
                album: album,
                durationMs: durationMs,
                sizeBytes: sizeBytes,
                format: format,
                source: source,
                addedAt: addedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String relativePath,
                required String title,
                Value<String?> artist = const Value.absent(),
                Value<String?> album = const Value.absent(),
                Value<int> durationMs = const Value.absent(),
                Value<int> sizeBytes = const Value.absent(),
                required String format,
                required String source,
                required DateTime addedAt,
              }) => AudioLibraryItemsCompanion.insert(
                id: id,
                relativePath: relativePath,
                title: title,
                artist: artist,
                album: album,
                durationMs: durationMs,
                sizeBytes: sizeBytes,
                format: format,
                source: source,
                addedAt: addedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AudioLibraryItemsTable, AudioLibraryRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $AudioLibraryItemsTable,
                    AudioLibraryRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AudioLibraryItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AudioLibraryItemsTable,
      AudioLibraryRow,
      $$AudioLibraryItemsTableFilterComposer,
      $$AudioLibraryItemsTableOrderingComposer,
      $$AudioLibraryItemsTableAnnotationComposer,
      $$AudioLibraryItemsTableCreateCompanionBuilder,
      $$AudioLibraryItemsTableUpdateCompanionBuilder,
      (
        AudioLibraryRow,
        BaseReferences<_$AppDatabase, $AudioLibraryItemsTable, AudioLibraryRow>,
      ),
      AudioLibraryRow,
      PrefetchHooks Function()
    >;
typedef $$AudioPlaylistsTableCreateCompanionBuilder =
    AudioPlaylistsCompanion Function({
      Value<int> id,
      required String name,
      required DateTime createdAt,
    });
typedef $$AudioPlaylistsTableUpdateCompanionBuilder =
    AudioPlaylistsCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<DateTime> createdAt,
    });

final class $$AudioPlaylistsTableReferences
    extends
        BaseReferences<_$AppDatabase, $AudioPlaylistsTable, AudioPlaylistRow> {
  $$AudioPlaylistsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<
    $AudioPlaylistEntriesTable,
    List<AudioPlaylistEntryRow>
  >
  _audioPlaylistEntriesRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.audioPlaylistEntries,
        aliasName: 'audio_playlists__id__audio_playlist_entries__playlist_id',
      );

  $$AudioPlaylistEntriesTableProcessedTableManager
  get audioPlaylistEntriesRefs {
    final manager = $$AudioPlaylistEntriesTableTableManager(
      $_db,
      $_db.audioPlaylistEntries,
    ).filter((f) => f.playlistId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _audioPlaylistEntriesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$AudioPlaylistsTableFilterComposer
    extends Composer<_$AppDatabase, $AudioPlaylistsTable> {
  $$AudioPlaylistsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> audioPlaylistEntriesRefs(
    Expression<bool> Function($$AudioPlaylistEntriesTableFilterComposer f) f,
  ) {
    final $$AudioPlaylistEntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.audioPlaylistEntries,
      getReferencedColumn: (t) => t.playlistId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AudioPlaylistEntriesTableFilterComposer(
            $db: $db,
            $table: $db.audioPlaylistEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$AudioPlaylistsTableOrderingComposer
    extends Composer<_$AppDatabase, $AudioPlaylistsTable> {
  $$AudioPlaylistsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AudioPlaylistsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AudioPlaylistsTable> {
  $$AudioPlaylistsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  Expression<T> audioPlaylistEntriesRefs<T extends Object>(
    Expression<T> Function($$AudioPlaylistEntriesTableAnnotationComposer a) f,
  ) {
    final $$AudioPlaylistEntriesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.audioPlaylistEntries,
          getReferencedColumn: (t) => t.playlistId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$AudioPlaylistEntriesTableAnnotationComposer(
                $db: $db,
                $table: $db.audioPlaylistEntries,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$AudioPlaylistsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AudioPlaylistsTable,
          AudioPlaylistRow,
          $$AudioPlaylistsTableFilterComposer,
          $$AudioPlaylistsTableOrderingComposer,
          $$AudioPlaylistsTableAnnotationComposer,
          $$AudioPlaylistsTableCreateCompanionBuilder,
          $$AudioPlaylistsTableUpdateCompanionBuilder,
          (AudioPlaylistRow, $$AudioPlaylistsTableReferences),
          AudioPlaylistRow,
          PrefetchHooks Function({bool audioPlaylistEntriesRefs})
        > {
  $$AudioPlaylistsTableTableManager(
    _$AppDatabase db,
    $AudioPlaylistsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AudioPlaylistsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AudioPlaylistsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AudioPlaylistsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => AudioPlaylistsCompanion(
                id: id,
                name: name,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required DateTime createdAt,
              }) => AudioPlaylistsCompanion.insert(
                id: id,
                name: name,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AudioPlaylistsTable, AudioPlaylistRow>(table),
                  $$AudioPlaylistsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({audioPlaylistEntriesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (audioPlaylistEntriesRefs) db.audioPlaylistEntries,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (audioPlaylistEntriesRefs)
                    await $_getPrefetchedDataByColumns<
                      AudioPlaylistRow,
                      $AudioPlaylistsTable,
                      AudioPlaylistEntryRow,
                      $AudioPlaylistEntriesTable
                    >(
                      currentTable: table,
                      referencedTable: $$AudioPlaylistsTableReferences
                          ._audioPlaylistEntriesRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$AudioPlaylistsTableReferences(
                            db,
                            table,
                            p0,
                          ).audioPlaylistEntriesRefs,
                      currentColumn: 'id',
                      referencedColumn: 'playlist_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$AudioPlaylistsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AudioPlaylistsTable,
      AudioPlaylistRow,
      $$AudioPlaylistsTableFilterComposer,
      $$AudioPlaylistsTableOrderingComposer,
      $$AudioPlaylistsTableAnnotationComposer,
      $$AudioPlaylistsTableCreateCompanionBuilder,
      $$AudioPlaylistsTableUpdateCompanionBuilder,
      (AudioPlaylistRow, $$AudioPlaylistsTableReferences),
      AudioPlaylistRow,
      PrefetchHooks Function({bool audioPlaylistEntriesRefs})
    >;
typedef $$AudioPlaylistEntriesTableCreateCompanionBuilder =
    AudioPlaylistEntriesCompanion Function({
      Value<int> id,
      required int playlistId,
      required String trackUri,
      required String title,
      Value<String?> artist,
      Value<int> durationMs,
      required int sortIndex,
    });
typedef $$AudioPlaylistEntriesTableUpdateCompanionBuilder =
    AudioPlaylistEntriesCompanion Function({
      Value<int> id,
      Value<int> playlistId,
      Value<String> trackUri,
      Value<String> title,
      Value<String?> artist,
      Value<int> durationMs,
      Value<int> sortIndex,
    });

final class $$AudioPlaylistEntriesTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $AudioPlaylistEntriesTable,
          AudioPlaylistEntryRow
        > {
  $$AudioPlaylistEntriesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $AudioPlaylistsTable _playlistIdTable(_$AppDatabase db) => db
      .audioPlaylists
      .createAlias('audio_playlist_entries__playlist_id__audio_playlists__id');

  $$AudioPlaylistsTableProcessedTableManager get playlistId {
    final $_column = $_itemColumn<int>('playlist_id')!;

    final manager = $$AudioPlaylistsTableTableManager(
      $_db,
      $_db.audioPlaylists,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_playlistIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$AudioPlaylistEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $AudioPlaylistEntriesTable> {
  $$AudioPlaylistEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get trackUri => $composableBuilder(
    column: $table.trackUri,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get artist => $composableBuilder(
    column: $table.artist,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortIndex => $composableBuilder(
    column: $table.sortIndex,
    builder: (column) => ColumnFilters(column),
  );

  $$AudioPlaylistsTableFilterComposer get playlistId {
    final $$AudioPlaylistsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.playlistId,
      referencedTable: $db.audioPlaylists,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AudioPlaylistsTableFilterComposer(
            $db: $db,
            $table: $db.audioPlaylists,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AudioPlaylistEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $AudioPlaylistEntriesTable> {
  $$AudioPlaylistEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get trackUri => $composableBuilder(
    column: $table.trackUri,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get artist => $composableBuilder(
    column: $table.artist,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortIndex => $composableBuilder(
    column: $table.sortIndex,
    builder: (column) => ColumnOrderings(column),
  );

  $$AudioPlaylistsTableOrderingComposer get playlistId {
    final $$AudioPlaylistsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.playlistId,
      referencedTable: $db.audioPlaylists,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AudioPlaylistsTableOrderingComposer(
            $db: $db,
            $table: $db.audioPlaylists,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AudioPlaylistEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $AudioPlaylistEntriesTable> {
  $$AudioPlaylistEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get trackUri =>
      $composableBuilder(column: $table.trackUri, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get artist =>
      $composableBuilder(column: $table.artist, builder: (column) => column);

  GeneratedColumn<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sortIndex =>
      $composableBuilder(column: $table.sortIndex, builder: (column) => column);

  $$AudioPlaylistsTableAnnotationComposer get playlistId {
    final $$AudioPlaylistsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.playlistId,
      referencedTable: $db.audioPlaylists,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AudioPlaylistsTableAnnotationComposer(
            $db: $db,
            $table: $db.audioPlaylists,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AudioPlaylistEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AudioPlaylistEntriesTable,
          AudioPlaylistEntryRow,
          $$AudioPlaylistEntriesTableFilterComposer,
          $$AudioPlaylistEntriesTableOrderingComposer,
          $$AudioPlaylistEntriesTableAnnotationComposer,
          $$AudioPlaylistEntriesTableCreateCompanionBuilder,
          $$AudioPlaylistEntriesTableUpdateCompanionBuilder,
          (AudioPlaylistEntryRow, $$AudioPlaylistEntriesTableReferences),
          AudioPlaylistEntryRow,
          PrefetchHooks Function({bool playlistId})
        > {
  $$AudioPlaylistEntriesTableTableManager(
    _$AppDatabase db,
    $AudioPlaylistEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AudioPlaylistEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AudioPlaylistEntriesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$AudioPlaylistEntriesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> playlistId = const Value.absent(),
                Value<String> trackUri = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String?> artist = const Value.absent(),
                Value<int> durationMs = const Value.absent(),
                Value<int> sortIndex = const Value.absent(),
              }) => AudioPlaylistEntriesCompanion(
                id: id,
                playlistId: playlistId,
                trackUri: trackUri,
                title: title,
                artist: artist,
                durationMs: durationMs,
                sortIndex: sortIndex,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int playlistId,
                required String trackUri,
                required String title,
                Value<String?> artist = const Value.absent(),
                Value<int> durationMs = const Value.absent(),
                required int sortIndex,
              }) => AudioPlaylistEntriesCompanion.insert(
                id: id,
                playlistId: playlistId,
                trackUri: trackUri,
                title: title,
                artist: artist,
                durationMs: durationMs,
                sortIndex: sortIndex,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $AudioPlaylistEntriesTable,
                    AudioPlaylistEntryRow
                  >(table),
                  $$AudioPlaylistEntriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({playlistId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (playlistId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.playlistId,
                                referencedTable:
                                    $$AudioPlaylistEntriesTableReferences
                                        ._playlistIdTable(db),
                                referencedColumn:
                                    $$AudioPlaylistEntriesTableReferences
                                        ._playlistIdTable(db)
                                        .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$AudioPlaylistEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AudioPlaylistEntriesTable,
      AudioPlaylistEntryRow,
      $$AudioPlaylistEntriesTableFilterComposer,
      $$AudioPlaylistEntriesTableOrderingComposer,
      $$AudioPlaylistEntriesTableAnnotationComposer,
      $$AudioPlaylistEntriesTableCreateCompanionBuilder,
      $$AudioPlaylistEntriesTableUpdateCompanionBuilder,
      (AudioPlaylistEntryRow, $$AudioPlaylistEntriesTableReferences),
      AudioPlaylistEntryRow,
      PrefetchHooks Function({bool playlistId})
    >;
typedef $$ConversionRecordsTableCreateCompanionBuilder =
    ConversionRecordsCompanion Function({
      Value<int> id,
      required String sourceName,
      Value<String?> outputRelativePath,
      required String format,
      Value<int?> bitrateKbps,
      Value<int?> sampleRate,
      required String status,
      Value<String?> errorMessage,
      Value<int?> elapsedMs,
      required DateTime createdAt,
    });
typedef $$ConversionRecordsTableUpdateCompanionBuilder =
    ConversionRecordsCompanion Function({
      Value<int> id,
      Value<String> sourceName,
      Value<String?> outputRelativePath,
      Value<String> format,
      Value<int?> bitrateKbps,
      Value<int?> sampleRate,
      Value<String> status,
      Value<String?> errorMessage,
      Value<int?> elapsedMs,
      Value<DateTime> createdAt,
    });

class $$ConversionRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $ConversionRecordsTable> {
  $$ConversionRecordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceName => $composableBuilder(
    column: $table.sourceName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get outputRelativePath => $composableBuilder(
    column: $table.outputRelativePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get format => $composableBuilder(
    column: $table.format,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get bitrateKbps => $composableBuilder(
    column: $table.bitrateKbps,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sampleRate => $composableBuilder(
    column: $table.sampleRate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get errorMessage => $composableBuilder(
    column: $table.errorMessage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get elapsedMs => $composableBuilder(
    column: $table.elapsedMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ConversionRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $ConversionRecordsTable> {
  $$ConversionRecordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceName => $composableBuilder(
    column: $table.sourceName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get outputRelativePath => $composableBuilder(
    column: $table.outputRelativePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get format => $composableBuilder(
    column: $table.format,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get bitrateKbps => $composableBuilder(
    column: $table.bitrateKbps,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sampleRate => $composableBuilder(
    column: $table.sampleRate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get errorMessage => $composableBuilder(
    column: $table.errorMessage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get elapsedMs => $composableBuilder(
    column: $table.elapsedMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ConversionRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ConversionRecordsTable> {
  $$ConversionRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get sourceName => $composableBuilder(
    column: $table.sourceName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get outputRelativePath => $composableBuilder(
    column: $table.outputRelativePath,
    builder: (column) => column,
  );

  GeneratedColumn<String> get format =>
      $composableBuilder(column: $table.format, builder: (column) => column);

  GeneratedColumn<int> get bitrateKbps => $composableBuilder(
    column: $table.bitrateKbps,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sampleRate => $composableBuilder(
    column: $table.sampleRate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get errorMessage => $composableBuilder(
    column: $table.errorMessage,
    builder: (column) => column,
  );

  GeneratedColumn<int> get elapsedMs =>
      $composableBuilder(column: $table.elapsedMs, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$ConversionRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ConversionRecordsTable,
          ConversionRecordRow,
          $$ConversionRecordsTableFilterComposer,
          $$ConversionRecordsTableOrderingComposer,
          $$ConversionRecordsTableAnnotationComposer,
          $$ConversionRecordsTableCreateCompanionBuilder,
          $$ConversionRecordsTableUpdateCompanionBuilder,
          (
            ConversionRecordRow,
            BaseReferences<
              _$AppDatabase,
              $ConversionRecordsTable,
              ConversionRecordRow
            >,
          ),
          ConversionRecordRow,
          PrefetchHooks Function()
        > {
  $$ConversionRecordsTableTableManager(
    _$AppDatabase db,
    $ConversionRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ConversionRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ConversionRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ConversionRecordsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> sourceName = const Value.absent(),
                Value<String?> outputRelativePath = const Value.absent(),
                Value<String> format = const Value.absent(),
                Value<int?> bitrateKbps = const Value.absent(),
                Value<int?> sampleRate = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> errorMessage = const Value.absent(),
                Value<int?> elapsedMs = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => ConversionRecordsCompanion(
                id: id,
                sourceName: sourceName,
                outputRelativePath: outputRelativePath,
                format: format,
                bitrateKbps: bitrateKbps,
                sampleRate: sampleRate,
                status: status,
                errorMessage: errorMessage,
                elapsedMs: elapsedMs,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String sourceName,
                Value<String?> outputRelativePath = const Value.absent(),
                required String format,
                Value<int?> bitrateKbps = const Value.absent(),
                Value<int?> sampleRate = const Value.absent(),
                required String status,
                Value<String?> errorMessage = const Value.absent(),
                Value<int?> elapsedMs = const Value.absent(),
                required DateTime createdAt,
              }) => ConversionRecordsCompanion.insert(
                id: id,
                sourceName: sourceName,
                outputRelativePath: outputRelativePath,
                format: format,
                bitrateKbps: bitrateKbps,
                sampleRate: sampleRate,
                status: status,
                errorMessage: errorMessage,
                elapsedMs: elapsedMs,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ConversionRecordsTable, ConversionRecordRow>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $ConversionRecordsTable,
                    ConversionRecordRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ConversionRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ConversionRecordsTable,
      ConversionRecordRow,
      $$ConversionRecordsTableFilterComposer,
      $$ConversionRecordsTableOrderingComposer,
      $$ConversionRecordsTableAnnotationComposer,
      $$ConversionRecordsTableCreateCompanionBuilder,
      $$ConversionRecordsTableUpdateCompanionBuilder,
      (
        ConversionRecordRow,
        BaseReferences<
          _$AppDatabase,
          $ConversionRecordsTable,
          ConversionRecordRow
        >,
      ),
      ConversionRecordRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$WatchProgressEntriesTableTableManager get watchProgressEntries =>
      $$WatchProgressEntriesTableTableManager(_db, _db.watchProgressEntries);
  $$UrlHistoryEntriesTableTableManager get urlHistoryEntries =>
      $$UrlHistoryEntriesTableTableManager(_db, _db.urlHistoryEntries);
  $$M3uPlaylistsTableTableManager get m3uPlaylists =>
      $$M3uPlaylistsTableTableManager(_db, _db.m3uPlaylists);
  $$M3uChannelsTableTableManager get m3uChannels =>
      $$M3uChannelsTableTableManager(_db, _db.m3uChannels);
  $$FavoriteChannelsTableTableManager get favoriteChannels =>
      $$FavoriteChannelsTableTableManager(_db, _db.favoriteChannels);
  $$RecentChannelsTableTableManager get recentChannels =>
      $$RecentChannelsTableTableManager(_db, _db.recentChannels);
  $$AudioLibraryItemsTableTableManager get audioLibraryItems =>
      $$AudioLibraryItemsTableTableManager(_db, _db.audioLibraryItems);
  $$AudioPlaylistsTableTableManager get audioPlaylists =>
      $$AudioPlaylistsTableTableManager(_db, _db.audioPlaylists);
  $$AudioPlaylistEntriesTableTableManager get audioPlaylistEntries =>
      $$AudioPlaylistEntriesTableTableManager(_db, _db.audioPlaylistEntries);
  $$ConversionRecordsTableTableManager get conversionRecords =>
      $$ConversionRecordsTableTableManager(_db, _db.conversionRecords);
}
