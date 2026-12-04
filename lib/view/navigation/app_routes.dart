import 'package:grow_castle_calculator_next/utils/date.dart';
import 'package:grow_castle_calculator_next/view/page/tool_rank/models.dart';

/// 路由树的相对路径段：app_router 与完整路径共用同一份定义
abstract final class RouteSegments {
  // 功能
  static const buildCalc = 'build-calc';
  static const waveStatus = 'wave-status';
  static const bonusGold = 'bonus-gold';
  static const income = 'income';
  static const icBreakEvenTime = 'ic-break-even-time';
  static const incomeTrend = 'income-trend';
  static const gameTrack = 'game-track';
  static const chart = 'chart';

  // 工具
  static const ranking = 'rank';
  static const rankingKindPattern = '$ranking/:kind';
  static const search = 'search';
  static const playerDetail = 'player';
  static const playerDetailNamePattern = '$playerDetail/:name';
  static const guildDetail = 'guild';
  static const guildDetailNamePattern = '$guildDetail/:name';
  static const quickCalc = 'quick-calc';
  static const dragonSimulator = 'dragon-simulator';
  static const itemRules = 'rules';
  static const newItemRule = 'new';
  static const editItemRule = 'edit';
  static const editItemRuleIdPattern = '$editItemRule/:id';
  static const itemComparer = 'item-comparer';
  static const itemComparerEquip = 'equip';
  static const itemComparerEquipIndexPattern = '$itemComparerEquip/:index';
  static const bestLine = 'best-line';

  // 设置
  static const users = 'users';
  static const backup = 'backup';
  static const about = 'about';
}

/// 路由路径构造与解析
abstract final class AppRoutes {
  static const home = '/home';
  static const function = '/function';
  static const guild = '/guild';
  static const tools = '/tools';
  static const settings = '/settings';

  static const branchRoots = [home, function, guild, tools, settings];

  // 功能
  static const buildCalc = '$function/${RouteSegments.buildCalc}';
  static const waveStatus = '$function/${RouteSegments.waveStatus}';
  static const bonusGold = '$function/${RouteSegments.bonusGold}';
  static const income = '$function/${RouteSegments.income}';
  static const icBreakEvenTime = '$function/${RouteSegments.icBreakEvenTime}';
  static const incomeTrend = '$function/${RouteSegments.incomeTrend}';
  static const gameTrack = '$function/${RouteSegments.gameTrack}';
  static const gameTrackChart = '$gameTrack/${RouteSegments.chart}';

  // 工具
  static const rankingRoot = '$tools/${RouteSegments.ranking}';
  static String ranking(RankingKind kind) => '$rankingRoot/${kind.name}';
  static String rankingChart(RankingKind kind, {DateTime? date}) =>
      _withDate('${ranking(kind)}/${RouteSegments.chart}', date);
  static const search = '$tools/${RouteSegments.search}';
  static String player(String branchRoot, String name) =>
      '$branchRoot/${RouteSegments.playerDetail}/${Uri.encodeComponent(name)}';
  static String guildDetail(String branchRoot, String name, {DateTime? date}) =>
      _withDate(
        '$branchRoot/${RouteSegments.guildDetail}/${Uri.encodeComponent(name)}',
        date,
      );
  static const quickCalc = '$tools/${RouteSegments.quickCalc}';
  static const dragonSimulator = '$tools/${RouteSegments.dragonSimulator}';
  static const itemRules = '$dragonSimulator/${RouteSegments.itemRules}';
  static const newItemRule = '$itemRules/${RouteSegments.newItemRule}';
  static String editItemRule(String id) =>
      '$itemRules/${RouteSegments.editItemRule}/${Uri.encodeComponent(id)}';
  static const itemComparer = '$tools/${RouteSegments.itemComparer}';
  static String itemComparerEquip(int index) =>
      '$itemComparer/${RouteSegments.itemComparerEquip}/$index';
  static const bestLine = '$tools/${RouteSegments.bestLine}';

  // 设置
  static const users = '$settings/${RouteSegments.users}';
  static const backup = '$settings/${RouteSegments.backup}';
  static const about = '$settings/${RouteSegments.about}';

  static String _withDate(String path, DateTime? date) =>
      date == null ? path : '$path?date=${formatHistoryDate(date)}';

  static DateTime? parseDate(String? raw) =>
      raw == null ? null : DateTime.tryParse(raw);

  /// 当前 location 所属分支根；未知分支回退首页
  static String branchRootOf(Uri uri) {
    final segments = uri.pathSegments;
    if (segments.isEmpty) return home;
    final root = '/${segments.first}';
    return branchRoots.contains(root) ? root : home;
  }
}
