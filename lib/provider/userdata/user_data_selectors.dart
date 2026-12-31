import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grow_castle_calculator_next/core/calc/gold_income.dart';
import 'package:grow_castle_calculator_next/core/calc/wave_speed.dart';
import 'package:grow_castle_calculator_next/model/userdata/user_data.dart';
import 'package:grow_castle_calculator_next/provider/userdata/user_data_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'user_data_selectors.g.dart';

/// 当前用户的完整数据
@Riverpod(keepAlive: true)
UserData currentUser(Ref ref) =>
    ref.watch(usersProvider.select((s) => s.currentUser));

@Riverpod(keepAlive: true)
int currentUserId(Ref ref) =>
    ref.watch(usersProvider.select((s) => s.currentUserId));

@Riverpod(keepAlive: true)
String currentUsername(Ref ref) =>
    ref.watch(usersProvider.select((s) => s.currentUser.username));

@Riverpod(keepAlive: true)
String currentUserGuild(Ref ref) =>
    ref.watch(usersProvider.select((s) => s.currentUser.guild));

/// 当前用户「上次在线」展示串
@Riverpod(keepAlive: true)
String currentUserLastOnline(Ref ref) {
  final userId = ref.watch(currentUserIdProvider);
  return ref.watch(lastOnlineByUserProvider)[userId] ?? '';
}

/// 当前用户的卡片顺序
@Riverpod(keepAlive: true)
List<int> currentUserCardIds(Ref ref) =>
    ref.watch(usersProvider.select((s) => s.currentUser.cardIds));

/// 当前用户总金币
@Riverpod(keepAlive: true)
double currentUserTotalGold(Ref ref) =>
    ref.watch(usersProvider.select((s) => s.currentUser.totalGold));

/// 当前用户真实总金币（RTotalGold）
@Riverpod(keepAlive: true)
double currentUserRTotalGold(Ref ref) => ref.watch(
  usersProvider.select(
    (s) => s.currentUser.unitGold.entries
        .map((e) => e.value)
        .fold(0.0, (p, e) => p + e),
  ),
);

/// 当前用户总波数
@Riverpod(keepAlive: true)
int currentUserWave(Ref ref) =>
    ref.watch(usersProvider.select((s) => s.currentUser.wave));

/// 当前用户赛季波数
@Riverpod(keepAlive: true)
int currentUserSeasonWave(Ref ref) =>
    ref.watch(usersProvider.select((s) => s.currentUser.seasonWave));

/// 当前用户金挂平均收益（%）
@Riverpod(keepAlive: true)
double currentUserGabBonus(Ref ref) =>
    ref.watch(usersProvider.select((s) => s.currentUser.gabBonus));

/// 当前用户 GP
@Riverpod(keepAlive: true)
double currentUserGp(Ref ref) =>
    ref.watch(usersProvider.select((s) => s.currentUser.gp));

/// 当前用户指数
@Riverpod(keepAlive: true)
double currentUserGpCn(Ref ref) =>
    ref.watch(usersProvider.select((s) => s.currentUser.gpCN));

// 单字段

@Riverpod(keepAlive: true)
bool applyFlag(Ref ref, int id) =>
    ref.watch(usersProvider.select((s) => s.currentUser.applyFlags[id] ?? true));

@Riverpod(keepAlive: true)
String textValue(Ref ref, int id) =>
    ref.watch(usersProvider.select((s) => s.currentUser.textValues[id] ?? ''));

@Riverpod(keepAlive: true)
String numberValue(Ref ref, int id) => ref.watch(
  usersProvider.select((s) => s.currentUser.numberValues[id] ?? ''),
);

@Riverpod(keepAlive: true)
double unitGold(Ref ref, int id) =>
    ref.watch(usersProvider.select((s) => s.currentUser.unitGold[id] ?? 0.0));

// 派生值

/// 当前用户理论 WPH（未取整）
@Riverpod(keepAlive: true)
double theoreticalWphExact(Ref ref) {
  final u = ref.watch(currentUserProvider);
  return getWeightedWph(
    devilHornSkip: u.devilHornSkip,
    gameSpeed: u.gameSpeed,
    chronoBonus: u.chronoBonus,
    equipHorn: u.horn,
    equipGoldenHorn: u.goldenHorn,
    equipMilitaryBandF: u.militaryBandF,
    equipOrcBand: u.orcBand,
    fabTime: u.fabTime,
    gabTime: u.gabTime,
    tabTime: u.tabTime,
  );
}

/// 当前用户理论 WPH
@Riverpod(keepAlive: true)
int theoreticalWph(Ref ref) => ref.watch(theoreticalWphExactProvider).round();

/// 当前用户理论 WPS（按每日活跃时长折算的 120 小时波数）
@Riverpod(keepAlive: true)
int theoreticalWps(Ref ref) {
  final u = ref.watch(currentUserProvider);
  final activeTime = u.fabTime + u.gabTime + u.tabTime;
  return (ref.watch(theoreticalWphExactProvider) * activeTime / 24 * 120)
      .round();
}

/// 当前用户真实 WPH（RWPH）
@Riverpod(keepAlive: true)
int theoreticalRwph(Ref ref) {
  final u = ref.watch(currentUserProvider);
  return getRwph(
    gameSpeed: u.gameSpeed,
    chronoBonus: u.chronoBonus,
    equipHorn: u.horn,
    equipGoldenHorn: u.goldenHorn,
  ).round();
}

/// 当前用户每日收入分项
@Riverpod(keepAlive: true)
({double colony, double autoBattle, double other, double total}) dailyIncome(
  Ref ref,
) {
  final u = ref.watch(currentUserProvider);
  return getDailyIncomeBreakdown(
    wave: u.wave,
    gameSpeed: u.gameSpeed,
    chronoBonus: u.chronoBonus,
    equipHorn: u.horn,
    equipGoldenHorn: u.goldenHorn,
    infiniteColony: u.infiniteColony,
    icCooldownSkill: u.icCooldownSkill,
    icGoldSkill: u.icGoldSkill,
    equipWheel: u.equipWheel,
    equipWhip: u.equipWhip,
    fabTime: u.fabTime,
    gabTime: u.gabTime,
    gabBonus: u.gabBonus,
    tabTime: u.tabTime,
    seasonColony: u.seasonColony,
    goldenTree: u.goldenTree,
  );
}

// 重载信号

/// [userReloadSignalProvider] 的值类型
typedef UserReloadSignal = ({
  String username,
  String guild,
  int dataVersion,
});

/// 切换/重命名用户、修改公会，或数据被整体替换时变化
@Riverpod(keepAlive: true)
UserReloadSignal userReloadSignal(Ref ref) {
  return (
    username: ref.watch(currentUsernameProvider),
    guild: ref.watch(currentUserGuildProvider),
    dataVersion: ref.watch(dataVersionProvider),
  );
}
