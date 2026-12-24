import 'dart:convert';

enum ArchiveError {
  /// JSON 解析失败
  invalidJson,

  /// 结构错误
  invalid,

  /// 缺少版本信息
  missingVersion,

  /// 由更新版本的应用创建
  newerVersion,

  /// 未知版本号
  unsupportedVersion,

  /// 缺少数据内容
  missingData,
}

class DataArchiveException implements Exception {
  const DataArchiveException(this.error);

  final ArchiveError error;

  @override
  String toString() => 'DataArchiveException(${error.name})';
}

/// 归档中的单个用户：用户数据 + 对应游戏轨迹
class ArchiveUser {
  ArchiveUser({
    required this.id,
    required this.data,
    required this.gameTrack,
  });

  /// 归档中的用户编号
  final int id;

  /// UserData JSON 数据（不含 gameTrack）
  final Map<String, dynamic> data;

  /// 该用户的游戏轨迹记录
  final List<dynamic> gameTrack;

  String get username => data['username']?.toString() ?? '';

  int get trackRecordCount => gameTrack.length;
}

class ArchiveContents {
  ArchiveContents({
    required this.formatVersion,
    required this.exportedAt,
    required this.appVersion,
    required this.users,
    required this.userMeta,
    required this.appMeta,
    required this.itemRules,
  });

  final int formatVersion;
  final DateTime? exportedAt;
  final String? appVersion;

  /// 用户数据（含各自的 gameTrack）
  final Map<int, ArchiveUser>? users;
  final Map<String, dynamic>? userMeta;
  final Map<String, dynamic>? appMeta;
  final Map<String, dynamic>? itemRules;

  int get userCount => users?.length ?? 0;

  /// 游戏轨迹记录数
  int get trackRecordCount =>
      users?.values.fold<int>(0, (sum, user) => sum + user.trackRecordCount) ??
      0;
}

/// 单一 UTF-8 JSON 文件，schema v2：
/// ```json
/// {
///   "formatVersion": 2, "appVersion": "1.8.10", "exportedAt": "...",
///   "data": {
///     "userData":  { "0": {...用户数据..., "gameTrack": [...]} },
///     "userMeta":  { "currentUserId": 0, "nextUserId": 2 },
///     "appMeta":   { ...非 webdav* 键... },
///     "itemRules": { "rules": "[...]" }
///   }
/// }
/// ```
/// v1 的 `data.gameTrack`（按 `user_<id>` 单独存放）在读取时会并入对应用户。
abstract final class DataArchive {
  static const int formatVersion = 2;

  /// 编码时从 app_meta 排除的键前缀
  static const String appConfigExcludePrefix = 'webdav';

  static const String _legacyTrackPrefix = 'user_';

  /// 把 Hive box 快照编码为完整归档 map
  static Map<String, dynamic> encode({
    required Map<Object?, dynamic> userDataBox,
    required Map<Object?, dynamic> userMetaBox,
    required Map<Object?, dynamic> appMetaBox,
    required Map<Object?, dynamic> itemRulesBox,
    required Map<Object?, dynamic> gameTrackBox,
    DateTime? now,
    String? appVersion,
  }) {
    final userData = <String, dynamic>{};
    userDataBox.forEach((key, value) {
      if (key is int && value is Map) {
        final entry = Map<String, dynamic>.from(_jsonSafe(value) as Map);
        final tracks = gameTrackBox['$_legacyTrackPrefix$key'];
        entry['gameTrack'] = tracks is List ? _jsonSafe(tracks) : <dynamic>[];
        userData['$key'] = entry;
      }
    });

    final appMeta = <String, dynamic>{};
    appMetaBox.forEach((key, value) {
      if (key is String && !key.startsWith(appConfigExcludePrefix)) {
        appMeta[key] = value;
      }
    });

    final archive = <String, dynamic>{
      'formatVersion': formatVersion,
      'appName': 'gcc_next',
      'appVersion': ?appVersion,
      'exportedAt': (now ?? DateTime.now()).toUtc().toIso8601String(),
      'data': {
        'userData': userData,
        'userMeta': Map<String, dynamic>.from(userMetaBox),
        'appMeta': appMeta,
        'itemRules': Map<String, dynamic>.from(itemRulesBox),
      },
    };
    return _jsonSafe(archive) as Map<String, dynamic>;
  }

  static Object? _jsonSafe(Object? value) {
    if (value is Map) {
      return {
        for (final entry in value.entries)
          entry.key.toString(): _jsonSafe(entry.value),
      };
    }
    if (value is List) {
      return [for (final item in value) _jsonSafe(item)];
    }
    return value;
  }

  static ArchiveContents decode(String text) {
    Object? decoded;
    try {
      decoded = jsonDecode(text);
    } on FormatException {
      throw const DataArchiveException(ArchiveError.invalidJson);
    }
    if (decoded is! Map) {
      throw const DataArchiveException(ArchiveError.invalid);
    }
    final root = Map<String, dynamic>.from(decoded);

    final version = root['formatVersion'];
    if (version is! int) {
      throw const DataArchiveException(ArchiveError.missingVersion);
    }
    if (version > formatVersion) {
      throw const DataArchiveException(ArchiveError.newerVersion);
    }
    if (version < 1) {
      throw const DataArchiveException(ArchiveError.unsupportedVersion);
    }

    final rawData = root['data'];
    if (rawData is! Map) {
      throw const DataArchiveException(ArchiveError.missingData);
    }
    final data = Map<String, dynamic>.from(rawData);

    // v1 将 gameTrack 单独按 user_<id> 存放
    final legacyTracks = <int, List<dynamic>>{};
    final rawLegacyTrack = data['gameTrack'];
    if (rawLegacyTrack is Map) {
      for (final entry in Map<String, dynamic>.from(rawLegacyTrack).entries) {
        if (!entry.key.startsWith(_legacyTrackPrefix)) continue;
        final id = int.tryParse(
          entry.key.substring(_legacyTrackPrefix.length),
        );
        if (id != null && entry.value is List) {
          legacyTracks[id] = List<dynamic>.from(entry.value as List);
        }
      }
    }

    final users = <int, ArchiveUser>{};
    final rawUserData = data['userData'];
    if (rawUserData is Map) {
      for (final entry in Map<String, dynamic>.from(rawUserData).entries) {
        final key = int.tryParse(entry.key);
        if (key == null || entry.value is! Map) continue;
        final userMap = Map<String, dynamic>.from(entry.value as Map);
        final rawTrack = userMap.remove('gameTrack');
        final track = rawTrack is List
            ? List<dynamic>.from(rawTrack)
            : (legacyTracks[key] ?? <dynamic>[]);
        users[key] = ArchiveUser(id: key, data: userMap, gameTrack: track);
      }
    }

    Map<String, dynamic>? userMeta;
    final rawUserMeta = data['userMeta'];
    if (rawUserMeta is Map) {
      userMeta = Map<String, dynamic>.from(rawUserMeta);
      final maxKey = users.isEmpty
          ? -1
          : users.keys.reduce((a, b) => a > b ? a : b);
      final rawNext = userMeta[_metaNextUserIdKey];
      final next = rawNext is num
          ? rawNext.toInt()
          : int.tryParse(rawNext?.toString() ?? '');
      if (next != null) {
        userMeta[_metaNextUserIdKey] = next > maxKey + 1 ? next : maxKey + 1;
      }
    }

    return ArchiveContents(
      formatVersion: version,
      exportedAt: DateTime.tryParse(root['exportedAt']?.toString() ?? ''),
      appVersion: root['appVersion']?.toString(),
      users: users.isEmpty ? null : users,
      userMeta: userMeta,
      appMeta: _parseSection(data['appMeta']),
      itemRules: _parseSection(data['itemRules']),
    );
  }

  static const String _metaNextUserIdKey = 'nextUserId';

  static Map<String, dynamic>? _parseSection(Object? raw) {
    return raw is Map ? Map<String, dynamic>.from(raw) : null;
  }
}
