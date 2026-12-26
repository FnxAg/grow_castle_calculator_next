/// 首页排名概览：由共享榜单 provider 派生
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grow_castle_calculator_next/core/service/api.dart';
import 'package:grow_castle_calculator_next/core/src/ranking/ranking_kind.dart';
import 'package:grow_castle_calculator_next/core/src/ranking/ranking_milestones.dart';
import 'package:grow_castle_calculator_next/core/src/reward/reward.dart' as reward;
import 'package:grow_castle_calculator_next/provider/ranking/ranking_provider.dart';
import 'package:grow_castle_calculator_next/provider/userdata/user_data_selectors.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'home_ranking_provider.g.dart';

/// 首页排名卡的派生数据
class HomeRankingSummary {
  const HomeRankingSummary({
    this.playerRank,
    this.playerGapPrev,
    this.playerPrevName,
    this.playerGapNext,
    this.playerNextName,
    this.playerMilestones,
    this.playerSeason,
    this.guildRank,
    this.guildGapPrev,
    this.guildPrevName,
    this.guildGapNext,
    this.guildNextName,
    this.guildMilestones,
    this.guildSeason,
    this.hellRank,
    this.hellGapPrev,
    this.hellPrevName,
    this.hellGapNext,
    this.hellNextName,
    this.hellScore,
    this.hellMilestones,
    this.hellSeason,
  });

  static const empty = HomeRankingSummary();

  final int? playerRank;
  final int? playerGapPrev;
  final String? playerPrevName;
  final int? playerGapNext;
  final String? playerNextName;
  final Map<int, RankMilestone>? playerMilestones;
  final SeasonRange? playerSeason;

  final int? guildRank;
  final int? guildGapPrev;
  final String? guildPrevName;
  final int? guildGapNext;
  final String? guildNextName;
  final Map<int, RankMilestone>? guildMilestones;
  final SeasonRange? guildSeason;

  final int? hellRank;
  final int? hellGapPrev;
  final String? hellPrevName;
  final int? hellGapNext;
  final String? hellNextName;
  final int? hellScore;
  final Map<int, RankMilestone>? hellMilestones;
  final SeasonRange? hellSeason;

  int get redCrystalFromPlayerRank =>
      reward.getRedCrystalFromPlayerRank(playerRank ?? 0);
  int get redCrystalFromHellModeRank =>
      reward.getRedCrystalFromHellModeRank(hellRank ?? 0);
  int get crystalReward =>
      redCrystalFromPlayerRank + redCrystalFromHellModeRank;
  int get boxReward => reward.getItemBoxFromGuildRank(guildRank ?? 0);
}

@Riverpod(keepAlive: true)
HomeRankingSummary homeRanking(Ref ref) {
  final isDefault = ref.watch(currentUserProvider.select((u) => u.isDefault));
  if (isDefault) return HomeRankingSummary.empty;
  final username = ref.watch(currentUsernameProvider);
  final guild = ref.watch(currentUserGuildProvider).trim();

  final players = ref
      .watch(rankingListProvider(const RankingQuery(RankingKind.player)))
      .value;
  final hell = ref
      .watch(rankingListProvider(const RankingQuery(RankingKind.hell)))
      .value;
  final guilds = guild.isEmpty
      ? null
      : ref
            .watch(rankingListProvider(const RankingQuery(RankingKind.guild)))
            .value;

  final lowerName = username.toLowerCase();
  final lowerGuild = guild.toLowerCase();

  RankInfo? find(SeasonQueryResult<RankInfo>? result, String key) {
    if (result == null) return null;
    for (final item in result.items) {
      if (item.name.toLowerCase() == key) return item;
    }
    return null;
  }

  SeasonQueryResult<RankInfo>? asResult(Object? value) =>
      value is SeasonQueryResult<RankInfo> ? value : null;

  final playerResult = asResult(players);
  final hellResult = asResult(hell);
  final guildResult = asResult(guilds);
  final player = find(playerResult, lowerName);
  final hellEntry = find(hellResult, lowerName);
  final guildEntry = guild.isEmpty ? null : find(guildResult, lowerGuild);

  return HomeRankingSummary(
    playerRank: player?.rank,
    playerGapPrev: player?.gapPrev,
    playerPrevName: player?.prevName,
    playerGapNext: player?.gapNext,
    playerNextName: player?.nextName,
    playerMilestones: playerResult == null ? null : milestonesOf(playerResult),
    playerSeason: playerResult?.season,
    guildRank: guildEntry?.rank,
    guildGapPrev: guildEntry?.gapPrev,
    guildPrevName: guildEntry?.prevName,
    guildGapNext: guildEntry?.gapNext,
    guildNextName: guildEntry?.nextName,
    guildMilestones: guildResult == null ? null : milestonesOf(guildResult),
    guildSeason: guildResult?.season,
    hellRank: hellEntry?.rank,
    hellGapPrev: hellEntry?.gapPrev,
    hellPrevName: hellEntry?.prevName,
    hellGapNext: hellEntry?.gapNext,
    hellNextName: hellEntry?.nextName,
    hellScore: hellEntry?.score,
    hellMilestones: hellResult == null ? null : milestonesOf(hellResult),
    hellSeason: hellResult?.season,
  );
}
