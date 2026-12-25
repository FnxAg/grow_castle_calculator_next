/// 用户数据的 Hive 网关：用户相关 box 名、key 构造、id 分配与增删改的唯一解释处
library;

import 'package:grow_castle_calculator_next/core/calc/wave_speed.dart';
import 'package:grow_castle_calculator_next/model/userdata/user_data.dart';
import 'package:hive_ce_flutter/hive_ce_flutter.dart';

/// 一次全量读取的结果
class UserSnapshot {
  const UserSnapshot({
    required this.users,
    required this.currentUserId,
    required this.nextUserId,
  });

  /// userId -> 用户数据
  final Map<int, UserData> users;

  /// 当前用户 id
  final int currentUserId;

  /// 下一个可分配的用户 id
  final int nextUserId;
}

/// 单个用户的可移植数据：UserData JSON + 游戏轨迹（不含本地 id）
class UserTransfer {
  const UserTransfer({required this.data, required this.gameTrack});

  final Map<String, dynamic> data;
  final List<dynamic> gameTrack;

  String get username =>
      data['username']?.toString() ?? UserData.defaultUsername;

  String get normalizedUsername => UserData.normalizeName(username);

  bool get isDefault => data['isDefault'] == true;

  int get trackRecordCount => gameTrack.length;
}

class UserDataRepository {
  static const String usersBoxName = 'user_data';
  static const String metaBoxName = 'user_meta';
  static const String gameTrackBoxName = 'game_track';
  static const String metaCurrentUserIdKey = 'currentUserId';
  static const String metaNextUserIdKey = 'nextUserId';

  /// 默认用户固定 id
  static const int defaultUserId = 0;

  /// 用户游戏轨迹在 game_track box 中的 key
  static String gameTrackKey(int userId) => 'user_$userId';

  final Box _usersBox = Hive.box(usersBoxName);
  final Box _metaBox = Hive.box(metaBoxName);
  final Box _trackBox = Hive.box(gameTrackBoxName);

  /// 全量读取所有用户，并完成 schema 迁移与两个 meta 键的兜底
  UserSnapshot readAll() {
    final users = <int, UserData>{};

    for (final key in _usersBox.keys) {
      final rawValue = _usersBox.get(key);
      if (key is! int || rawValue is! Map) continue;
      var raw = _toJsonMap(rawValue);
      var dirty = false;
      // 旧版本数据缺少新字段，逐级迁移并一次性写回磁盘
      if (UserData.isOutdated(raw)) {
        raw = UserData.migrate(raw);
        dirty = true;
      }
      var user = UserData.fromJson(raw);
      // 默认用户固定 id、固定名与显式标记
      final isDefault = key == defaultUserId;
      if (user.isDefault != isDefault ||
          (isDefault && user.username != UserData.defaultUsername)) {
        user = user.copyWith(
          username: isDefault ? UserData.defaultUsername : user.username,
          isDefault: isDefault,
        );
        dirty = true;
      }
      // FAB 下金挂收益固定为 0
      if (user.waveStatus == WaveStatus.fab && user.gabBonus != 0.0) {
        user = user.copyWith(gabBonus: 0.0);
        dirty = true;
      }
      if (dirty) _usersBox.put(key, user.toJson());
      users[key] = user;
    }

    if (users.isEmpty) {
      // 空库兜底时，建 0 号默认用户并落盘
      final defaultUser = UserData(
        username: UserData.defaultUsername,
        isDefault: true,
      );
      writeUser(defaultUserId, defaultUser);
      writeMeta(currentUserId: defaultUserId, nextUserId: defaultUserId + 1);
      return UserSnapshot(
        users: {defaultUserId: defaultUser},
        currentUserId: defaultUserId,
        nextUserId: defaultUserId + 1,
      );
    }

    final maxId = _maxUserIdFromKeys(users.keys);
    final savedNext = _metaBox.get(metaNextUserIdKey);
    final nextUserId =
        savedNext is int && savedNext > maxId ? savedNext : maxId + 1;

    final savedCurrentUserId = _metaBox.get(metaCurrentUserIdKey);
    final currentUserId =
        savedCurrentUserId is int && users.containsKey(savedCurrentUserId)
            ? savedCurrentUserId
            : users.containsKey(defaultUserId)
                ? defaultUserId
                : users.keys.first;

    return UserSnapshot(
      users: users,
      currentUserId: currentUserId,
      nextUserId: nextUserId,
    );
  }

  /// 读取全部用户的可移植快照（导出用，按 userId 升序）
  List<UserTransfer> exportTransfers() {
    final snapshot = readAll();
    final ids = snapshot.users.keys.toList()..sort();
    return [
      for (final id in ids)
        UserTransfer(
          data: snapshot.users[id]!.toJson(),
          gameTrack: _readTrack(id),
        ),
    ];
  }

  /// 合并导入：同归一化用户名覆盖本地用户，其余分配新 id
  Future<void> mergeTransfers(Iterable<UserTransfer> transfers) async {
    final existingIds = <String, int>{};
    final defaultNormalized = UserData.normalizeName(UserData.defaultUsername);
    for (final key in _usersBox.keys) {
      if (key is! int) continue;
      final value = _usersBox.get(key);
      if (value is! Map) continue;
      final normalized = key == defaultUserId
          ? defaultNormalized
          : _storedUsername(value);
      if (!existingIds.containsKey(normalized) || key == defaultUserId) {
        existingIds[normalized] = key;
      }
    }

    var nextUserId = _readNextUserId();
    final newUsers = <int, Map<String, dynamic>>{};
    final newTracks = <String, dynamic>{};
    final clearedTracks = <String>{};

    for (final transfer in transfers) {
      final parsed = _parseTransfer(transfer);
      final normalized = UserData.normalizeName(parsed.username);
      final existingId = existingIds[normalized];
      final targetId = existingId ??
          (normalized == defaultNormalized &&
                  !existingIds.containsValue(defaultUserId)
              ? defaultUserId
              : nextUserId++);
      existingIds[normalized] = targetId;
      if (targetId >= nextUserId) nextUserId = targetId + 1;
      final isDefault = targetId == defaultUserId;
      final user = parsed.copyWith(
        username: isDefault ? UserData.defaultUsername : parsed.username,
        isDefault: isDefault,
      );
      newUsers[targetId] = user.toJson();
      final trackKey = gameTrackKey(targetId);
      if (transfer.gameTrack.isNotEmpty) {
        newTracks[trackKey] = transfer.gameTrack;
        clearedTracks.remove(trackKey);
      } else if (existingId != null) {
        newTracks.remove(trackKey);
        clearedTracks.add(trackKey);
      }
    }

    if (newUsers.isEmpty) return;
    await _usersBox.putAll(newUsers);
    for (final key in clearedTracks) {
      await _trackBox.delete(key);
    }
    if (newTracks.isNotEmpty) {
      await _trackBox.putAll(newTracks);
    }
    await _metaBox.put(metaNextUserIdKey, nextUserId);
  }

  /// 覆盖恢复：清空后按遍历顺序重新分配 id，默认用户固定 [defaultUserId]
  Future<void> replaceTransfers(
    List<UserTransfer> transfers, {
    String? currentUsername,
  }) async {
    await _usersBox.clear();
    await _trackBox.clear();

    final newUsers = <int, Map<String, dynamic>>{};
    final newTracks = <String, dynamic>{};
    final defaultNormalized = UserData.normalizeName(UserData.defaultUsername);
    final currentNormalized = currentUsername == null
        ? null
        : UserData.normalizeName(currentUsername);
    var nextUserId = defaultUserId + 1;
    var hasDefault = false;
    int? currentId;

    for (final transfer in transfers) {
      final parsed = _parseTransfer(transfer);
      final normalized = UserData.normalizeName(parsed.username);
      final isDefault =
          !hasDefault && (parsed.isDefault || normalized == defaultNormalized);
      final id = isDefault ? defaultUserId : nextUserId++;
      if (isDefault) hasDefault = true;
      final user = parsed.copyWith(
        username: isDefault ? UserData.defaultUsername : parsed.username,
        isDefault: isDefault,
      );
      newUsers[id] = user.toJson();
      if (transfer.gameTrack.isNotEmpty) {
        newTracks[gameTrackKey(id)] = transfer.gameTrack;
      }
      if (normalized == currentNormalized) currentId = id;
    }

    if (newUsers.isNotEmpty) await _usersBox.putAll(newUsers);
    if (newTracks.isNotEmpty) await _trackBox.putAll(newTracks);
    await _metaBox.put(metaNextUserIdKey, nextUserId);
    if (currentId != null) {
      await _metaBox.put(metaCurrentUserIdKey, currentId);
    } else {
      await _metaBox.delete(metaCurrentUserIdKey);
    }
  }

  /// 写入单个用户（key = userId）
  void writeUser(int userId, UserData data) {
    _usersBox.put(userId, data.toJson());
  }

  /// 删除用户及其游戏轨迹
  Future<void> deleteUser(int userId) async {
    await _usersBox.delete(userId);
    await _trackBox.delete(gameTrackKey(userId));
  }

  /// 写入 currentUserId / nextUserId
  void writeMeta({required int currentUserId, required int nextUserId}) {
    _metaBox.put(metaCurrentUserIdKey, currentUserId);
    _metaBox.put(metaNextUserIdKey, nextUserId);
  }

  List<dynamic> _readTrack(int userId) {
    final raw = _trackBox.get(gameTrackKey(userId));
    return raw is List ? List<dynamic>.from(raw) : <dynamic>[];
  }

  /// 解析可移植数据并补齐版本迁移
  static UserData _parseTransfer(UserTransfer transfer) {
    var data = Map<String, dynamic>.from(transfer.data);
    if (UserData.isOutdated(data)) {
      data = UserData.migrate(data);
    }
    return UserData.fromJson(data);
  }

  /// 下一个可分配 id，保证大于所有现存 key 且不占用默认用户 id
  int _readNextUserId() {
    final maxKey = _maxUserIdFromKeys(_usersBox.keys);
    final saved = _metaBox.get(metaNextUserIdKey);
    if (saved is int && saved > maxKey) return saved;
    return maxKey + 1;
  }

  static int _maxUserIdFromKeys(Iterable<Object?> keys) =>
      keys.whereType<int>().fold<int>(
        defaultUserId,
        (max, key) => key > max ? key : max,
      );

  static String _storedUsername(Map raw) => UserData.normalizeName(
    raw['username']?.toString() ?? UserData.defaultUsername,
  );

  /// Hive 读出的嵌套 Map 类型为 dynamic，递归转为 JSON 期望的键类型
  static Map<String, dynamic> _toJsonMap(Object? value) =>
      _toJsonValue(value) as Map<String, dynamic>;

  static Object? _toJsonValue(Object? value) {
    if (value is Map) {
      return <String, dynamic>{
        for (final entry in value.entries)
          entry.key.toString(): _toJsonValue(entry.value),
      };
    }
    if (value is List) {
      return [for (final entry in value) _toJsonValue(entry)];
    }
    return value;
  }
}
