/// 用户数据的 Riverpod 状态层
///
/// - [userDataRepositoryProvider]：Hive 网关
/// - [usersProvider]：全部用户 + 当前用户 id 的单一原子状态，所有变更入口
/// - [dataVersionProvider]：数据被整体替换时的自增计数
/// - [lastOnlineByUserProvider]：各用户「上次在线」展示串
library;

import 'dart:async';

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:grow_castle_calculator_next/core/calc/gold_income.dart';
import 'package:grow_castle_calculator_next/core/calc/level_spend_gold.dart';
import 'package:grow_castle_calculator_next/core/calc/wave_speed.dart';
import 'package:grow_castle_calculator_next/core/service/api.dart';
import 'package:grow_castle_calculator_next/data/store/app_settings.dart';
import 'package:grow_castle_calculator_next/data/store/game_track.dart';
import 'package:grow_castle_calculator_next/data/store/user_data_repository.dart';
import 'package:grow_castle_calculator_next/data/store/widget_snapshot.dart';
import 'package:grow_castle_calculator_next/model/userdata/user_data.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'user_data_provider.freezed.dart';
part 'user_data_provider.g.dart';

/// Hive 网关
@Riverpod(keepAlive: true)
UserDataRepository userDataRepository(Ref ref) => UserDataRepository();

/// 全部用户 + 当前用户 id + 下一个可分配 id
@freezed
abstract class UsersState with _$UsersState {
  const UsersState._();

  const factory UsersState({
    required Map<int, UserData> users,
    required int currentUserId,
    required int nextUserId,
  }) = _UsersState;

  UserData get currentUser => users[currentUserId]!;

  List<String> get usernames => [for (final u in users.values) u.username];

  /// 按归一化用户名查 id，未找到返回 -1
  int findId(String username) {
    final key = UserData.normalizeName(username);
    var found = -1;
    for (final entry in users.entries) {
      if (UserData.normalizeName(entry.value.username) == key) {
        found = entry.key;
      }
    }
    return found;
  }

  /// 按用户名取用户；未找到返回 null
  UserData? findByUsername(String username) {
    final id = findId(username);
    return id == -1 ? null : users[id];
  }
}

/// 用户数据状态容器
@Riverpod(keepAlive: true)
class Users extends _$Users {
  /// 延迟落盘定时器
  Timer? _saveDebounce;

  @override
  UsersState build() {
    // 取消挂起的延迟保存
    _saveDebounce?.cancel();
    _saveDebounce = null;
    ref.onDispose(() {
      _saveDebounce?.cancel();
      _saveDebounce = null;
    });

    final snapshot = ref.read(userDataRepositoryProvider).readAll();
    return UsersState(
      users: snapshot.users,
      currentUserId: snapshot.currentUserId,
      nextUserId: snapshot.nextUserId,
    );
  }

  /// 延迟落盘
  void _scheduleSave() {
    _saveDebounce?.cancel();
    _saveDebounce = Timer(const Duration(milliseconds: 400), () {
      _saveDebounce = null;
      _persistNow();
    });
  }

  /// 立即落盘并取消待执行的延迟保存
  void flush({bool meta = true, bool widgetSnapshot = true}) {
    _saveDebounce?.cancel();
    _saveDebounce = null;
    _persistNow(meta: meta, widgetSnapshot: widgetSnapshot);
  }

  /// 把当前用户写盘 + 落 meta + 同步桌面小组件快照
  void _persistNow({bool meta = true, bool widgetSnapshot = true}) {
    final s = state;
    final user = s.users[s.currentUserId];
    if (user == null) {
      return;
    }
    final repo = ref.read(userDataRepositoryProvider);
    repo.writeUser(s.currentUserId, user);
    if (meta) _persistMeta();
    if (widgetSnapshot) _writeWidgetSnapshot();
  }

  void _persistMeta() {
    ref
        .read(userDataRepositoryProvider)
        .writeMeta(
          currentUserId: state.currentUserId,
          nextUserId: state.nextUserId,
        );
  }

  /// 同步桌面小组件快照
  void _writeWidgetSnapshot() {
    final s = state;
    final user = s.users[s.currentUserId];
    if (user == null) {
      return;
    }
    WidgetSnapshot.write(
      username: user.username,
      wave: user.wave,
      seasonWave: user.seasonWave,
      lastOnline: ref.read(lastOnlineByUserProvider)[s.currentUserId] ?? '',
      // 默认用户
      isDefault: user.isDefault,
    );
  }

  /// 替换当前用户的数据，[immediate] 决定是否立即落盘
  void _setCurrentUser(UserData updated, {required bool immediate}) {
    final s = state;
    state = s.copyWith(users: {...s.users, s.currentUserId: updated});
    if (immediate) {
      _persistNow();
    } else {
      _scheduleSave();
    }
  }

  /// 重算总金币与派生指标（GP / GP-CN），不落盘
  UserData _recalc(UserData u) {
    var totalGold = 0.0;
    for (final entry in u.unitGold.entries) {
      if (u.applyFlags[entry.key] ?? true) {
        totalGold += entry.value;
      }
    }
    return u.copyWith(
      totalGold: totalGold,
      gp: u.wave > 0 ? calcGp(gold: totalGold, wave: u.wave) : 0.0,
      gpCN: u.wave > 0 ? calcGpCN(gold: totalGold, wave: u.wave) : 0.0,
    );
  }

  /// 把 [id] 加入卡片列表（若已存在则原样返回）
  List<int> _withCard(List<int> cardIds, int id) =>
      cardIds.contains(id) ? cardIds : [...cardIds, id];

  // 当前用户参数

  /// 更新当前用户的单字段参数，未传的字段保持不变
  ///
  /// wave / seasonWave 变化时立即落盘，其余走防抖
  void update({
    GameSpeed? gameSpeed,
    ChronoBonus? chronoBonus,
    bool? horn,
    bool? goldenHorn,
    bool? militaryBandF,
    bool? orcBand,
    DevilHornSkip? devilHornSkip,
    int? infiniteColony,
    double? fabTime,
    double? gabTime,
    double? gabBonus,
    double? tabTime,
    int? icCooldownSkill,
    int? icGoldSkill,
    bool? equipWheel,
    bool? equipWhip,
    bool? seasonColony,
    bool? goldenTree,
    int? wave,
    int? seasonWave,
  }) {
    final u = state.currentUser;
    final next = _recalc(
      u.copyWith(
        gameSpeed: gameSpeed ?? u.gameSpeed,
        chronoBonus: chronoBonus ?? u.chronoBonus,
        horn: horn ?? u.horn,
        goldenHorn: goldenHorn ?? u.goldenHorn,
        militaryBandF: militaryBandF ?? u.militaryBandF,
        orcBand: orcBand ?? u.orcBand,
        devilHornSkip: devilHornSkip ?? u.devilHornSkip,
        infiniteColony: infiniteColony ?? u.infiniteColony,
        fabTime: fabTime ?? u.fabTime,
        gabTime: gabTime ?? u.gabTime,
        gabBonus: gabBonus ?? u.gabBonus,
        tabTime: tabTime ?? u.tabTime,
        icCooldownSkill: icCooldownSkill ?? u.icCooldownSkill,
        icGoldSkill: icGoldSkill ?? u.icGoldSkill,
        equipWheel: equipWheel ?? u.equipWheel,
        equipWhip: equipWhip ?? u.equipWhip,
        seasonColony: seasonColony ?? u.seasonColony,
        goldenTree: goldenTree ?? u.goldenTree,
        wave: wave ?? u.wave,
        seasonWave: seasonWave ?? u.seasonWave,
      ),
    );
    if (next == u) return;
    _setCurrentUser(
      next,
      immediate: next.wave != u.wave || next.seasonWave != u.seasonWave,
    );
  }

  // 当前用户卡片

  void setApplyFlag(int id, bool value) {
    final u = state.currentUser;
    final updated = u.copyWith(
      cardIds: _withCard(u.cardIds, id),
      applyFlags: {...u.applyFlags, id: value},
    );
    _setCurrentUser(_recalc(updated), immediate: false);
  }

  void setTextValue(int id, String value) {
    final u = state.currentUser;
    _setCurrentUser(
      u.copyWith(
        cardIds: _withCard(u.cardIds, id),
        textValues: {...u.textValues, id: value},
      ),
      immediate: false,
    );
  }

  /// 设置等级并同步重算该单位的金币与总金币
  void setNumberValue(int id, String value) {
    final u = state.currentUser;
    final level = value.isEmpty ? 0 : int.tryParse(value) ?? 0;
    final updated = u.copyWith(
      cardIds: _withCard(u.cardIds, id),
      numberValues: {...u.numberValues, id: value},
      unitGold: {...u.unitGold, id: unitLevelSpendGold(level, id)},
    );
    _setCurrentUser(_recalc(updated), immediate: false);
  }

  /// 移除卡片（默认条目 1/2 不允许删除）
  void removeCard(int id) {
    if (id == 1 || id == 2) return;
    final u = state.currentUser;
    final updated = u.copyWith(
      applyFlags: {...u.applyFlags}..remove(id),
      textValues: {...u.textValues}..remove(id),
      numberValues: {...u.numberValues}..remove(id),
      unitGold: {...u.unitGold}..remove(id),
      cardIds: [...u.cardIds]..remove(id),
    );
    _setCurrentUser(_recalc(updated), immediate: false);
  }

  /// 添加新条目（id 自动取当前最大 id + 1）
  void addNewCard({
    String textValue = '',
    String numberValue = '',
    bool applyFlag = true,
  }) {
    final u = state.currentUser;
    final newId = u.cardIds.isEmpty
        ? 1
        : u.cardIds.reduce((a, b) => a > b ? a : b) + 1;
    final level = int.tryParse(numberValue) ?? 0;
    final updated = u.copyWith(
      cardIds: [...u.cardIds, newId],
      applyFlags: {...u.applyFlags, newId: applyFlag},
      textValues: {...u.textValues, newId: textValue},
      numberValues: {...u.numberValues, newId: numberValue},
      unitGold: {...u.unitGold, newId: unitLevelSpendGold(level, newId)},
    );
    _setCurrentUser(_recalc(updated), immediate: false);
  }

  /// 调整卡片顺序
  void reorderCard(int oldIndex, int newIndex) {
    final ids = [...state.currentUser.cardIds];
    final id = ids.removeAt(oldIndex);
    ids.insert(newIndex, id);
    _setCurrentUser(state.currentUser.copyWith(cardIds: ids), immediate: true);
  }

  /// 将联网查询结果一次性写入当前用户的波数与赛季波数
  void applyOnlineQuery(int wave, int seasonWave, {String lastOnline = ''}) {
    if (lastOnline.isNotEmpty) {
      ref
          .read(lastOnlineByUserProvider.notifier)
          .setFor(state.currentUserId, lastOnline);
    }
    final updated = state.currentUser.copyWith(
      wave: wave,
      seasonWave: seasonWave,
    );
    _setCurrentUser(_recalc(updated), immediate: true);
  }

  /// 仅更新「上次在线」展示串（如封禁标记），不修改任何波数数据
  void setLastOnline(String lastOnline) {
    ref
        .read(lastOnlineByUserProvider.notifier)
        .setFor(state.currentUserId, lastOnline);
    // 不走落盘的独立路径，需单独同步小组件快照
    _writeWidgetSnapshot();
  }

  // 多用户增删改切

  /// 设置指定用户的公会
  void setUserGuild(String username, String guild) {
    final userId = state.findId(username);
    if (userId == -1) {
      throw ArgumentError('User not found');
    }
    final user = state.users[userId];
    // 公会名大小写不敏感
    if (user == null ||
        UserData.normalizeName(user.guild) == UserData.normalizeName(guild)) {
      return;
    }
    final updated = user.copyWith(guild: guild);
    state = state.copyWith(users: {...state.users, userId: updated});
    ref.read(userDataRepositoryProvider).writeUser(userId, updated);
  }

  /// 创建新用户
  void createUser(String username, {String guild = ''}) {
    if (username.isEmpty) {
      throw ArgumentError('Username cannot be empty');
    }
    if (state.findId(username) != -1) {
      throw ArgumentError('Username already exists (case-insensitive)');
    }
    final newUserId = state.nextUserId;
    final newUser = UserData(
      username: username,
      cardIds: [1, 2],
      applyFlags: {1: true, 2: true},
      guild: guild,
    );
    state = state.copyWith(
      users: {...state.users, newUserId: newUser},
      nextUserId: newUserId + 1,
    );
    final repo = ref.read(userDataRepositoryProvider);
    repo.writeUser(newUserId, newUser);
    _persistMeta();
  }

  /// 删除用户，默认用户受保护，删除当前用户时回落到默认用户
  void deleteUser(String username) {
    final userId = state.findId(username);
    if (userId == -1) {
      throw ArgumentError('User not found');
    }
    final isDefaultUser = state.users[userId]?.isDefault ?? true;
    if (isDefaultUser || userId == UserDataRepository.defaultUserId) {
      throw ArgumentError('Default user cannot be deleted');
    }
    if (state.currentUserId == userId) {
      resetToDefaultUser();
    } else {
      // 取消挂起的防抖
      _saveDebounce?.cancel();
      _saveDebounce = null;
    }
    state = state.copyWith(users: {...state.users}..remove(userId));
    // 用户数据、游戏轨迹与展示缓存一起清理
    unawaited(ref.read(userDataRepositoryProvider).deleteUser(userId));
    ref.read(lastOnlineByUserProvider.notifier).remove(userId);
    _persistMeta();
  }

  /// 重置为默认用户
  void resetToDefaultUser() {
    _saveDebounce?.cancel();
    _saveDebounce = null;
    var users = state.users;
    if (!users.containsKey(UserDataRepository.defaultUserId)) {
      final defaultUser = UserData(
        username: UserData.defaultUsername,
        isDefault: true,
      );
      users = {...users, UserDataRepository.defaultUserId: defaultUser};
      ref
          .read(userDataRepositoryProvider)
          .writeUser(UserDataRepository.defaultUserId, defaultUser);
    }
    state = state.copyWith(
      users: users,
      currentUserId: UserDataRepository.defaultUserId,
    );
    _persistMeta();
    _writeWidgetSnapshot();
  }

  /// 切换用户
  void switchToUser(String username) {
    if (username.isEmpty) {
      throw ArgumentError('Username cannot be empty');
    }
    final userId = state.findId(username);
    if (userId == -1) {
      throw ArgumentError('User not found');
    }
    if (userId == state.currentUserId) {
      return;
    }
    // 切换前先落盘当前用户；meta 与小组件快照只写切换后的新用户，避免重复写盘
    flush(meta: false, widgetSnapshot: false);
    state = state.copyWith(currentUserId: userId);
    _persistMeta();
    _writeWidgetSnapshot();
  }

  /// 用户名重命名
  void renameUser(String oldUsername, String newUsername) {
    if (newUsername.isEmpty) {
      throw ArgumentError('New username cannot be empty');
    }
    final userId = state.findId(oldUsername);
    if (userId == -1) {
      throw ArgumentError('Old user not found');
    }
    final user = state.users[userId];
    if (user == null) {
      throw ArgumentError('User data not found');
    }
    if (user.isDefault && newUsername != UserData.defaultUsername) {
      throw ArgumentError('Default user cannot be renamed');
    }
    // 大小写不敏感去重，禁止重名
    final existingId = state.findId(newUsername);
    if (existingId != -1 && existingId != userId) {
      throw ArgumentError('New username already exists (case-insensitive)');
    }
    // 重命名前先落盘
    flush();
    final renamed = user.copyWith(username: newUsername);
    state = state.copyWith(users: {...state.users, userId: renamed});
    if (state.currentUserId == userId) {
      _writeWidgetSnapshot();
    }
    ref.read(userDataRepositoryProvider).writeUser(userId, renamed);
    _persistMeta();
  }

  // 数据整体替换

  /// 数据整体被替换（云端恢复/本地导入）后重新从 Hive 全量加载
  void reload() {
    _saveDebounce?.cancel();
    _saveDebounce = null;
    final snapshot = ref.read(userDataRepositoryProvider).readAll();
    state = UsersState(
      users: snapshot.users,
      currentUserId: snapshot.currentUserId,
      nextUserId: snapshot.nextUserId,
    );
    // 整体替换后旧 id 的上次在线展示串已失效
    ref.invalidate(lastOnlineByUserProvider);
    ref.read(dataVersionProvider.notifier).bump();
  }

  // 联网同步

  /// 联网同步当前用户
  Future<Object /* PlayerQueryResult | QueryError */> syncCurrentUser() async {
    final userId = state.currentUserId;
    final username = state.currentUser.username;
    final result = await PlayerApiService.query(username);
    // 查询期间已切换用户，结果不能写到新用户身上
    if (state.currentUserId != userId) return result;
    if (result is PlayerQueryResult) {
      final lastOnline = PlayerApiService.formatLastOnline(
        result.queryDate,
        DateTime.now(),
      );
      if (result.wave == 0 && result.queryDate.isEmpty) {
        // 封禁检测
        setLastOnline('Banned');
      } else {
        applyOnlineQuery(
          result.wave,
          result.seasonalScore,
          lastOnline: lastOnline,
        );
        await _recordGameTrack();
      }
    }
    return result;
  }

  /// 记录一次游戏轨迹
  Future<void> _recordGameTrack() async {
    final settings = AppSettingsStore();
    if (!settings.gameTrackEnabledNotifier.value) return;
    final u = state.currentUser;
    final hasFormationInput = u.cardIds.any(
      (id) =>
          (u.textValues[id]?.trim().isNotEmpty ?? false) ||
          (u.numberValues[id]?.trim().isNotEmpty ?? false),
    );
    if (!hasFormationInput) return;
    final now = DateTime.now();
    final trackStore = GameTrackStore();
    final interval = Duration(
      minutes: settings.gameTrackIntervalMinutesNotifier.value,
    );
    if (!trackStore.canRecord(state.currentUserId, now, interval)) return;

    final units = u.cardIds
        .map((id) {
          final customName = u.textValues[id]?.trim() ?? '';
          // final name = customName.isNotEmpty
          //     ? customName
          //     : id == 1
          //         ? '城堡'
          //         : id == 2
          //             ? '城弓'
          //             : '单位$id';
          final name = customName.isNotEmpty ? customName : '$id.';
          return GameTrackUnit(
            name: name,
            level: int.tryParse(u.numberValues[id] ?? '') ?? 0,
            enabled: u.applyFlags[id] ?? true,
          );
        })
        .toList(growable: false);
    await trackStore.addRecord(
      state.currentUserId,
      GameTrackRecord(
        id: now.microsecondsSinceEpoch.toString(),
        recordedAt: now,
        wave: u.wave,
        totalGold: u.totalGold,
        gp: u.gp,
        gpCN: u.gpCN,
        units: units,
      ),
    );
  }
}

/// 数据整体替换计数
@Riverpod(keepAlive: true)
class DataVersion extends _$DataVersion {
  @override
  int build() => 0;

  void bump() => state = state + 1;
}

/// 各用户「上次在线」展示串
@Riverpod(keepAlive: true)
class LastOnlineByUser extends _$LastOnlineByUser {
  @override
  Map<int, String> build() => const {};

  void setFor(int userId, String value) {
    state = {...state, userId: value};
  }

  void remove(int userId) {
    if (!state.containsKey(userId)) return;
    state = {...state}..remove(userId);
  }
}
