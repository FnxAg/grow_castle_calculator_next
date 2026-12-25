import 'dart:convert';

import 'package:grow_castle_calculator_next/data/store/user_data_repository.dart';
import 'package:grow_castle_calculator_next/model/userdata/user_data.dart';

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

class ArchiveContents {
  ArchiveContents({
    required this.formatVersion,
    required this.exportedAt,
    required this.appVersion,
    required this.users,
    required this.currentUsername,
    required this.appMeta,
    required this.itemRules,
  });

  final int formatVersion;
  final DateTime? exportedAt;
  final String? appVersion;

  /// 归一化用户名 -> 用户数据与游戏轨迹
  final Map<String, UserTransfer>? users;

  /// 归档时选中的当前用户名
  final String? currentUsername;
  final Map<String, dynamic>? appMeta;
  final Map<String, dynamic>? itemRules;

  int get userCount => users?.length ?? 0;

  /// 游戏轨迹记录数
  int get trackRecordCount =>
      users?.values.fold<int>(0, (sum, user) => sum + user.trackRecordCount) ??
      0;
}

/// 单一 UTF-8 JSON 文件，schema v3：
/// ```json
/// {
///   "formatVersion": 3, "appVersion": "1.9.0", "exportedAt": "...",
///   "data": {
///     "users": [
///       { "data": { ...用户数据... }, "gameTrack": [...] }
///     ],
///     "currentUsername": "xxx",
///     "appMeta":  { ...非 webdav* 键... },
///     "itemRules": { "rules": "[...]" }
///   }
/// }
/// ```
/// 用户以归一化用户名为逻辑标识，不携带本地 userId。
/// v1/v2 的 `data.userData`（按数字 id 存放）与 `data.userMeta` 仍可读取。
abstract final class DataArchive {
  static const int formatVersion = 3;

  /// 编码时从 app_meta 排除的键前缀
  static const String appConfigExcludePrefix = 'webdav';

  static const String _legacyTrackPrefix = 'user_';

  /// 把用户可移植数据与其它 box 快照编码为完整归档 map
  static Map<String, dynamic> encode({
    required List<UserTransfer> users,
    required String? currentUsername,
    required Map<Object?, dynamic> appMetaBox,
    required Map<Object?, dynamic> itemRulesBox,
    DateTime? now,
    String? appVersion,
  }) {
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
        'users': [
          for (final user in users)
            {
              'data': _jsonSafe(user.data),
              'gameTrack': _jsonSafe(user.gameTrack),
            },
        ],
        'currentUsername': ?currentUsername,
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

    final List<UserTransfer> transfers;
    String? currentUsername;

    if (version >= 3) {
      currentUsername = data['currentUsername']?.toString();
      transfers = _decodeUsersV3(data['users']);
    } else {
      final legacy = _decodeUsersLegacy(data);
      transfers = legacy.transfers;
      currentUsername = legacy.currentUsername;
    }

    final users = <String, UserTransfer>{};
    for (final transfer in transfers) {
      users[transfer.normalizedUsername] = transfer;
    }

    return ArchiveContents(
      formatVersion: version,
      exportedAt: DateTime.tryParse(root['exportedAt']?.toString() ?? ''),
      appVersion: root['appVersion']?.toString(),
      users: users.isEmpty ? null : users,
      currentUsername: currentUsername,
      appMeta: _parseSection(data['appMeta']),
      itemRules: _parseSection(data['itemRules']),
    );
  }

  static List<UserTransfer> _decodeUsersV3(Object? rawUsers) {
    if (rawUsers is! List) return const [];
    final transfers = <UserTransfer>[];
    for (final raw in rawUsers) {
      if (raw is! Map) continue;
      final entry = Map<String, dynamic>.from(raw);
      final rawUserData = entry['data'];
      if (rawUserData is! Map) continue;
      final rawTrack = entry['gameTrack'];
      transfers.add(
        UserTransfer(
          data: _migrateUserData(Map<String, dynamic>.from(rawUserData)),
          gameTrack: rawTrack is List
              ? List<dynamic>.from(rawTrack)
              : <dynamic>[],
        ),
      );
    }
    return transfers;
  }

  /// v1/v2 按数字 id 存放用户，这里还原成用户名逻辑标识
  static ({List<UserTransfer> transfers, String? currentUsername})
  _decodeUsersLegacy(Map<String, dynamic> data) {
    final legacyTracks = <int, List<dynamic>>{};
    // v1 将 gameTrack 单独按 user_<id> 存放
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

    final legacyUsers = <int, UserTransfer>{};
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
        final migrated = _migrateUserData(userMap);
        if (key == UserDataRepository.defaultUserId) {
          migrated['isDefault'] = true;
        }
        legacyUsers[key] = UserTransfer(
          data: migrated,
          gameTrack: track,
        );
      }
    }

    final ids = legacyUsers.keys.toList()..sort();
    final transfers = [for (final id in ids) legacyUsers[id]!];

    String? currentUsername;
    final rawUserMeta = data['userMeta'];
    if (rawUserMeta is Map) {
      final rawCurrent = Map<String, dynamic>.from(rawUserMeta)['currentUserId'];
      final currentId = rawCurrent is num
          ? rawCurrent.toInt()
          : int.tryParse(rawCurrent?.toString() ?? '');
      final current = currentId == null ? null : legacyUsers[currentId];
      if (current != null) {
        currentUsername = UserData.fromJson(current.data).username;
      }
    }
    return (transfers: transfers, currentUsername: currentUsername);
  }

  static Map<String, dynamic> _migrateUserData(Map<String, dynamic> data) {
    if (!UserData.isOutdated(data)) return data;
    return UserData.migrate(data);
  }

  static Map<String, dynamic>? _parseSection(Object? raw) {
    return raw is Map ? Map<String, dynamic>.from(raw) : null;
  }
}
