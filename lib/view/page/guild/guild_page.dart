import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grow_castle_calculator_next/core/extension/num.dart';
import 'package:grow_castle_calculator_next/core/service/api.dart';
import 'package:grow_castle_calculator_next/core/service/last_online_cache.dart';
import 'package:grow_castle_calculator_next/core/service/ranking_cache.dart';
import 'package:grow_castle_calculator_next/core/src/ranking/ranking_milestones.dart';
import 'package:grow_castle_calculator_next/core/src/reward/reward.dart';
import 'package:grow_castle_calculator_next/data/res/store.dart';
import 'package:grow_castle_calculator_next/l10n/app_localizations.dart';
import 'package:grow_castle_calculator_next/provider/guild/guild_provider.dart';
import 'package:grow_castle_calculator_next/provider/userdata/user_data_provider.dart';
import 'package:grow_castle_calculator_next/provider/userdata/user_data_selectors.dart';
import 'package:grow_castle_calculator_next/utils/date.dart';
import 'package:grow_castle_calculator_next/utils/ui.dart';
import 'package:grow_castle_calculator_next/view/navigation/app_navigator.dart';
import 'package:grow_castle_calculator_next/view/page/guild/guild_member_morph.dart';
import 'package:grow_castle_calculator_next/view/responsive/breakpoints.dart';
import 'package:grow_castle_calculator_next/view/widget/app_bar/app_bar_info.dart';
import 'package:grow_castle_calculator_next/view/widget/app_bar/app_bar_item.dart';
import 'package:grow_castle_calculator_next/view/widget/app_bar/history_date_actions.dart';
import 'package:grow_castle_calculator_next/view/widget/app_bar/season_indicator.dart';
import 'package:grow_castle_calculator_next/view/widget/card/cards.dart';
import 'package:grow_castle_calculator_next/view/widget/notice/top_notice.dart';
import 'package:material_ui/material_ui.dart';

/// 公会页
class GuildPage extends ConsumerStatefulWidget {
  const GuildPage({
    super.key,
    this.guildName,
    this.userHeader = true,
    this.initialDate,
  });

  final String? guildName;
  final bool userHeader;

  /// 初始历史日期；null 表示当前赛季
  final DateTime? initialDate;

  @override
  ConsumerState<GuildPage> createState() => _GuildPageState();
}

/// 公会成员详情页
class GuildDetailPage extends StatefulWidget {
  const GuildDetailPage({super.key, required this.guildName, this.initialDate});

  final String guildName;

  /// 初始历史日期；null 表示当前赛季
  final DateTime? initialDate;

  @override
  State<GuildDetailPage> createState() => _GuildDetailPageState();
}

class _GuildDetailPageState extends State<GuildDetailPage> {
  late DateTime? _date = widget.initialDate;

  @override
  Widget build(BuildContext context) {
    final date = _date;
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.guildName),
            if (date != null) AppBarItem.text(formatHistoryDate(date)),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.speed),
            tooltip: AppLocalizations.of(context).tabCheckCurrentUserWph,
            onPressed: () => context.openGuildWph(widget.guildName),
          ),
          const _MemberViewModeButton(),
          HistoryDateActions(
            date: date,
            onChanged: (value) => setState(() => _date = value),
          ),
        ],
      ),
      body: GuildPage(
        key: ValueKey(date),
        guildName: widget.guildName,
        userHeader: false,
        initialDate: date,
      ),
    );
  }
}

class _GuildPageState extends ConsumerState<GuildPage> {
  bool _firstLoading = true;
  bool _loading = true;
  String? _error;

  bool _emptyGuild = false;
  bool _emptyGuildIsDefaultUser = false;

  int? _guildRank;
  int? _guildGapPrev;
  String? _guildPrevName;
  int? _guildGapNext;
  String? _guildNextName;
  Map<int, RankMilestone>? _guildMilestones;
  List<GuildMember> _members = const [];

  /// 历史模式所选日期；null 表示当前赛季
  DateTime? _historyDate;

  /// 历史数据返回的赛季
  final ValueNotifier<SeasonRange?> _historySeasonNotifier =
      ValueNotifier<SeasonRange?>(null);

  /// 丢弃过期请求的结果（快速切换日期时）
  int _loadToken = 0;

  Map<String, int> _playerRankByName = {};
  Map<String, int> _hellRankByName = {};
  Map<String, int> _seasonScoreByLower = {};
  Map<String, CachedPlayerInfo> _playerInfoByLower = {};
  final Set<String> _lastOnlineAttempted = {};

  @override
  void initState() {
    super.initState();
    _historyDate = widget.initialDate;
    ref.listenManual(userReloadSignalProvider, (_, _) {
      if (!mounted) return;
      reloadForCurrentUser();
    });
    _load();
  }

  @override
  void dispose() {
    _historySeasonNotifier.dispose();
    super.dispose();
  }

  /// 切换历史日期（null 回到当前赛季）
  void _onHistoryChanged(DateTime? date) {
    setState(() {
      _historyDate = date;
      _members = const [];
      _playerRankByName = {};
      _hellRankByName = {};
      _seasonScoreByLower = {};
      _playerInfoByLower = {};
      _guildRank = null;
      _guildGapPrev = null;
      _guildPrevName = null;
      _guildGapNext = null;
      _guildNextName = null;
      _guildMilestones = null;
      _historySeasonNotifier.value = null;
    });
    _load();
  }

  /// 切换用户
  void reloadForCurrentUser() {
    setState(() {
      _members = const [];
    });
    _load();
  }

  /// 加载公会数据
  Future<void> _load({bool force = false}) async {
    final String rawGuild =
        widget.guildName ?? ref.read(currentUserGuildProvider);
    final guild = rawGuild.trim();
    final date = _historyDate;
    final token = ++_loadToken;
    final hasContent = _members.isNotEmpty;
    setState(() {
      _loading = true;
      _firstLoading = !hasContent;
      _error = null;
      _emptyGuild = false;
    });
    if (guild.isEmpty) {
      setState(() {
        _loading = false;
        _firstLoading = false;
        if (!hasContent) {
          _emptyGuild = true;
          _emptyGuildIsDefaultUser = ref.read(currentUserProvider).isDefault;
        }
      });
      return;
    }

    final (detail, guilds, players, hell) = await (
      date == null
          ? RankingCache.guildDetail(guild, force: hasContent || force)
          : RankingCache.guildDetailAt(guild, date, force: force),
      date == null
          ? RankingCache.guildRanking(force: force)
          : RankingCache.guildRankingAt(date, force: force),
      date == null
          ? RankingCache.playerRanking(force: force)
          : RankingCache.playerRankingAt(date, force: force),
      date == null
          ? RankingCache.hellRanking(force: force)
          : RankingCache.hellRankingAt(date, force: force),
    ).wait;

    if (!mounted || token != _loadToken) return;
    final l10n = AppLocalizations.of(context);
    // 历史模式没有"上次在线"
    final lastOnlineEnabled =
        date == null &&
        Stores.appSettingsStore.autoLastOnlineEnabledNotifier.value;

    String? refreshFailure;
    var membersLoaded = false;
    setState(() {
      if (!lastOnlineEnabled) {
        _loading = false;
      }
      _firstLoading = false;

      _playerRankByName = {};
      _seasonScoreByLower = {};
      if (players is SeasonQueryResult<RankInfo>) {
        for (final p in players.items) {
          final key = p.name.toLowerCase();
          _playerRankByName[key] = p.rank;
          _seasonScoreByLower[key] = p.score;
        }
      }
      _hellRankByName = {};
      if (hell is SeasonQueryResult<RankInfo>) {
        for (final h in hell.items) {
          _hellRankByName[h.name.toLowerCase()] = h.rank;
        }
      }

      if (detail is SeasonQueryResult<GuildMember>) {
        final members = List<GuildMember>.from(detail.items);
        members.sort((a, b) => b.score.compareTo(a.score));
        _members = members;
        _error = null;
        if (date != null) {
          _historySeasonNotifier.value = detail.season;
        }
        _playerInfoByLower = {};
        if (lastOnlineEnabled) {
          for (final m in members) {
            final info = LastOnlineCache.cached(m.name);
            if (info != null) _playerInfoByLower[m.name.toLowerCase()] = info;
          }
        }
        membersLoaded = true;
      } else if (detail is QueryError) {
        if (hasContent) {
          refreshFailure = _errorMessage(l10n, guild, detail);
        } else {
          _error = _errorMessage(l10n, guild, detail);
        }
      }

      _guildRank = null;
      _guildGapPrev = null;
      _guildGapNext = null;
      if (guilds is SeasonQueryResult<RankInfo>) {
        for (final g in guilds.items) {
          if (g.name.toLowerCase() == guild.toLowerCase()) {
            _guildRank = g.rank;
            // 上一名/下一名分差（解析榜单时已算好）
            _guildGapPrev = g.gapPrev;
            _guildPrevName = g.prevName;
            _guildGapNext = g.gapNext;
            _guildNextName = g.nextName;
            break;
          }
        }
      }
      _guildMilestones = guilds is SeasonQueryResult<RankInfo>
          ? milestonesOf(guilds)
          : null;
    });

    // 历史数据不写入当前用户的总分统计
    if (membersLoaded && widget.guildName == null && date == null) {
      ref.read(guildTotalScoreProvider.notifier).publishFromMembers(_members);
    }

    // 本地副本
    final failure = refreshFailure;
    if (failure != null) {
      showTopNotice(
        context,
        message: l10n.snackRefreshFailed(failure),
        noticeType: NoticeType.error,
      );
    }

    // 成员列表加载成功且开关开启才发起各成员"上次在线"查询
    final loadLastOnline = membersLoaded && lastOnlineEnabled;
    if (loadLastOnline) {
      await Future.wait([
        for (final m in _members)
          if (force || _lastOnlineAttempted.add(m.name.toLowerCase()))
            LastOnlineCache.fetch(m.name, force: force).then<void>((value) {
              if (!mounted || token != _loadToken || value == null) return;
              final key = m.name.toLowerCase();
              setState(() {
                _playerInfoByLower[key] = value;
              });
            }, onError: (_, _) {}),
      ]);
    }
    if (mounted && token == _loadToken) {
      setState(() {
        _loading = false;
      });
    }
  }

  /// 下拉刷新
  Future<void> _refresh() async {
    final String rawGuild =
        widget.guildName ?? ref.read(currentUserGuildProvider);
    final guild = rawGuild.trim();
    // 历史模式只刷新历史数据，不同步当前用户
    if (_historyDate == null) {
      final result = await ref.read(usersProvider.notifier).syncCurrentUser();
      if (!mounted) return;
      final l10n = AppLocalizations.of(context);
      if (result is QueryError) {
        showTopNotice(
          context,
          message: l10n.snackSyncFailed(_errorMessage(l10n, guild, result)),
          noticeType: NoticeType.error,
        );
      }
    }
    // 强制刷新公会成员与三榜单
    await _load(force: true);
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

    final appBarInfo = AppBarInfo(
      children: <Widget>[
        AppBarItem.currentUser(),
        AppBarItem.currentUserGuild(),
        if (date != null)
          Text(formatHistoryDate(date), style: const TextStyle(fontSize: 12.0)),
        SeasonIndicator(
          notifier: date == null
              ? RankingCache.guildSeasonNotifier
              : _historySeasonNotifier,
        ),
      ],
    );

    final Widget body;
    if (_firstLoading) {
      body = const Center(child: CircularProgressIndicator());
      // 公会未配置
    } else if (_error != null || _emptyGuild) {
      body = _buildError();
    } else if (_members.isEmpty) {
      body = Center(child: Text(l10n.emptyGuildMembers));
    } else {
      body = ValueListenableBuilder<bool>(
        valueListenable: Stores.appSettingsStore.guildMemberCardsNotifier,
        builder: (context, cards, _) => _buildMemberView(cards),
      );
    }
    // 作为公会榜详情页嵌入外层 Scaffold 时，不带用户页外壳
    if (!widget.userHeader) {
      return body;
    }
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: .start,
          children: [Text(l10n.tabGuild), appBarInfo],
        ),
        actions: [
          if (isDesktopPlatform())
            IconButton(
              onPressed: _refresh,
              tooltip: l10n.tooltipFetchData,
              icon: !_loading
                  ? Icon(Icons.cloud_sync)
                  : SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2.0),
                    ),
            ),
          if (guildName.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.speed),
              tooltip: l10n.tabCheckCurrentUserWph,
              onPressed: () {
                FocusManager.instance.primaryFocus?.unfocus();
                context.openGuildWph(guildName);
              },
            ),
          const _MemberViewModeButton(),
          HistoryDateActions(date: date, onChanged: _onHistoryChanged),
        ],
      ),
      body: SafeArea(top: false, child: body),
    );
  }

  /// 查询失败提示 + 操作按钮，公会未配置时跳转用户管理，网络类错误重试
  Widget _buildError() {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final message = _emptyGuild
        ? (_emptyGuildIsDefaultUser
              ? l10n.emptyGuildDefaultUserHint
              : l10n.emptyGuildHint)
        : _error!;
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
            // 公会未配置
            if (_emptyGuild)
              FilledButton.icon(
                onPressed: () {
                  FocusManager.instance.primaryFocus?.unfocus();
                  context.openUserManagement();
                },
                icon: const Icon(Icons.group),
                label: Text(l10n.actionGoToUserManagement),
              )
            else
              FilledButton.icon(
                onPressed: _load,
                icon: const Icon(Icons.refresh),
                label: Text(l10n.actionRetry),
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
  Widget _buildMemberView(bool cards) {
    return RefreshIndicator(
      onRefresh: _refresh,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: UIs.padding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildRankBoard(),
            GuildMemberMorphView(cards: cards, items: _buildMorphItems()),
          ],
        ),
      ),
    );
  }

  List<GuildMemberMorphItem> _buildMorphItems() {
    final currentUser = ref.read(currentUsernameProvider);
    return [
      for (var index = 0; index < _members.length; index++)
        _buildMorphItem(index, _members[index], currentUser),
    ];
  }

  GuildMemberMorphItem _buildMorphItem(
    int index,
    GuildMember member,
    String currentUser,
  ) {
    final lower = member.name.toLowerCase();
    final isSelf = lower == currentUser.toLowerCase();
    final info = _playerInfoByLower[lower];
    final seasonScore = info?.seasonalScore ?? _seasonScoreByLower[lower];
    final lastOnline = info?.lastOnline ?? '';
    final seasonRank = _playerRankByName[lower];
    final hellRank = _hellRankByName[lower];
    final reward =
        getRedCrystalFromPlayerRank(seasonRank ?? 0) +
        getRedCrystalFromHellModeRank(hellRank ?? 0);
    return GuildMemberMorphItem(
      rankText: '${index + 1}',
      name: member.name,
      isSelf: isSelf,
      lastOnline: lastOnline.isEmpty ? '—' : lastOnline,
      reward: reward,
      seasonRank: seasonRank,
      hellRank: hellRank,
      waveText: info == null ? '—' : info.wave.format(),
      seasonScoreText:
          '${seasonScore == null ? '—' : seasonScore.format()} (${member.score.format()})',
      scoreText: member.score.format(),
      onTap: () => _openMember(member),
    );
  }

  /// 公会排名卡
  Widget _buildRankBoard() {
    final l10n = AppLocalizations.of(context);
    final totalScore = _members.fold<int>(0, (sum, m) => sum + m.score);
    final String guild = widget.guildName ?? ref.read(currentUserGuildProvider);
    return RankBoardCard(
      icon: Icons.flag_circle,
      title: l10n.guild,
      previous: _guildRank != null && _guildGapPrev != null
          ? RankBoardRow(
              rank: _guildRank! - 1,
              name: _guildPrevName ?? '',
              gapText: '+${_guildGapPrev!.format()}',
              gapColor: Colors.red,
            )
          : null,
      current: RankBoardRow(
        rank: _guildRank,
        name: guild,
        value: totalScore.format(),
        highlight: true,
      ),
      next: _guildRank != null && _guildGapNext != null
          ? RankBoardRow(
              rank: _guildRank! + 1,
              name: _guildNextName ?? '',
              gapText: '-${_guildGapNext!.format()}',
              gapColor: Colors.green,
            )
          : null,
      selfScore: totalScore,
      milestones: _guildMilestones,
      formatScore: (value) => value.format(),
      seasonNotifier: _historyDate == null
          ? RankingCache.guildSeasonNotifier
          : _historySeasonNotifier,
    );
  }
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
