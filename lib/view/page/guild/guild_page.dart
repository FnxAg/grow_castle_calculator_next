import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grow_castle_calculator_next/core/extension/num.dart';
import 'package:grow_castle_calculator_next/core/service/api.dart';
import 'package:grow_castle_calculator_next/core/service/last_online_cache.dart';
import 'package:grow_castle_calculator_next/core/src/ranking/ranking_kind.dart';
import 'package:grow_castle_calculator_next/core/src/ranking/ranking_milestones.dart';
import 'package:grow_castle_calculator_next/core/src/reward/reward.dart';
import 'package:grow_castle_calculator_next/data/res/store.dart';
import 'package:grow_castle_calculator_next/l10n/app_localizations.dart';
import 'package:grow_castle_calculator_next/provider/ranking/ranking_provider.dart';
import 'package:grow_castle_calculator_next/provider/userdata/user_data_provider.dart';
import 'package:grow_castle_calculator_next/provider/userdata/user_data_selectors.dart';
import 'package:grow_castle_calculator_next/utils/ui.dart';
import 'package:grow_castle_calculator_next/view/navigation/app_navigator.dart';
import 'package:grow_castle_calculator_next/view/page/guild/guild_member_morph.dart';
import 'package:grow_castle_calculator_next/view/responsive/breakpoints.dart';
import 'package:grow_castle_calculator_next/view/widget/app_bar/app_bar_info.dart';
import 'package:grow_castle_calculator_next/view/widget/app_bar/app_bar_item.dart';
import 'package:grow_castle_calculator_next/view/widget/app_bar/history_date_actions.dart';
import 'package:grow_castle_calculator_next/view/widget/card/cards.dart';
import 'package:grow_castle_calculator_next/view/widget/notice/top_notice.dart';
import 'package:material_ui/material_ui.dart';

enum GuildPageMode { user, detail, embedded }

/// 公会页
class GuildPage extends ConsumerStatefulWidget {
  const GuildPage({
    super.key,
    this.guildName,
    this.mode = GuildPageMode.user,
    this.initialDate,
  });

  final String? guildName;
  final GuildPageMode mode;

  /// 初始历史日期；null 表示当前赛季
  final DateTime? initialDate;

  @override
  ConsumerState<GuildPage> createState() => _GuildPageState();
}

/// 公会成员详情页
class GuildDetailPage extends StatelessWidget {
  const GuildDetailPage({super.key, required this.guildName, this.initialDate});

  final String guildName;

  /// 初始历史日期；null 表示当前赛季
  final DateTime? initialDate;

  @override
  Widget build(BuildContext context) {
    return GuildPage(
      guildName: guildName,
      mode: GuildPageMode.detail,
      initialDate: initialDate,
    );
  }
}

class _GuildRefreshButton extends StatelessWidget {
  const _GuildRefreshButton({required this.isLoading, required this.onPressed});

  final bool isLoading;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: AppLocalizations.of(context).tooltipFetchData,
      onPressed: onPressed,
      icon: isLoading
          ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2.0),
            )
          : const Icon(Icons.cloud_sync),
    );
  }
}

class _GuildPageState extends ConsumerState<GuildPage> {
  final ValueNotifier<bool> _refreshing = ValueNotifier(false);

  /// 历史模式所选日期；null 表示当前赛季
  DateTime? _historyDate;

  final Set<String> _lastOnlineAttempted = {};
  String? _lastMembersKey;

  final Map<String, CachedPlayerInfo> _lastOnlineInfoByLower = {};

  @override
  void dispose() {
    _refreshing.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _historyDate = widget.initialDate;
    ref.listenManual(userReloadSignalProvider, (_, _) {
      if (!mounted) return;
      setState(() => _lastMembersKey = null);
      _refreshIfStale();
    });
    _refreshIfStale();
  }

  /// 榜单/公会数据过 TTL 时后台刷新（共享 provider 更新后各页面同步）
  void _refreshIfStale() {
    final String rawGuild =
        widget.guildName ?? ref.read(currentUserGuildProvider);
    final guild = rawGuild.trim();
    if (guild.isEmpty) return;
    final date = _historyDate;
    unawaited(
      ref
          .read(
            guildDetailProvider(GuildDetailQuery(guild, date: date)).notifier,
          )
          .refreshIfStale(),
    );
    for (final kind in const [
      RankingKind.guild,
      RankingKind.player,
      RankingKind.hell,
    ]) {
      unawaited(
        ref
            .read(rankingListProvider(RankingQuery(kind, date: date)).notifier)
            .refreshIfStale(),
      );
    }
  }

  /// 切换历史日期（null 回到当前赛季）
  void _onHistoryChanged(DateTime? date) {
    setState(() {
      _historyDate = date;
      _lastMembersKey = null;
      _lastOnlineAttempted.clear();
      _lastOnlineInfoByLower.clear();
    });
    _refreshIfStale();
  }

  List<GuildMember> _sortedMembers(List<GuildMember> items) {
    final members = List<GuildMember>.from(items);
    members.sort((a, b) => b.score.compareTo(a.score));
    return members;
  }

  /// 成员列表变化时同步展示快照
  void _syncLastOnlineSnapshot(List<GuildMember> members) {
    final names = {for (final m in members) m.name.toLowerCase()};
    _lastOnlineInfoByLower.removeWhere((name, _) => !names.contains(name));
    for (final m in members) {
      final lower = m.name.toLowerCase();
      if (_lastOnlineInfoByLower.containsKey(lower)) continue;
      final info = LastOnlineCache.cached(m.name);
      if (info != null) _lastOnlineInfoByLower[lower] = info;
    }
  }

  /// 加载成员「上次在线」，拿到新结果后更新展示快照并触发重建
  Future<void> _loadLastOnline(
    List<GuildMember> members, {
    required bool force,
  }) async {
    if (_historyDate != null) return;
    if (!Stores.appSettingsStore.autoLastOnlineEnabledNotifier.value) return;
    await Future.wait([
      for (final m in members)
        if (force || _lastOnlineAttempted.add(m.name.toLowerCase()))
          LastOnlineCache.fetch(m.name, force: force).then<void>((value) {
            if (!mounted || _historyDate != null) return;
            if (value == null) return;
            _lastOnlineInfoByLower[m.name.toLowerCase()] = value;
            setState(() {});
          }, onError: (_, _) {}),
    ]);
  }

  /// 下拉刷新
  Future<void> _refresh() async {
    if (_refreshing.value) return;
    final String rawGuild =
        widget.guildName ?? ref.read(currentUserGuildProvider);
    final guild = rawGuild.trim();
    if (guild.isEmpty) return;
    final date = _historyDate;
    _refreshing.value = true;
    try {
      // 历史模式只刷新历史数据，不同步当前用户
      if (date == null) {
        final syncResult = await ref
            .read(usersProvider.notifier)
            .syncCurrentUser();
        if (!mounted) return;
        final l10n = AppLocalizations.of(context);
        if (syncResult is QueryError) {
          showTopNotice(
            context,
            message: l10n.snackSyncFailed(
              _errorMessage(l10n, guild, syncResult),
            ),
            noticeType: NoticeType.error,
          );
        }
      }
      final detailProvider = guildDetailProvider(
        GuildDetailQuery(guild, date: date),
      );
      final results = await Future.wait<Object>([
        ref.read(detailProvider.notifier).refresh(),
        ref
            .read(
              rankingListProvider(RankingQuery(RankingKind.guild, date: date))
                  .notifier,
            )
            .refresh(),
        ref
            .read(
              rankingListProvider(RankingQuery(RankingKind.player, date: date))
                  .notifier,
            )
            .refresh(),
        ref
            .read(
              rankingListProvider(RankingQuery(RankingKind.hell, date: date))
                  .notifier,
            )
            .refresh(),
      ]);
      if (!mounted) return;
      final detail = results.first;
      if (detail is SeasonQueryResult<GuildMember>) {
        await _loadLastOnline(_sortedMembers(detail.items), force: true);
      } else if (detail is QueryError) {
        final l10n = AppLocalizations.of(context);
        showTopNotice(
          context,
          message: l10n.snackRefreshFailed(_errorMessage(l10n, guild, detail)),
          noticeType: NoticeType.error,
        );
      }
    } finally {
      if (mounted) _refreshing.value = false;
    }
  }

  String _errorMessage(AppLocalizations l10n, String guild, QueryError error) {
    return switch (error) {
      NameNotFound() => l10n.errorGuildNotFound(guild),
      EmptyData() => l10n.emptyHistoryData,
      TimeoutError() => l10n.errorQueryTimeout,
      NetworkError(:final message) => message,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final date = _historyDate;
    final String rawGuild =
        widget.guildName ?? ref.watch(currentUserGuildProvider);
    final guildName = rawGuild.trim();
    final isDefaultUser = ref.watch(
      currentUserProvider.select((u) => u.isDefault),
    );

    AsyncValue<Object>? detailAsync;
    AsyncValue<Object>? guildRankAsync;
    AsyncValue<Object>? playerRankAsync;
    AsyncValue<Object>? hellRankAsync;
    if (guildName.isNotEmpty) {
      detailAsync = ref.watch(
        guildDetailProvider(GuildDetailQuery(guildName, date: date)),
      );
      guildRankAsync = ref.watch(
        rankingListProvider(RankingQuery(RankingKind.guild, date: date)),
      );
      playerRankAsync = ref.watch(
        rankingListProvider(RankingQuery(RankingKind.player, date: date)),
      );
      hellRankAsync = ref.watch(
        rankingListProvider(RankingQuery(RankingKind.hell, date: date)),
      );
    }
    final waitingInitial =
        guildName.isNotEmpty &&
        [
          detailAsync,
          guildRankAsync,
          playerRankAsync,
          hellRankAsync,
        ].any((a) => a != null && a.isLoading && a.value == null);
    final detail = detailAsync?.value;
    final error = detail is QueryError
        ? _errorMessage(l10n, guildName, detail)
        : null;
    final derived = _derive(
      guildName,
      detail,
      guildRankAsync?.value,
      playerRankAsync?.value,
      hellRankAsync?.value,
    );

    if (date == null && derived.members.isNotEmpty) {
      final key = derived.members.map((m) => m.name.toLowerCase()).join('|');
      if (key != _lastMembersKey) {
        _lastMembersKey = key;
        _syncLastOnlineSnapshot(derived.members);
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _loadLastOnline(derived.members, force: false);
        });
      }
    }

    final Widget body;
    if (guildName.isEmpty) {
      body = _buildEmptyGuild(l10n, isDefaultUser);
    } else if (waitingInitial) {
      body = const Center(child: CircularProgressIndicator());
    } else if (error != null && derived.members.isEmpty) {
      body = _buildError(error);
    } else if (derived.members.isEmpty) {
      body = Center(child: Text(l10n.emptyGuildMembers));
    } else {
      body = ValueListenableBuilder<bool>(
        valueListenable: Stores.appSettingsStore.guildMemberCardsNotifier,
        builder: (context, cards, _) => _buildMemberView(cards, derived),
      );
    }
    if (widget.mode == GuildPageMode.embedded) {
      return body;
    }

    final Widget title;
    if (widget.mode == GuildPageMode.detail) {
      title = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(guildName),
          if (date != null)
            AppBarItem.text(
              MaterialLocalizations.of(context).formatShortDate(date),
            ),
        ],
      );
    } else {
      title = Column(
        crossAxisAlignment: .start,
        children: [
          Text(l10n.tabGuild),
          AppBarInfo(
            children: <Widget>[
              AppBarItem.currentUser(),
              AppBarItem.currentUserGuild(),
              if (date != null)
                Text(
                  MaterialLocalizations.of(context).formatShortDate(date),
                  style: const TextStyle(fontSize: 12.0),
                ),
            ],
          ),
        ],
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: title,
        actions: [
          if (isDesktopPlatform())
            ValueListenableBuilder<bool>(
              valueListenable: _refreshing,
              builder: (context, refreshing, _) => _GuildRefreshButton(
                isLoading: refreshing || waitingInitial,
                onPressed: _refresh,
              ),
            ),
          if (guildName.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.speed),
              tooltip: l10n.tabPlayerInfoAndWph,
              onPressed: () {
                FocusManager.instance.primaryFocus?.unfocus();
                context.openGuildWph(guildName);
              },
            ),
          const _MemberViewModeButton(),
          HistoryDateActions(date: date, onChanged: _onHistoryChanged),
        ],
      ),
      body: widget.mode == GuildPageMode.user
          ? SafeArea(top: false, child: body)
          : body,
    );
  }

  _GuildDerived _derive(
    String guildName,
    Object? detail,
    Object? guilds,
    Object? players,
    Object? hell,
  ) {
    final members = detail is SeasonQueryResult<GuildMember>
        ? _sortedMembers(detail.items)
        : const <GuildMember>[];
    final playerRankByName = <String, int>{};
    final seasonScoreByLower = <String, int>{};
    if (players is SeasonQueryResult<RankInfo>) {
      for (final p in players.items) {
        final key = p.name.toLowerCase();
        playerRankByName[key] = p.rank;
        seasonScoreByLower[key] = p.score;
      }
    }
    final hellRankByName = <String, int>{};
    if (hell is SeasonQueryResult<RankInfo>) {
      for (final h in hell.items) {
        hellRankByName[h.name.toLowerCase()] = h.rank;
      }
    }
    RankInfo? guildEntry;
    final guildMilestones = guilds is SeasonQueryResult<RankInfo>
        ? milestonesOf(guilds)
        : null;
    if (guilds is SeasonQueryResult<RankInfo>) {
      final lower = guildName.toLowerCase();
      for (final g in guilds.items) {
        if (g.name.toLowerCase() == lower) {
          guildEntry = g;
          break;
        }
      }
    }
    final SeasonRange? season = guilds is SeasonQueryResult<RankInfo>
        ? guilds.season
        : detail is SeasonQueryResult<GuildMember>
        ? detail.season
        : null;
    return _GuildDerived(
      members: members,
      playerRankByName: playerRankByName,
      hellRankByName: hellRankByName,
      seasonScoreByLower: seasonScoreByLower,
      guildRank: guildEntry?.rank,
      guildGapPrev: guildEntry?.gapPrev,
      guildPrevName: guildEntry?.prevName,
      guildGapNext: guildEntry?.gapNext,
      guildNextName: guildEntry?.nextName,
      guildMilestones: guildMilestones,
      season: season,
    );
  }

  /// 公会未配置提示
  Widget _buildEmptyGuild(AppLocalizations l10n, bool isDefaultUser) {
    final scheme = Theme.of(context).colorScheme;
    final message = isDefaultUser
        ? l10n.emptyGuildDefaultUserHint
        : l10n.emptyGuildHint;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline, size: 36.0, color: scheme.error),
            const SizedBox(height: 12.0),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: 16.0),
            FilledButton.icon(
              onPressed: () {
                FocusManager.instance.primaryFocus?.unfocus();
                context.openUserManagement();
              },
              icon: const Icon(Icons.group),
              label: Text(l10n.actionGoToUserManagement),
            ),
          ],
        ),
      ),
    );
  }

  /// 查询失败提示 + 重试
  Widget _buildError(String error) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline, size: 36.0, color: scheme.error),
            const SizedBox(height: 12.0),
            Text(
              error,
              textAlign: TextAlign.center,
              style: TextStyle(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: 16.0),
            FilledButton.icon(
              onPressed: _refresh,
              icon: const Icon(Icons.refresh),
              label: Text(AppLocalizations.of(context).actionRetry),
            ),
          ],
        ),
      ),
    );
  }

  void _openMember(GuildMember member) {
    FocusManager.instance.primaryFocus?.unfocus();
    context.openPlayerDetail(member.name);
  }

  /// 成员区：排名卡作为共同头部，成员在卡片/列表间形变切换
  Widget _buildMemberView(bool cards, _GuildDerived derived) {
    return RefreshIndicator(
      onRefresh: _refresh,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: UIs.padding.copyWith(bottom: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildRankBoard(derived),
            GuildMemberMorphView(
              cards: cards,
              items: _buildMorphItems(derived),
            ),
          ],
        ),
      ),
    );
  }

  List<GuildMemberMorphItem> _buildMorphItems(_GuildDerived derived) {
    final currentUser = ref.read(currentUsernameProvider);
    return [
      for (var index = 0; index < derived.members.length; index++)
        _buildMorphItem(index, derived.members[index], currentUser, derived),
    ];
  }

  GuildMemberMorphItem _buildMorphItem(
    int index,
    GuildMember member,
    String currentUser,
    _GuildDerived derived,
  ) {
    final lower = member.name.toLowerCase();
    final isSelf = lower == currentUser.toLowerCase();
    final info = _lastOnlineInfoByLower[lower];
    final seasonScore =
        info?.seasonalScore ?? derived.seasonScoreByLower[lower];
    final lastOnline = info?.lastOnline ?? '';
    final seasonRank = derived.playerRankByName[lower];
    final hellRank = derived.hellRankByName[lower];
    final reward =
        getRedCrystalFromPlayerRank(seasonRank ?? 0) +
        getRedCrystalFromHellModeRank(hellRank ?? 0);
    return GuildMemberMorphItem(
      rankText: '${index + 1}',
      name: member.name,
      isSelf: isSelf,
      lastOnline: lastOnline.isEmpty ? '-' : lastOnline,
      reward: reward,
      seasonRank: seasonRank,
      hellRank: hellRank,
      waveText: info == null ? '-' : info.wave.format(),
      seasonScoreText:
          '${seasonScore == null ? '-' : seasonScore.format()} (${member.score.format()})',
      scoreText: member.score.format(),
      onTap: () => _openMember(member),
    );
  }

  /// 公会排名卡
  Widget _buildRankBoard(_GuildDerived derived) {
    final l10n = AppLocalizations.of(context);
    final totalScore = derived.members.fold<int>(0, (sum, m) => sum + m.score);
    final String guild = widget.guildName ?? ref.read(currentUserGuildProvider);
    final guildRank = derived.guildRank;
    return RankBoardCard(
      icon: Icons.flag_circle,
      title: l10n.guild,
      previous: guildRank != null && derived.guildGapPrev != null
          ? RankBoardRow(
              rank: guildRank - 1,
              name: derived.guildPrevName ?? '',
              gapText: '+${derived.guildGapPrev!.format()}',
              gapColor: Colors.red,
            )
          : null,
      current: RankBoardRow(
        rank: guildRank,
        name: guild,
        value: totalScore.format(),
        highlight: true,
      ),
      next: guildRank != null && derived.guildGapNext != null
          ? RankBoardRow(
              rank: guildRank + 1,
              name: derived.guildNextName ?? '',
              gapText: '-${derived.guildGapNext!.format()}',
              gapColor: Colors.green,
            )
          : null,
      selfScore: totalScore,
      milestones: derived.guildMilestones,
      formatScore: (value) => value.format(),
      season: derived.season,
    );
  }
}

class _GuildDerived {
  const _GuildDerived({
    required this.members,
    required this.playerRankByName,
    required this.hellRankByName,
    required this.seasonScoreByLower,
    required this.guildRank,
    required this.guildGapPrev,
    required this.guildPrevName,
    required this.guildGapNext,
    required this.guildNextName,
    required this.guildMilestones,
    required this.season,
  });

  final List<GuildMember> members;
  final Map<String, int> playerRankByName;
  final Map<String, int> hellRankByName;
  final Map<String, int> seasonScoreByLower;
  final int? guildRank;
  final int? guildGapPrev;
  final String? guildPrevName;
  final int? guildGapNext;
  final String? guildNextName;
  final Map<int, RankMilestone>? guildMilestones;
  final SeasonRange? season;
}

/// 成员展示模式切换：卡片 / 列表
class _MemberViewModeButton extends StatelessWidget {
  const _MemberViewModeButton();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final store = Stores.appSettingsStore;
    return ValueListenableBuilder<bool>(
      valueListenable: store.guildMemberCardsNotifier,
      builder: (context, cards, _) => IconButton(
        tooltip: l10n.tooltipViewMode,
        icon: Icon(cards ? Icons.grid_view_outlined : Icons.view_list_outlined),
        onPressed: () => store.setGuildMemberCards(!cards),
      ),
    );
  }
}
