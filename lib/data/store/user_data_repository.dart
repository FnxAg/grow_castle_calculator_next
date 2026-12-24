/// 用户数据的 Hive 网关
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

class UserDataRepository {
  static const String usersBoxName = 'user_data';
  static const String metaBoxName = 'user_meta';
  static const String metaCurrentUserIdKey = 'currentUserId';
  static const String metaNextUserIdKey = 'nextUserId';

  /// box 在构造时解析
  final Box _usersBox = Hive.box(usersBoxName);
  final Box _metaBox = Hive.box(metaBoxName);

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
      // 默认用户固定名
      if (key == 0 && user.username != UserData.defaultUsername) {
        user = user.copyWith(username: UserData.defaultUsername);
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
      final defaultUser = UserData(username: UserData.defaultUsername);
      writeUser(0, defaultUser);
      writeMeta(currentUserId: 0, nextUserId: 1);
      return UserSnapshot(
        users: {0: defaultUser},
        currentUserId: 0,
        nextUserId: 1,
      );
    }

    final savedNextUserId = _metaBox.get(metaNextUserIdKey);
    final nextUserId = savedNextUserId is int
        ? savedNextUserId
        : users.keys.reduce((a, b) => a > b ? a : b) + 1;

    final savedCurrentUserId = _metaBox.get(metaCurrentUserIdKey);
    final currentUserId =
        savedCurrentUserId is int && users.containsKey(savedCurrentUserId)
            ? savedCurrentUserId
            : users.containsKey(0)
                ? 0
                : users.keys.first;

    return UserSnapshot(
      users: users,
      currentUserId: currentUserId,
      nextUserId: nextUserId,
    );
  }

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

  /// 写入单个用户（key = userId）
  void writeUser(int userId, UserData data) {
    _usersBox.put(userId, data.toJson());
  }

  /// 删除单个用户
  void deleteUser(int userId) {
    _usersBox.delete(userId);
  }

  /// 写入 currentUserId / nextUserId
  void writeMeta({required int currentUserId, required int nextUserId}) {
    _metaBox.put(metaCurrentUserIdKey, currentUserId);
    _metaBox.put(metaNextUserIdKey, nextUserId);
  }
}
