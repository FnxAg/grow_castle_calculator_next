import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grow_castle_calculator_next/l10n/app_localizations.dart';
import 'package:grow_castle_calculator_next/provider/userdata/user_data_selectors.dart';
import 'package:grow_castle_calculator_next/utils/ui.dart';
import 'package:grow_castle_calculator_next/view/widget/animated_widget/animated_text_switcher.dart';
import 'package:grow_castle_calculator_next/view/widget/app_bar/app_bar_info.dart';
import 'package:grow_castle_calculator_next/view/widget/app_bar/app_bar_item.dart';
import 'package:grow_castle_calculator_next/view/widget/card/cards.dart';
import 'package:material_ui/material_ui.dart';

enum ExpansionCardControllerType { gameSpeed, chronoClass, devilHornSkip }

/// 跳波状态页
class WaveStatusPage extends ConsumerStatefulWidget {
  const WaveStatusPage({super.key});

  @override
  ConsumerState<WaveStatusPage> createState() => _WaveStatusPageState();
}

class _WaveStatusPageState extends ConsumerState<WaveStatusPage> {
  final Map<ExpansionCardControllerType, ExpansibleController>
  _expansionCardControllers = {
    for (final type in ExpansionCardControllerType.values)
      type: ExpansibleController(),
  };

  static List<(int, String)> _gameSpeedEntries(AppLocalizations l10n) => [
    (0, l10n.optionSpeed2x),
    (1, l10n.optionSpeed2xAds10),
    (2, l10n.optionSpeed3x),
  ];

  static List<(int, String)> _chronoEntries(AppLocalizations l10n) => [
    (0, l10n.optionChronoWhite),
    (1, l10n.optionChronoYellow),
    (2, l10n.optionChronoBlue),
  ];

  static List<(bool, String)> _equipEntries(AppLocalizations l10n) => [
    (false, l10n.optionNotEquipped),
    (true, l10n.optionEquipped),
  ];

  static List<(int, String)> _devilHornEntries(AppLocalizations l10n) => [
    (1, l10n.optionNone),
    (2, '+1'),
    (3, '+2'),
    (4, '+3'),
    (5, '+4'),
    (6, '+5'),
  ];

  static List<(bool, String)> _autoBattleEntries(AppLocalizations l10n) => [
    (true, l10n.optionAutoBattleGoldBreak),
    (false, l10n.optionAutoBattleTime),
  ];

  @override
  Widget build(BuildContext context) {
    final ref = this.ref;
    final l10n = AppLocalizations.of(context);
    final user = ref.watch(currentUserProvider);
    final wph = ref.watch(theoreticalWphProvider);
    final rwph = ref.watch(theoreticalRwphProvider);

    final appBarInfo = AppBarInfo(children: [AppBarItem.currentUser()]);

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: .start,
          children: [Text(l10n.waveStatus), appBarInfo],
        ),
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: UIs.padding,
          children: [
            _ResultCard(wph: wph, rwph: rwph, wps: wph * 120),
            // 游戏速度：gameSpeed
            ExpansionCardTile(
              controller:
                  _expansionCardControllers[ExpansionCardControllerType
                      .gameSpeed],
              title: Text(l10n.labelGameSpeed),
              subtitle: Text(
                _gameSpeedEntries(l10n)
                    .firstWhere((entry) => entry.$1 == user.gameSpeed)
                    .$2,
              ),
              children: [
                RadioGroup<int>(
                  groupValue: user.gameSpeed,
                  onChanged: (value) {
                    if (value != null) {
                      ref.users.setCurrentUserGameSpeed(value);
                      _expansionCardControllers[ExpansionCardControllerType
                              .gameSpeed]!
                          .collapse();
                    }
                  },
                  child: Column(
                    children: [
                      for (final (value, label) in _gameSpeedEntries(l10n))
                        RadioCardTile<int>(title: Text(label), value: value),
                    ],
                  ),
                ),
              ],
            ),
            // 闹钟转职：chronoClass
            ExpansionCardTile(
              controller:
                  _expansionCardControllers[ExpansionCardControllerType
                      .chronoClass],
              title: Text(l10n.labelChronoType),
              subtitle: Text(
                _chronoEntries(l10n)
                    .firstWhere((entry) => entry.$1 == user.chronoClass)
                    .$2,
              ),
              children: [
                RadioGroup<int>(
                  groupValue: user.chronoClass,
                  onChanged: (value) {
                    if (value != null) {
                      ref.users.setCurrentUserChronoClass(value);
                      _expansionCardControllers[ExpansionCardControllerType
                              .chronoClass]!
                          .collapse();
                    }
                  },
                  child: Column(
                    children: [
                      for (final (value, label) in _chronoEntries(l10n))
                        RadioCardTile<int>(title: Text(label), value: value),
                    ],
                  ),
                ),
              ],
            ),
            // 10%角：horn
            SwitchCardTile(
              title: Text(l10n.labelHorn10),
              subtitle: Text(
                _equipEntries(l10n)
                    .firstWhere((entry) => entry.$1 == user.horn)
                    .$2,
              ),
              value: user.horn,
              onChanged: (value) => ref.users.setCurrentUserHorn(value),
            ),
            // 30%角：goldenHorn
            SwitchCardTile(
              title: Text(l10n.labelHorn30),
              subtitle: Text(
                _equipEntries(l10n)
                    .firstWhere((entry) => entry.$1 == user.goldenHorn)
                    .$2,
              ),
              value: user.goldenHorn,
              onChanged: (value) => ref.users.setCurrentUserGoldenHorn(value),
            ),
            // 恶魔号角跳波数：devilHornSkip
            ExpansionCardTile(
              controller:
                  _expansionCardControllers[ExpansionCardControllerType
                      .devilHornSkip],
              title: Text(l10n.labelDevilHornSkip),
              subtitle: Text(
                _devilHornEntries(l10n)
                    .firstWhere((entry) => entry.$1 == user.devilHornSkip)
                    .$2,
              ),
              children: [
                RadioGroup<int>(
                  groupValue: user.devilHornSkip,
                  onChanged: (value) {
                    if (value != null) {
                      ref.users.setCurrentUserDevilHornSkip(value);
                      _expansionCardControllers[ExpansionCardControllerType
                              .devilHornSkip]!
                          .collapse();
                    }
                  },
                  child: Column(
                    children: [
                      for (final (value, label) in _devilHornEntries(l10n))
                        RadioCardTile<int>(title: Text(label), value: value),
                    ],
                  ),
                ),
              ],
            ),
            // 挂机类型：isGoldAutoBattle
            SwitchCardTile(
              title: Text(l10n.labelAutoBattleType),
              subtitle: Text(
                _autoBattleEntries(l10n)
                    .firstWhere((entry) => entry.$1 == user.isGoldAutoBattle)
                    .$2,
              ),
              value: !user.isGoldAutoBattle,
              onChanged: (value) =>
                  ref.users.setCurrentUserIsGoldAutoBattle(!value),
            ),
            const SizedBox(height: 8),
            Center(
              child: Text(
                l10n.dataDisclaimer,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}

/// WPH / WPS 结果展示卡
class _ResultCard extends StatelessWidget {
  const _ResultCard({required this.wph, required this.rwph, required this.wps});

  /// 理论 WPH
  final int wph;

  /// 理论 RWPH
  final int rwph;

  /// 理论 WPS（wph * 120）
  final int wps;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: CardX(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Expanded(
                child: _HeroMetric(label: 'RWPH', value: '$rwph'),
              ),
              Container(
                width: 1,
                height: 36,
                color: colorScheme.onPrimaryContainer.withAlpha(40),
              ),
              Expanded(
                child: _HeroMetric(label: 'WPH', value: '$wph'),
              ),
              Container(
                width: 1,
                height: 36,
                color: colorScheme.onPrimaryContainer.withAlpha(40),
              ),
              Expanded(
                child: _HeroMetric(label: 'WPS', value: '$wps'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 结果卡内的单个指标
class _HeroMetric extends StatelessWidget {
  const _HeroMetric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Column(
      children: [
        Text(
          label,
          style: textTheme.labelSmall?.copyWith(
            color: colorScheme.onPrimaryContainer.withAlpha(179),
            fontWeight: FontWeight.w600,
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: 2),
        AnimatedTextSwitcher(
          alignment: .center,
          child: Text(
            value,
            key: ValueKey(value),
            style: textTheme.headlineMedium?.copyWith(
              color: colorScheme.onPrimaryContainer,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    );
  }
}
