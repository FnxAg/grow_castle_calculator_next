import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grow_castle_calculator_next/core/calc/season_time.dart';
import 'package:grow_castle_calculator_next/core/calc/wave_speed.dart';
import 'package:grow_castle_calculator_next/core/extension/num.dart';
import 'package:grow_castle_calculator_next/core/format/compact_number.dart';
import 'package:grow_castle_calculator_next/core/service/api.dart';
import 'package:grow_castle_calculator_next/core/src/ranking/ranking_kind.dart';
import 'package:grow_castle_calculator_next/icon/box.dart';
import 'package:grow_castle_calculator_next/icon/crystal.dart';
import 'package:grow_castle_calculator_next/l10n/app_localizations.dart';
import 'package:grow_castle_calculator_next/provider/guild/guild_provider.dart';
import 'package:grow_castle_calculator_next/provider/ranking/home_ranking_provider.dart';
import 'package:grow_castle_calculator_next/provider/ranking/ranking_provider.dart';
import 'package:grow_castle_calculator_next/provider/userdata/user_data_provider.dart';
import 'package:grow_castle_calculator_next/provider/userdata/user_data_selectors.dart';
import 'package:grow_castle_calculator_next/utils/holiday_emoji.dart';
import 'package:grow_castle_calculator_next/utils/ui.dart';
import 'package:grow_castle_calculator_next/view/extension/context_l10n.dart';
import 'package:grow_castle_calculator_next/view/navigation/app_navigator.dart';
import 'package:grow_castle_calculator_next/view/responsive/breakpoints.dart';
import 'package:grow_castle_calculator_next/view/widget/app_bar/app_bar_info.dart';
import 'package:grow_castle_calculator_next/view/widget/app_bar/app_bar_item.dart';
import 'package:grow_castle_calculator_next/view/widget/card/cards.dart';
import 'package:grow_castle_calculator_next/view/widget/notice/top_notice.dart';
import 'package:grow_castle_calculator_next/view/widget/pill_chip/pill_chip.dart';
import 'package:grow_castle_calculator_next/view/widget/section_header.dart';
import 'package:material_ui/material_ui.dart';

enum AnimSource {
  playerPrev,
  playerSelf,
  playerNext,
  guildPrev,
  guildSelf,
  guildNext,
  hellPrev,
  hellSelf,
  hellNext,
  rewardCard,
}

/// 首页
class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage>
    with TickerProviderStateMixin {
  static final Set<String> _autoQueriedUsers = {};

  late final Map<AnimSource, AnimationController> _animCtrls;
  late final Map<AnimSource, CurvedAnimation> _anims;

  static const Duration _queryCooldown = Duration(seconds: 5);
  DateTime? _lastQueryAt;
  final ValueNotifier<bool> _querying = ValueNotifier(false);

  @override
  void initState() {
    super.initState();
    _animCtrls = {
      for (final source in AnimSource.values)
        source: AnimationController(
          vsync: this,
          duration: const Duration(milliseconds: 300),
          value: 0,
        ),
    };
    _anims = {
      for (final source in AnimSource.values)
        source: CurvedAnimation(
          parent: _animCtrls[source]!,
          curve: Curves.easeInOutCubic,
        ),
    };
    ref.listenManual(userReloadSignalProvider, (_, _) {
      if (!mounted) return;
      _autoQueryCurrentUser();
    });
    _autoQueryCurrentUser();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _syncAnimations(ref.read(homeRankingProvider), animate: false);
    });
  }

  @override
  void dispose() {
    _querying.dispose();
    for (final animation in _anims.values) {
      animation.dispose();
    }
    for (final controller in _animCtrls.values) {
      controller.dispose();
    }
    super.dispose();
  }

  /// 应用启动/切换用户时静默查询当前用户波数
  void _autoQueryCurrentUser() {
    final isDefault = ref.read(currentUserProvider).isDefault;
    if (isDefault) return;
    final username = ref.read(currentUsernameProvider);
    if (_autoQueriedUsers.add(username)) {
      _performQuery(silent: true);
    }
  }

  /// 各排名内容独立跟随是否可见；[animate] 为 false 时直接到位
  void _syncAnimations(HomeRankingSummary ranking, {required bool animate}) {
    final visible = <AnimSource, bool>{
      AnimSource.playerPrev: ranking.playerGapPrev != null,
      AnimSource.playerSelf: ranking.playerRank != null,
      AnimSource.playerNext: ranking.playerGapNext != null,
      AnimSource.guildPrev: ranking.guildGapPrev != null,
      AnimSource.guildSelf: ranking.guildRank != null,
      AnimSource.guildNext: ranking.guildGapNext != null,
      AnimSource.hellPrev: ranking.hellGapPrev != null,
      AnimSource.hellSelf: ranking.hellRank != null,
      AnimSource.hellNext: ranking.hellGapNext != null,
      AnimSource.rewardCard: ranking.crystalReward > 0 || ranking.boxReward > 0,
    };
    for (final entry in visible.entries) {
      final controller = _animCtrls[entry.key]!;
      final target = entry.value ? 1.0 : 0.0;
      if (!animate) {
        controller.value = target;
      } else if (entry.value) {
        controller.forward();
      } else {
        controller.reverse();
      }
    }
  }

  /// 主动查询后强制刷新当前赛季榜单
  Future<void> _refreshRankings() async {
    final guild = ref.read(currentUserProvider).guild.trim();
    await Future.wait([
      ref
          .read(
            rankingListProvider(const RankingQuery(RankingKind.player))
                .notifier,
          )
          .refresh(),
      ref
          .read(
            rankingListProvider(const RankingQuery(RankingKind.hell)).notifier,
          )
          .refresh(),
      if (guild.isNotEmpty) ...[
        ref
            .read(
              rankingListProvider(const RankingQuery(RankingKind.guild))
                  .notifier,
            )
            .refresh(),
        ref
            .read(guildDetailProvider(GuildDetailQuery(guild)).notifier)
            .refresh(),
      ],
    ]);
  }

  /// 当前赛季榜单过 TTL 时后台刷新
  Future<void> _refreshRankingsIfStale() async {
    final guild = ref.read(currentUserProvider).guild.trim();
    await Future.wait([
      ref
          .read(
            rankingListProvider(const RankingQuery(RankingKind.player))
                .notifier,
          )
          .refreshIfStale(),
      ref
          .read(
            rankingListProvider(const RankingQuery(RankingKind.hell)).notifier,
          )
          .refreshIfStale(),
      if (guild.isNotEmpty) ...[
        ref
            .read(
              rankingListProvider(const RankingQuery(RankingKind.guild))
                  .notifier,
            )
            .refreshIfStale(),
        ref
            .read(guildDetailProvider(GuildDetailQuery(guild)).notifier)
            .refreshIfStale(),
      ],
    ]);
  }

  /// 联网查询
  Future<void> _queryOnline() async {
    final now = DateTime.now();
    final last = _lastQueryAt;
    if (last != null && now.difference(last) < _queryCooldown) {
      showTopNotice(
        context,
        message: AppLocalizations.of(context).snackQueryTooFrequent,
      );
      return;
    }
    _lastQueryAt = now;
    await _performQuery();
  }

  /// 执行查询
  Future<void> _performQuery({bool silent = false}) async {
    _querying.value = true;
    try {
      final name = ref.read(currentUsernameProvider);
      final result = await ref.read(usersProvider.notifier).syncCurrentUser();

      if (!mounted) return;
      // 查询期间已切换用户，结果与当前页面无关
      if (ref.read(currentUsernameProvider) != name) return;

      if (result is PlayerQueryResult) {
        if (result.wave == 0 && result.queryDate.isEmpty) {
          if (!silent) {
            showTopNotice(
              context,
              message: AppLocalizations.of(context).snackUserBanned(name),
              noticeType: NoticeType.error,
            );
          }
          return;
        }
        if (!silent) {
          await _refreshRankings();
        } else {
          await _refreshRankingsIfStale();
        }
        if (!mounted) return;
        if (!silent) {
          final l10n = AppLocalizations.of(context);
          showTopNotice(
            context,
            message: l10n.snackQuerySuccess(
              name,
              result.wave.format(),
              result.seasonalScore.format(),
            ),
          );
        }
      } else if (result is QueryError) {
        if (!silent) {
          final l10n = AppLocalizations.of(context);
          showTopNotice(
            context,
            message: l10n.snackQueryFailed(
              _queryErrorMessage(l10n, name, result),
            ),
            noticeType: NoticeType.error,
          );
        }
      }
    } finally {
      if (mounted) _querying.value = false;
    }
  }

  String _queryErrorMessage(
    AppLocalizations l10n,
    String name,
    QueryError error,
  ) {
    return switch (error) {
      NameNotFound() => l10n.errorSeasonDataNotFound(name),
      EmptyData() => l10n.emptyData,
      TimeoutError() => l10n.errorQueryTimeout,
      NetworkError(:final message) => message,
    };
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context);
    final isDefaultUser = ref.watch(
      currentUserProvider.select((u) => u.isDefault),
    );
    final ranking = ref.watch(homeRankingProvider);
    ref.listen(homeRankingProvider, (_, next) {
      _syncAnimations(next, animate: true);
    });
    final username = ref.read(currentUsernameProvider);
    final guild = ref.read(currentUserGuildProvider);
    final wave = ref.watch(currentUserWaveProvider);
    final seasonWave = ref.watch(currentUserSeasonWaveProvider);
    final guildTotalScore = ref.watch(guildTotalScoreProvider);
    final userdata = ref.watch(currentUserProvider);
    final dhSkip = switch (userdata.devilHornSkip) {
      DevilHornSkip.plus1 => 'DH1',
      DevilHornSkip.plus2 => 'DH2',
      DevilHornSkip.plus3 => 'DH3',
      DevilHornSkip.plus4 => 'DH4',
      DevilHornSkip.plus5 => 'DH5',
      _ => '',
    };

    final crystalIcon = CrystalIcon(
      size: PillChip.leadingIconSize,
      color: scheme.primary,
    );
    final boxIcon = BoxIcon(
      size: PillChip.leadingIconSize,
      color: scheme.primary,
    );

    final appBarInfo = AppBarInfo(
      children: <Widget>[
        AppBarItem.currentUser(),
        AppBarItem.currentUserLastOnline(),
        AppBarItem.currentUserGuild(),
      ],
    );

    // 总波数
    final totalWaveCard = SummaryCard(
      children: <Widget>[
        SummaryRow(
          title: Text(l10n.totalWave, overflow: TextOverflow.ellipsis),
          leading: Icon(Icons.emoji_events),
          trailing: SummaryRow.text(wave.format()),
        ),
      ],
    );
    // 赛季波数
    final seasonWaveCard = RankBoardCard(
      icon: Icons.eco,
      title: l10n.seasonWave,
      previous: ranking.playerRank != null && ranking.playerGapPrev != null
          ? RankBoardRow(
              rank: ranking.playerRank! - 1,
              name: ranking.playerPrevName ?? '',
              gapText: '+${ranking.playerGapPrev!.format()}',
              gapColor: Colors.red,
            )
          : null,
      current: RankBoardRow(
        rank: ranking.playerRank,
        name: username,
        value: seasonWave.format(),
        highlight: true,
      ),
      next: ranking.playerRank != null && ranking.playerGapNext != null
          ? RankBoardRow(
              rank: ranking.playerRank! + 1,
              name: ranking.playerNextName ?? '',
              gapText: '-${ranking.playerGapNext!.format()}',
              gapColor: Colors.green,
            )
          : null,
      previousAnimation: _anims[AnimSource.playerPrev],
      nextAnimation: _anims[AnimSource.playerNext],
      selfScore: seasonWave,
      milestones: ranking.playerMilestones,
      formatScore: (value) => value.format(),
      season: ranking.playerSeason,
    );
    // 公会
    final guildCard = RankBoardCard(
      icon: Icons.flag_circle,
      title: l10n.guild,
      previous: ranking.guildRank != null && ranking.guildGapPrev != null
          ? RankBoardRow(
              rank: ranking.guildRank! - 1,
              name: ranking.guildPrevName ?? '',
              gapText: '+${ranking.guildGapPrev!.format()}',
              gapColor: Colors.red,
            )
          : null,
      current: RankBoardRow(
        rank: ranking.guildRank,
        name: guild,
        value: guildTotalScore?.format() ?? '-',
        highlight: true,
      ),
      next: ranking.guildRank != null && ranking.guildGapNext != null
          ? RankBoardRow(
              rank: ranking.guildRank! + 1,
              name: ranking.guildNextName ?? '',
              gapText: '-${ranking.guildGapNext!.format()}',
              gapColor: Colors.green,
            )
          : null,
      previousAnimation: _anims[AnimSource.guildPrev],
      nextAnimation: _anims[AnimSource.guildNext],
      selfScore: guildTotalScore,
      milestones: ranking.guildMilestones,
      formatScore: (value) => value.format(),
      season: ranking.guildSeason,
    );
    // 无尽
    final hellCard = RankBoardCard(
      icon: Icons.all_inclusive,
      title: l10n.hellMode,
      previous: ranking.hellRank != null && ranking.hellGapPrev != null
          ? RankBoardRow(
              rank: ranking.hellRank! - 1,
              name: ranking.hellPrevName ?? '',
              gapText:
                  '+${context.formatCompact(ranking.hellGapPrev!, trimTrailingZeros: false, englishStyle: CompactEnglishStyle.standard)}',
              gapColor: Colors.red,
            )
          : null,
      current: RankBoardRow(
        rank: ranking.hellRank,
        name: username,
        value: ranking.hellScore == null
            ? '-'
            : context.formatCompact(
                ranking.hellScore!,
                trimTrailingZeros: false,
                englishStyle: CompactEnglishStyle.standard,
              ),
        highlight: true,
      ),
      next: ranking.hellRank != null && ranking.hellGapNext != null
          ? RankBoardRow(
              rank: ranking.hellRank! + 1,
              name: ranking.hellNextName ?? '',
              gapText:
                  '-${context.formatCompact(ranking.hellGapNext!, trimTrailingZeros: false, englishStyle: CompactEnglishStyle.standard)}',
              gapColor: Colors.green,
            )
          : null,
      previousAnimation: _anims[AnimSource.hellPrev],
      nextAnimation: _anims[AnimSource.hellNext],
      selfScore: ranking.hellScore,
      milestones: ranking.hellMilestones,
      formatScore: (value) => context.formatCompact(
        value,
        trimTrailingZeros: false,
        englishStyle: CompactEnglishStyle.standard,
      ),
      season: ranking.hellSeason,
    );
    // 奖励
    final rewardCard = SummaryCard(
      children: <Widget>[
        SummaryRow(
          leading: BoxIcon(
            size: SummaryRow.leadingIconSize,
            color: scheme.primary,
          ),
          title: Text(l10n.reward),
          trailing: Wrap(
            spacing: 2,
            children: [
              if (ranking.boxReward > 0)
                PillChip(text: '${ranking.boxReward}', leading: boxIcon),
              if (ranking.crystalReward > 0)
                PillChip(
                  text: '${ranking.crystalReward}',
                  leading: crystalIcon,
                ),
            ],
          ),
        ),
      ],
      onTap: () => showTopNotice(
        context,
        content: Column(
          children: [
            SummaryRow(
              title: Text(
                l10n.labelSeasonRankReward,
                overflow: TextOverflow.ellipsis,
              ),
              trailing: SummaryRow.text('${ranking.redCrystalFromPlayerRank}'),
            ),
            SummaryRow(
              title: Text(
                l10n.labelHellModeRankReward,
                overflow: TextOverflow.ellipsis,
              ),
              trailing: SummaryRow.text(
                '${ranking.redCrystalFromHellModeRank}',
              ),
            ),
            SummaryRow(
              title: Text(
                l10n.labelGuildRankReward,
                overflow: TextOverflow.ellipsis,
              ),
              trailing: SummaryRow.text('${ranking.boxReward}'),
            ),
          ],
        ),
        noticeType: NoticeType.content,
      ),
    );
    // 功能
    final functionEntries = <Widget>[
      SectionHeader(l10n.tabFeatures),
      if (!isDefaultUser)
        CardTile(
          leading: const Icon(Icons.card_membership),
          title: Text(
            l10n.tabPlayerInfoAndWph,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          subtitle: Text(
            ranking.playerSeason != null &&
                    ranking.playerSeason!.start != null &&
                    ranking.playerSeason!.end != null
                ? (seasonWave /
                          seasonProgress(ranking.playerSeason!)! /
                          seasonDuration(ranking.playerSeason!)!)
                      .format()
                : '-',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          trailing: const Icon(Icons.chevron_right),
          onTap: () {
            FocusManager.instance.primaryFocus?.unfocus();
            context.openPlayerDetail(ref.read(currentUsernameProvider));
          },
        ),
      CardTile(
        leading: const Icon(Icons.castle),
        title: Text(
          l10n.tabBuild,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text(
          '${userdata.gp.toStringAsFixed(3)}'
          ' / '
          '${userdata.gpCN.toStringAsFixed(3)}',
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => context.openBuildCalc(),
      ),
      CardTile(
        leading: const Icon(Icons.upgrade),
        title: Text(
          l10n.tabUpgradeCostAndGoldTransfer,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => context.openUpgradeCost(),
      ),
      CardTile(
        leading: const Icon(Icons.bolt),
        title: Text(
          l10n.tabWaveStatus,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text(
          (userdata.gameSpeed == GameSpeed.x3 ? '3x' : '2x') +
              (dhSkip.isNotEmpty ? ' $dhSkip' : ''),
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => context.openWaveStatus(),
      ),
      CardTile(
        leading: const Icon(Icons.percent),
        title: Text(
          l10n.tabGoldPerWave,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text(
          '${userdata.gabBonus.format()}%'
          ' / '
          '${((userdata.gabBonus / 100 + 1) * 456).format()}',
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => context.openBonusGold(),
      ),
      CardTile(
        leading: const Icon(Icons.auto_graph),
        title: Text(
          l10n.tabIncome,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text(
          context.formatCompact(ref.watch(dailyIncomeProvider).total),
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => context.openIncome(),
      ),
      CardTile(
        leading: const Icon(Icons.access_time),
        title: Text(
          l10n.icBreakEvenTime,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => context.openIcBreakEvenTime(),
      ),
      CardTile(
        leading: const Icon(Icons.trending_up),
        title: Text(
          l10n.incomeTrend,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => context.openIncomeTrend(),
      ),
      CardTile(
        leading: const Icon(Icons.timeline),
        title: Text(
          l10n.gameTrack,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => context.openGameTrack(),
      ),
    ];

    final appBarActions = [
      if (!isDefaultUser)
        ValueListenableBuilder<bool>(
          valueListenable: _querying,
          builder: (context, querying, _) => IconButton(
            icon: querying
                ? const SizedBox(
                    width: 20.0,
                    height: 20.0,
                    child: CircularProgressIndicator(strokeWidth: 2.0),
                  )
                : const Icon(Icons.cloud_sync),
            tooltip: l10n.tooltipFetchData,
            onPressed: _queryOnline,
          ),
        ),
    ];

    final cardList = [
      const SizedBox(height: 8.0),
      totalWaveCard,
      seasonWaveCard,
      guildCard,
      hellCard,
      SizeTransition(
        sizeFactor: _anims[AnimSource.rewardCard]!,
        alignment: .bottomCenter,
        child: rewardCard,
      ),
    ];
    final holidayEmoji = holidayEmojiForDate(DateTime.now());

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text.rich(
              TextSpan(
                children: [
                  const TextSpan(text: 'GCC Next'),
                  if (holidayEmoji != null)
                    TextSpan(
                      text: ' $holidayEmoji',
                      style: const TextStyle(fontSize: 18.0),
                    ),
                ],
              ),
            ),
            appBarInfo,
          ],
        ),
        actions: appBarActions,
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          // 窄屏
          if (!context.hasSidebar) {
            return ListView(
              padding: UIs.padding.copyWith(bottom: 24),
              children: [
                Column(children: [...cardList, ...functionEntries]),
              ],
            );
          }
          // 宽屏
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Padding(
                    padding: UIs.padding,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [Column(children: cardList)],
                    ),
                  ),
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  child: Padding(
                    padding: UIs.padding,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [...functionEntries],
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
