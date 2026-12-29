import 'package:go_router/go_router.dart';
import 'package:grow_castle_calculator_next/view/navigation/app_routes.dart';
import 'package:grow_castle_calculator_next/view/page/tool_rank/models.dart';
import 'package:material_ui/material_ui.dart';

/// 页面跳转具名入口：跨分支用 go，同分支详情用 push。
extension AppNavigator on BuildContext {
  GoRouter get appRouter => GoRouter.of(this);

  /// 当前 location 所属分支根
  String get currentBranchRoot => AppRoutes.branchRootOf(appRouter.state.uri);

  Future<T?> pushLocation<T extends Object?>(
    String location, {
    Object? extra,
  }) => appRouter.push<T>(location, extra: extra);

  void openBuildCalc() => appRouter.push(AppRoutes.buildCalc);

  void openUpgradeCost() => appRouter.push(AppRoutes.upgradeCost);

  void openWaveStatus() => appRouter.push(AppRoutes.waveStatus);

  void openBonusGold() => appRouter.push(AppRoutes.bonusGold);

  void openIncome() => appRouter.push(AppRoutes.income);

  void openIcBreakEvenTime() => appRouter.push(AppRoutes.icBreakEvenTime);

  void openIncomeTrend() => appRouter.push(AppRoutes.incomeTrend);

  void openGameTrack() => appRouter.push(AppRoutes.gameTrack);

  void openGameTrackChart() => appRouter.push(AppRoutes.gameTrackChart);

  // 通用详情：路径归属当前分支，页面在根 Navigator 全屏展示
  void openPlayerDetail(String name) =>
      appRouter.push(AppRoutes.player(currentBranchRoot, name));

  void openGuildDetail(String name, {DateTime? date}) => appRouter.push(
    AppRoutes.guildDetail(currentBranchRoot, name, date: date),
  );

  void openGuildWph(String name) =>
      appRouter.push(AppRoutes.guildWph(currentBranchRoot, name));

  // 工具
  void openRanking(RankingKind kind) => appRouter.push(AppRoutes.ranking(kind));

  void openRankingChart(RankingKind kind, {DateTime? date}) =>
      appRouter.push(AppRoutes.rankingChart(kind, date: date));

  void openSearch() => appRouter.push(AppRoutes.search);

  void openQuickCalc() => appRouter.push(AppRoutes.quickCalc);

  void openDragonSimulator() => appRouter.push(AppRoutes.dragonSimulator);

  void openItemRules() => appRouter.push(AppRoutes.itemRules);

  void openNewItemRule() => appRouter.push(AppRoutes.newItemRule);

  void openEditItemRule(String id) =>
      appRouter.push(AppRoutes.editItemRule(id));

  void openItemComparer() => appRouter.push(AppRoutes.itemComparer);

  void openBestLine() => appRouter.push(AppRoutes.bestLine);

  void openCdCalculator() => appRouter.push(AppRoutes.cdCalculator);

  void openUserManagement() => appRouter.push(AppRoutes.users);

  void openBackup() => appRouter.push(AppRoutes.backup);

  void openAbout() => appRouter.push(AppRoutes.about);
}
