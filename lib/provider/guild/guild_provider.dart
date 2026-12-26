/// 公会数据的 Riverpod 状态层
library;

import 'package:grow_castle_calculator_next/core/service/api.dart';
import 'package:grow_castle_calculator_next/provider/ranking/ranking_provider.dart';
import 'package:grow_castle_calculator_next/provider/userdata/user_data_selectors.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'guild_provider.g.dart';

/// 当前用户所在公会的总分（跟随公会详情缓存同步）
@Riverpod(keepAlive: true)
int? guildTotalScore(Ref ref) {
  final guild = ref.watch(currentUserGuildProvider).trim();
  if (guild.isEmpty) return null;
  final result = ref.watch(guildDetailProvider(GuildDetailQuery(guild)));
  final detail = result.value;
  if (detail is! SeasonQueryResult<GuildMember>) return null;
  return detail.items.fold<int>(0, (sum, member) => sum + member.score);
}
