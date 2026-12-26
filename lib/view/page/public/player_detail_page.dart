import 'dart:async';

import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grow_castle_calculator_next/core/extension/num.dart';
import 'package:grow_castle_calculator_next/core/service/api.dart';
import 'package:grow_castle_calculator_next/core/src/ranking/ranking_kind.dart';
import 'package:grow_castle_calculator_next/core/src/reward/reward.dart';
import 'package:grow_castle_calculator_next/data/res/store.dart';
import 'package:grow_castle_calculator_next/icon/box.dart';
import 'package:grow_castle_calculator_next/icon/crystal.dart';
import 'package:grow_castle_calculator_next/l10n/app_localizations.dart';
import 'package:grow_castle_calculator_next/provider/ranking/ranking_provider.dart';
import 'package:grow_castle_calculator_next/provider/userdata/user_data_selectors.dart';
import 'package:grow_castle_calculator_next/utils/ui.dart';
import 'package:grow_castle_calculator_next/view/extension/context_l10n.dart';
import 'package:grow_castle_calculator_next/view/widget/card/cards.dart';
import 'package:grow_castle_calculator_next/view/widget/pill_chip/pill_chip.dart';
import 'package:grow_castle_calculator_next/view/widget/section_header.dart';
import 'package:grow_castle_calculator_next/view/widget/wph_grid.dart';
import 'package:material_ui/material_ui.dart';

/// 玩家详情页
class PlayerDetailPage extends ConsumerStatefulWidget {
  const PlayerDetailPage({super.key, required this.playerName});

  final String playerName;

  @override
  ConsumerState<PlayerDetailPage> createState() => _PlayerDetailPageState();
}

class _PlayerDetailPageState extends ConsumerState<PlayerDetailPage>
    with TickerProviderStateMixin {
  bool _loading = true;
  String? _error;
  PlayerQueryResult? _result;

  final ScrollController _scrollController = ScrollController();
  bool _showCard = true;

  late final AnimationController _cardController;
  late final CurvedAnimation _cardAnimation;

  List<SeasonWphGroup>? _wphHistory;

  @override
  void initState() {
    super.initState();

    _cardController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
      value: 1.0,
    );
    _cardAnimation = CurvedAnimation(
      parent: _cardController,
      curve: Curves.easeInOutCubic,
    );
    _scrollController.addListener(_handleScroll);
    _load();
  }

  void _handleScroll() {
    final direction = _scrollController.position.userScrollDirection;
    if (direction == ScrollDirection.reverse && _showCard) {
      _showCard = false;
      _cardController.reverse();
    } else if (direction == ScrollDirection.forward && !_showCard) {
      _showCard = true;
      _cardController.forward();
    }
  }

  @override
  void didUpdateWidget(covariant PlayerDetailPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.playerName != widget.playerName) {
      _wphHistory = null;
      _result = null;
      _load();
    }
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_handleScroll)
      ..dispose();
    _cardAnimation.dispose();
    _cardController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    final thirdPartyEnabled =
        Stores.appSettingsStore.thirdPartyApiEnabledNotifier.value;
    // 榜单数据由 Riverpod 管理，失焦重进时按 TTL 刷新
    for (final kind in const [RankingKind.player, RankingKind.hell]) {
      unawaited(
        ref
            .read(rankingListProvider(RankingQuery(kind)).notifier)
            .refreshIfStale(),
      );
    }
    final (result, history) = thirdPartyEnabled
        ? await (
            PlayerApiService.query(widget.playerName),
            PlayerApiService.queryPlayerWphHistory(
              widget.playerName,
              Stores.appSettingsStore.apiUrlNotifier.value,
              username: ref.read(currentUsernameProvider),
              guild: ref.read(currentUserGuildProvider),
            ),
          ).wait
        : await (
            PlayerApiService.query(widget.playerName),
            Future<Object?>.value(null),
          ).wait;

    if (!mounted) return;
    final l10n = AppLocalizations.of(context);
    setState(() {
      _loading = false;
      if (result is PlayerQueryResult) {
        _result = result;
        if (history is List<SeasonWphGroup>) {
          _wphHistory = history;
        }
      } else if (result is QueryError) {
        _error = _errorMessage(l10n, result);
      }
    });
  }

  String _errorMessage(AppLocalizations l10n, QueryError error) {
    return switch (error) {
      NameNotFound() => l10n.errorSeasonDataNotFound(widget.playerName),
      EmptyData() => l10n.emptyData,
      TimeoutError() => l10n.errorQueryTimeout,
      NetworkError(:final message) => message,
    };
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.playerName),
        bottom: _loading
            ? const PreferredSize(
                preferredSize: Size.fromHeight(3.0),
                child: LinearProgressIndicator(minHeight: 3.0),
              )
            : null,
      ),
      body: SafeArea(top: false, child: _buildBody()),
    );
  }

  Widget _buildBody() {
    if (_loading && _result == null) return const SizedBox.shrink();
    if (_error != null) {
      return _buildError();
    }
    final r = _result!;
    if (r.wave == 0 && r.queryDate.isEmpty) {
      return _buildBanned();
    }
    return _buildResult(r);
  }

  Widget _buildError() {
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
              _error!,
              textAlign: TextAlign.center,
              style: TextStyle(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: 16.0),
            FilledButton.icon(
              onPressed: _load,
              icon: const Icon(Icons.refresh),
              label: Text(AppLocalizations.of(context).actionRetry),
            ),
          ],
        ),
      ),
    );
  }

  /// 已封禁提示
  Widget _buildBanned() {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.block, size: 36.0, color: scheme.error),
          const SizedBox(height: 12.0),
          Text(
            AppLocalizations.of(context).errorPlayerBanned(widget.playerName),
            textAlign: TextAlign.center,
            style: TextStyle(color: scheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }

  Widget _buildResult(PlayerQueryResult r) {
    final l10n = AppLocalizations.of(context);
    final english = context.isCompactUnitEnglish;
    final traditional = context.isTraditionalChineseLocale;
    final scheme = Theme.of(context).colorScheme;
    final wph = ref.watch(theoreticalWphProvider);
    final dataExists = _wphHistory != null && _wphHistory!.isNotEmpty;
    final players =
        ref
            .watch(
              rankingListProvider(const RankingQuery(RankingKind.player)),
            )
            .value;
    final hell =
        ref
            .watch(rankingListProvider(const RankingQuery(RankingKind.hell)))
            .value;
    final lowerName = widget.playerName.toLowerCase();
    int? playerRank;
    int? hellScore;
    int? hellRank;
    if (players is SeasonQueryResult<RankInfo>) {
      for (final player in players.items) {
        if (player.name.toLowerCase() == lowerName) {
          playerRank = player.rank;
          break;
        }
      }
    }
    if (hell is SeasonQueryResult<RankInfo>) {
      for (final player in hell.items) {
        if (player.name.toLowerCase() == lowerName) {
          hellScore = player.score;
          hellRank = player.rank;
          break;
        }
      }
    }
    final reward =
        getRedCrystalFromPlayerRank(playerRank ?? 0) +
        getRedCrystalFromHellModeRank(hellRank ?? 0);
    final isCurrentUser =
        widget.playerName.toLowerCase() ==
        ref.watch(currentUsernameProvider).toLowerCase();
    final lastOnline = PlayerApiService.formatLastOnline(
      r.queryDate,
      DateTime.now(),
    );
    return RefreshIndicator(
      onRefresh: _load,
      child: Stack(
        children: [
          Positioned.fill(
            child: ListView(
              controller: _scrollController,
              padding: UIs.padding,
              children: <Widget>[
                if (dataExists) ...[
                  for (final group in _wphHistory!) ...[
                    SectionHeader(group.season),
                    WphGrid(
                      wphs: group.wphs,
                      wph: isCurrentUser ? wph : inferPassiveWph(group.wphs),
                    ),
                  ],
                  const SizedBox(height: 8.0),
                  Center(
                    child: Text(
                      l10n.thirdPartyApiDisclaimer,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                  const SizedBox(height: 32.0),
                ],
              ],
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: !dataExists ? null : 0,
            top: !dataExists ? 0 : null,
            child: IgnorePointer(
              ignoring: !_showCard,
              child: SizeTransition(
                sizeFactor: _cardAnimation,
                alignment: Alignment.topCenter,
                child: Padding(
                  padding: UIs.padding.copyWith(top: 8.0, bottom: dataExists ? 8.0 : 24.0),
                  child: SummaryCard(
                    cardType: CardType.glass,
                    children: <Widget>[
                      SummaryRow(
                        leading: Icon(Icons.emoji_events),
                        title: Text(l10n.totalWave),
                        trailing: SummaryRow.text(r.wave.format()),
                      ),
                      SummaryRow(
                        leading: Icon(Icons.eco),
                        title: Text(l10n.seasonWave),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (playerRank != null) ...[
                              PillChip(
                                text: '#$playerRank',
                                leading: const Icon(Icons.eco),
                              ),
                              const SizedBox(width: 8.0),
                            ],
                            SummaryRow.text(r.seasonalScore.format()),
                          ],
                        ),
                      ),
                      if (hellScore != null)
                        SummaryRow(
                          leading: Icon(Icons.all_inclusive),
                          title: Text(l10n.hellMode),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (hellRank != null) ...[
                                PillChip(
                                  text: '#$hellRank',
                                  leading: const Icon(Icons.all_inclusive),
                                ),
                                const SizedBox(width: 8.0),
                              ],
                              SummaryRow.text(
                                hellScore.formatCompact(
                                  english: english,
                                  traditional: traditional,
                                  englishStyle: .standard,
                                ),
                              ),
                            ],
                          ),
                        ),
                      if (reward > 0)
                        SummaryRow(
                          leading: BoxIcon(
                            size: SummaryRow.leadingIconSize,
                            color: scheme.primary,
                          ),
                          title: Text(l10n.reward),
                          trailing: PillChip(
                            leading: CrystalIcon(
                              size: PillChip.leadingIconSize,
                              color: scheme.primary,
                            ),
                            text: '$reward',
                          ),
                        ),
                      SummaryRow(
                        leading: Icon(Icons.schedule),
                        title: Text(l10n.lastOnline),
                        trailing: SummaryRow.text('$lastOnline ago'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
