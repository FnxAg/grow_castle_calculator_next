import 'package:go_router/go_router.dart';
import 'package:grow_castle_calculator_next/view/navigation/app_routes.dart';
import 'package:grow_castle_calculator_next/view/page/feature_bonus_gold_calc/bonus_gold_calc_page.dart';
import 'package:grow_castle_calculator_next/view/page/feature_build_calc/build_calc_page.dart';
import 'package:grow_castle_calculator_next/view/page/feature_game_track/game_track_chart_page.dart';
import 'package:grow_castle_calculator_next/view/page/feature_game_track/game_track_page.dart';
import 'package:grow_castle_calculator_next/view/page/feature_ic_break_even_time/ic_break_even_time_page.dart';
import 'package:grow_castle_calculator_next/view/page/feature_income_calc/income_page.dart';
import 'package:grow_castle_calculator_next/view/page/feature_income_trend/income_trend_page.dart';
import 'package:grow_castle_calculator_next/view/page/feature_upgrade_cost/upgrade_cost_page.dart';
import 'package:grow_castle_calculator_next/view/page/feature_wave_status/wave_status_page.dart';
import 'package:grow_castle_calculator_next/view/page/guild/guild_page.dart';
import 'package:grow_castle_calculator_next/view/page/guild/guild_wph_page.dart';
import 'package:grow_castle_calculator_next/view/page/home/home_page.dart';
import 'package:grow_castle_calculator_next/view/page/public/player_detail_page.dart';
import 'package:grow_castle_calculator_next/view/page/public/select_user_page.dart';
import 'package:grow_castle_calculator_next/view/page/setting/setting_page.dart';
import 'package:grow_castle_calculator_next/view/page/setting_about/about_page.dart';
import 'package:grow_castle_calculator_next/view/page/setting_backup/backup_page.dart';
import 'package:grow_castle_calculator_next/view/page/tool/tools_page.dart';
import 'package:grow_castle_calculator_next/view/page/tool_best_line_calc/best_line_calc_page.dart';
import 'package:grow_castle_calculator_next/view/page/tool_cd_calculator/cd_calculator_page.dart';
import 'package:grow_castle_calculator_next/view/page/tool_dragon_simulator/dragon_simulator_page.dart';
import 'package:grow_castle_calculator_next/view/page/tool_dragon_simulator/item_rule_edit_page.dart';
import 'package:grow_castle_calculator_next/view/page/tool_item_comparer/item_comparer_page.dart';
import 'package:grow_castle_calculator_next/view/page/tool_quick_calculation/quick_calculation_page.dart';
import 'package:grow_castle_calculator_next/view/page/tool_rank/models.dart';
import 'package:grow_castle_calculator_next/view/page/tool_rank/ranking_chart_page.dart';
import 'package:grow_castle_calculator_next/view/page/tool_rank/ranking_page.dart';
import 'package:grow_castle_calculator_next/view/page/tool_search/search_page.dart';
import 'package:grow_castle_calculator_next/view/shell/main_pages.dart';
import 'package:grow_castle_calculator_next/view/shell/shell_branch_container.dart';
import 'package:grow_castle_calculator_next/view/shell/shell_scaffold.dart';
import 'package:material_ui/material_ui.dart';

final GlobalKey<NavigatorState> appRootNavigatorKey = GlobalKey<NavigatorState>(
  debugLabel: 'root',
);

final GoRouter appRouter = createAppRouter();

GoRouter createAppRouter({String initialLocation = AppRoutes.home}) {
  // 侧栏/底栏都按 mainPages 索引操作分支，顺序与数量必须一致
  assert(mainPages.length == 4);
  return GoRouter(
    navigatorKey: appRootNavigatorKey,
    initialLocation: initialLocation,
    routes: <RouteBase>[
      // 分支内只保留根页；其余子路由均以 parentNavigatorKey 挂到根 Navigator
      // 全屏展示（盖住侧栏/底栏），各分支仍保留自己的路径前缀。
      StatefulShellRoute(
        builder: (context, state, navigationShell) => ShellScaffold(
          navigationShell: navigationShell,
          location: state.uri,
        ),
        navigatorContainerBuilder: (context, navigationShell, children) =>
            ShellBranchContainer(children: children),
        branches: <StatefulShellBranch>[
          // 首页（含功能页）
          StatefulShellBranch(
            navigatorKey: GlobalKey<NavigatorState>(debugLabel: 'home'),
            initialLocation: AppRoutes.home,
            routes: <RouteBase>[
              GoRoute(
                path: AppRoutes.home,
                builder: (context, state) => const HomePage(),
                routes: <RouteBase>[
                  ..._functionRoutes(),
                  _playerRoute(),
                  _guildDetailRoute(),
                  _guildWphRoute(),
                ],
              ),
            ],
          ),
          // 公会
          StatefulShellBranch(
            navigatorKey: GlobalKey<NavigatorState>(debugLabel: 'guild'),
            initialLocation: AppRoutes.guild,
            routes: <RouteBase>[
              GoRoute(
                path: AppRoutes.guild,
                builder: (context, state) => const GuildPage(),
                routes: <RouteBase>[
                  _playerRoute(),
                  _guildDetailRoute(),
                  _guildWphRoute(),
                ],
              ),
            ],
          ),
          // 工具
          StatefulShellBranch(
            navigatorKey: GlobalKey<NavigatorState>(debugLabel: 'tools'),
            initialLocation: AppRoutes.tools,
            routes: <RouteBase>[
              GoRoute(
                path: AppRoutes.tools,
                builder: (context, state) => const ToolsPage(),
                routes: <RouteBase>[
                  GoRoute(
                    path: RouteSegments.rankingKindPattern,
                    parentNavigatorKey: appRootNavigatorKey,
                    redirect: (context, state) =>
                        _rankingKindOf(state) == null ? AppRoutes.tools : null,
                    builder: (context, state) =>
                        RankingPage(kind: _rankingKindOf(state)!),
                    routes: <RouteBase>[
                      GoRoute(
                        path: RouteSegments.chart,
                        parentNavigatorKey: appRootNavigatorKey,
                        builder: (context, state) => RankingChartPage(
                          kind: _rankingKindOf(state)!,
                          date: AppRoutes.parseDate(
                            state.uri.queryParameters['date'],
                          ),
                        ),
                      ),
                    ],
                  ),
                  GoRoute(
                    path: RouteSegments.search,
                    parentNavigatorKey: appRootNavigatorKey,
                    builder: (context, state) => const SearchPage(),
                  ),
                  _playerRoute(),
                  _guildDetailRoute(),
                  _guildWphRoute(),
                  GoRoute(
                    path: RouteSegments.quickCalc,
                    parentNavigatorKey: appRootNavigatorKey,
                    builder: (context, state) => const QuickCalculationPage(),
                  ),
                  GoRoute(
                    path: RouteSegments.dragonSimulator,
                    parentNavigatorKey: appRootNavigatorKey,
                    builder: (context, state) => const DragonSimulatorPage(),
                    routes: <RouteBase>[
                      GoRoute(
                        path: RouteSegments.itemRules,
                        parentNavigatorKey: appRootNavigatorKey,
                        builder: (context, state) => const ItemRuleEditPage(),
                        routes: <RouteBase>[
                          buildNewItemRuleRoute(appRootNavigatorKey),
                          buildEditItemRuleRoute(appRootNavigatorKey),
                        ],
                      ),
                    ],
                  ),
                  GoRoute(
                    path: RouteSegments.itemComparer,
                    parentNavigatorKey: appRootNavigatorKey,
                    builder: (context, state) => const ItemComparerPage(),
                    routes: <RouteBase>[
                      buildItemComparerEquipRoute(appRootNavigatorKey),
                    ],
                  ),
                  GoRoute(
                    path: RouteSegments.bestLine,
                    parentNavigatorKey: appRootNavigatorKey,
                    builder: (context, state) => const BestLineCalcPage(),
                  ),
                  GoRoute(
                    path: RouteSegments.cdCalculator,
                    parentNavigatorKey: appRootNavigatorKey,
                    builder: (context, state) => const CdCalculatorPage(),
                  ),
                ],
              ),
            ],
          ),
          // 设置
          StatefulShellBranch(
            navigatorKey: GlobalKey<NavigatorState>(debugLabel: 'settings'),
            initialLocation: AppRoutes.settings,
            routes: <RouteBase>[
              GoRoute(
                path: AppRoutes.settings,
                builder: (context, state) => const SettingPage(),
                routes: <RouteBase>[
                  GoRoute(
                    path: RouteSegments.users,
                    parentNavigatorKey: appRootNavigatorKey,
                    builder: (context, state) => const SelectUserPage(),
                  ),
                  GoRoute(
                    path: RouteSegments.backup,
                    parentNavigatorKey: appRootNavigatorKey,
                    builder: (context, state) => const BackupPage(),
                  ),
                  GoRoute(
                    path: RouteSegments.about,
                    parentNavigatorKey: appRootNavigatorKey,
                    builder: (context, state) => const AboutPage(),
                  ),
                  _playerRoute(),
                  _guildDetailRoute(),
                  _guildWphRoute(),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      appBar: AppBar(title: const Text('GCC Next')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Text(
            state.uri.toString(),
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.grey),
          ),
        ),
      ),
    ),
  );
}

RankingKind? _rankingKindOf(GoRouterState state) =>
    RankingKind.values.asNameMap()[state.pathParameters['kind']];

/// 首页「功能」列表对应的页面
List<RouteBase> _functionRoutes() => <RouteBase>[
  GoRoute(
    path: RouteSegments.buildCalc,
    parentNavigatorKey: appRootNavigatorKey,
    builder: (context, state) => const BuildCalcPage(),
  ),
  GoRoute(
    path: RouteSegments.upgradeCost,
    parentNavigatorKey: appRootNavigatorKey,
    builder: (context, state) => const UpgradeCostPage(),
  ),
  GoRoute(
    path: RouteSegments.waveStatus,
    parentNavigatorKey: appRootNavigatorKey,
    builder: (context, state) => const WaveStatusPage(),
  ),
  GoRoute(
    path: RouteSegments.bonusGold,
    parentNavigatorKey: appRootNavigatorKey,
    builder: (context, state) => const BonusGoldCalcPage(),
  ),
  GoRoute(
    path: RouteSegments.income,
    parentNavigatorKey: appRootNavigatorKey,
    builder: (context, state) => const IncomePage(),
  ),
  GoRoute(
    path: RouteSegments.icBreakEvenTime,
    parentNavigatorKey: appRootNavigatorKey,
    builder: (context, state) => const IcBreakEvenTimePage(),
  ),
  GoRoute(
    path: RouteSegments.incomeTrend,
    parentNavigatorKey: appRootNavigatorKey,
    builder: (context, state) => const IncomeTrendPage(),
  ),
  GoRoute(
    path: RouteSegments.gameTrack,
    parentNavigatorKey: appRootNavigatorKey,
    builder: (context, state) => const GameTrackPage(),
    routes: <RouteBase>[
      GoRoute(
        path: RouteSegments.chart,
        parentNavigatorKey: appRootNavigatorKey,
        builder: (context, state) => const GameTrackChartPage(),
      ),
    ],
  ),
];

/// 通用详情：各分支保留同名路由匹配各自路径前缀，页面在根 Navigator 全屏展示
GoRoute _playerRoute() => GoRoute(
  path: RouteSegments.playerDetailNamePattern,
  parentNavigatorKey: appRootNavigatorKey,
  builder: (context, state) =>
      PlayerDetailPage(playerName: state.pathParameters['name']!),
);

/// 通用详情：各分支保留同名路由匹配各自路径前缀，页面在根 Navigator 全屏展示
GoRoute _guildDetailRoute() => GoRoute(
  path: RouteSegments.guildDetailNamePattern,
  parentNavigatorKey: appRootNavigatorKey,
  builder: (context, state) => GuildDetailPage(
    guildName: state.pathParameters['name']!,
    initialDate: AppRoutes.parseDate(state.uri.queryParameters['date']),
  ),
);

/// 公会波速：各分支保留同名路由匹配各自路径前缀，页面在根 Navigator 全屏展示
GoRoute _guildWphRoute() => GoRoute(
  path: RouteSegments.guildWphNamePattern,
  parentNavigatorKey: appRootNavigatorKey,
  builder: (context, state) =>
      GuildWphPage(guildName: state.pathParameters['name']!),
);
