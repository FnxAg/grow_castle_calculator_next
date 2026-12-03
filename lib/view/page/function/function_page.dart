import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grow_castle_calculator_next/core/extension/num.dart';
import 'package:grow_castle_calculator_next/l10n/app_localizations.dart';
import 'package:grow_castle_calculator_next/provider/userdata/user_data_selectors.dart';
import 'package:grow_castle_calculator_next/utils/divider.dart';
import 'package:grow_castle_calculator_next/utils/ui.dart';
import 'package:grow_castle_calculator_next/view/extension/context_l10n.dart';
import 'package:grow_castle_calculator_next/view/navigation/app_navigator.dart';
import 'package:grow_castle_calculator_next/view/responsive/breakpoints.dart';
import 'package:grow_castle_calculator_next/view/widget/app_bar/app_bar_info.dart';
import 'package:grow_castle_calculator_next/view/widget/app_bar/app_bar_item.dart';
import 'package:grow_castle_calculator_next/view/widget/card/cards.dart';
import 'package:material_ui/material_ui.dart';

/// 当前用户的功能页
class FunctionPage extends ConsumerWidget {
  const FunctionPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final userdata = ref.watch(currentUserProvider);
    final dhSkip = switch (userdata.devilHornSkip) {
      2 => 'DH1',
      3 => 'DH2',
      4 => 'DH3',
      5 => 'DH4',
      6 => 'DH5',
      _ => '',
    };

    final appBarInfo = AppBarInfo(
      children: <Widget>[
        AppBarItem.currentUser(),
        AppBarItem.currentUserLastOnline(),
        AppBarItem.currentUserGuild(),
      ],
    );

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [Text(l10n.tabFunction), appBarInfo],
        ),
      ),
      body: ListView(
        padding: UIs.padding.copyWith(bottom: context.shellBottomInset),
        children: [
          CardTile(
            leading: const Icon(Icons.castle),
            title: Text(l10n.tabFormation),
            subtitle: Text(
              dividerText([
                (userdata.gp.toStringAsFixed(3)),
                (userdata.gpCN.toStringAsFixed(3)),
              ]),
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.openBuildCalc(),
          ),
          CardTile(
            leading: const Icon(Icons.bolt),
            title: Text(l10n.waveStatus),
            subtitle: Text(
              (userdata.gameSpeed < 2 ? '2x' : '3x') +
                  (dhSkip.isNotEmpty ? ' $dhSkip' : ''),
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.openWaveStatus(),
          ),
          CardTile(
            leading: const Icon(Icons.percent),
            title: Text(l10n.wavePushIncomeCalc),
            subtitle: Text('${userdata.gabBonus.toStringAsFixed(2)}%'),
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
              ref
                  .watch(dailyIncomeProvider)
                  .total
                  .formatCompact(
                    fractionDigits: 2,
                    english: context.isCompactUnitEnglish,
                    traditional: context.isTraditionalChineseLocale,
                    englishStyle: context.compactEnglishStyle,
                  ),
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.openIncome(),
          ),
          CardTile(
            leading: const Icon(Icons.access_time),
            title: Text(l10n.icBreakEvenTime),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.openIcBreakEvenTime(),
          ),
          CardTile(
            leading: const Icon(Icons.trending_up),
            title: Text(l10n.incomeTrend),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.openIncomeTrend(),
          ),
          CardTile(
            leading: const Icon(Icons.timeline),
            title: Text(l10n.gameTrack),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.openGameTrack(),
          ),
        ],
      ),
    );
  }
}
