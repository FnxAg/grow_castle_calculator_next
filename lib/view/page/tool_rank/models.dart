import 'package:grow_castle_calculator_next/core/src/ranking/ranking_kind.dart';
import 'package:grow_castle_calculator_next/l10n/app_localizations.dart';

export 'package:grow_castle_calculator_next/core/src/ranking/ranking_kind.dart';

String rankingKindLabel(AppLocalizations l10n, RankingKind kind) =>
    switch (kind) {
      RankingKind.player => l10n.rankingKindPlayer,
      RankingKind.guild => l10n.rankingKindGuild,
      RankingKind.hell => l10n.rankingKindHell,
    };

/// 归一化后的榜单行
class RankRow {
  const RankRow({
    required this.rank,
    required this.name,
    required this.score,
    this.gapPrev,
    this.gapNext,
  });

  final int rank;
  final String name;
  final int score;
  final int? gapPrev;
  final int? gapNext;
}
