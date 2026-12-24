import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grow_castle_calculator_next/core/calc/gold_income.dart';
import 'package:grow_castle_calculator_next/core/calc/wave_speed.dart';
import 'package:grow_castle_calculator_next/core/extension/num.dart';
import 'package:grow_castle_calculator_next/l10n/app_localizations.dart';
import 'package:grow_castle_calculator_next/provider/userdata/user_data_selectors.dart';
import 'package:grow_castle_calculator_next/utils/ui.dart';
import 'package:grow_castle_calculator_next/view/extension/context_l10n.dart';
import 'package:grow_castle_calculator_next/view/widget/card/cards.dart';
import 'package:grow_castle_calculator_next/view/widget/pill_chip/pill_chip.dart';
import 'package:grow_castle_calculator_next/view/widget/section_header.dart';
import 'package:material_ui/material_ui.dart';
import 'package:measure_size/measure_size.dart';

class IncomeTrendPage extends ConsumerStatefulWidget {
  const IncomeTrendPage({super.key});

  @override
  ConsumerState<IncomeTrendPage> createState() => _IncomeTrendPageState();
}

class _IncomeTrendPageState extends ConsumerState<IncomeTrendPage>
    with TickerProviderStateMixin {
  static const _customOptionIndex = 6;
  static int _selectedOptionIndex = 0;
  static String _customTime = '';
  static bool _customGabBonusSelected = false;
  static String _customGabBonus = '';

  late final TextEditingController _customTimeController;
  late final TextEditingController _customGabBonusController;
  late final AnimationController _timeAnimationController;
  late final AnimationController _gabBonusAnimationController;
  late final Animation<double> _timeSizeAnimation;
  late final Animation<double> _timeOpacityAnimation;
  late final Animation<double> _gabBonusSizeAnimation;
  late final Animation<double> _gabBonusOpacityAnimation;

  static const List<int> _trendMinutesOptions = [
    1440,
    10080,
    43200,
    129600,
    259200,
    525600,
  ];
  static const List<String> _dropdownOptions = [
    '1d',
    '7d',
    '30d',
    '90d',
    '180d',
    '365d',
  ];

  double _paddingTop = 0.0;

  @override
  void initState() {
    super.initState();
    _customTimeController = TextEditingController(text: _customTime);
    _customGabBonusController = TextEditingController(text: _customGabBonus);
    _timeAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
      value: _selectedOptionIndex == _customOptionIndex ? 1.0 : 0.0,
    );
    _gabBonusAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
      value: _customGabBonusSelected ? 1.0 : 0.0,
    );
    _timeSizeAnimation = CurvedAnimation(
      parent: _timeAnimationController,
      curve: Curves.easeInOut,
    );
    _timeOpacityAnimation = CurvedAnimation(
      parent: _timeAnimationController,
      curve: Curves.ease,
    );
    _gabBonusSizeAnimation = CurvedAnimation(
      parent: _gabBonusAnimationController,
      curve: Curves.easeInOut,
    );
    _gabBonusOpacityAnimation = CurvedAnimation(
      parent: _gabBonusAnimationController,
      curve: Curves.ease,
    );
  }

  void _syncCustomFieldAnimations() {
    if (_selectedOptionIndex == _customOptionIndex) {
      _timeAnimationController.forward();
    } else {
      _timeAnimationController.reverse();
    }
    if (_customGabBonusSelected) {
      _gabBonusAnimationController.forward();
    } else {
      _gabBonusAnimationController.reverse();
    }
  }

  @override
  void dispose() {
    _customTimeController.dispose();
    _customGabBonusController.dispose();
    _timeAnimationController.dispose();
    _gabBonusAnimationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final english = context.isCompactUnitEnglish;
    final traditional = context.isTraditionalChineseLocale;
    final englishStyle = context.compactEnglishStyle;
    final afterTime = _selectedOptionIndex == _customOptionIndex
        ? (int.tryParse(_customTime) ?? 0) * 1440.0
        : _trendMinutesOptions[_selectedOptionIndex];
    final user = ref.watch(currentUserProvider);
    final startWave = user.wave;
    final isFab = user.waveStatus == WaveStatus.fab;
    final gabBonus = isFab
        ? 0.0
        : _customGabBonusSelected
            ? double.tryParse(_customGabBonus) ?? 0
            : user.gabBonus;
    final gabTime = user.gabTime;
    final tabTime = user.tabTime;
    final wph = ref.watch(theoreticalWphProvider);
    final rwph = ref.watch(theoreticalRwphProvider);
    final passedWave = afterTime / 60 * wph * (gabTime + tabTime) / 24;
    final endWave = startWave + passedWave;
    final startWaveGabCost = gabCost(startWave);
    final endWaveGabCost = gabCost(endWave);
    final startWaveTotalGold = user.totalGold;
    final income = ref.watch(dailyIncomeProvider);
    final gabIncome =
        (startWaveGabCost + endWaveGabCost) /
        2 *
        gabBonus /
        100 *
        rwph *
        (afterTime / 60) *
        (gabTime / 24);
    final tabIncome =
        (startWaveGabCost + endWaveGabCost) /
        2 *
        (100 + gabBonus) /
        100 *
        rwph *
        (afterTime / 60) *
        (tabTime / 24);
    final waveIncome = gabIncome + tabIncome;
    final colonyIncome =
        income.colony * (afterTime / 1440) * (gabTime + tabTime) / 24;
    final otherIncome =
        income.other *
        (1 + (endWave - startWave) / startWave) *
        (afterTime / 1440) *
        (gabTime + tabTime) /
        24;
    final totalIncome = colonyIncome + otherIncome + waveIncome;
    final projectedTotalGold = startWaveTotalGold + totalIncome;
    final endWaveTotalGold = projectedTotalGold < 0 ? 0.0 : projectedTotalGold;
    final startGp = user.gp;
    final startGpCN = user.gpCN;
    final username = user.username;
    final icLevel = user.infiniteColony;
    final endGp = calcGp(wave: endWave, gold: endWaveTotalGold);
    final endGpCN = calcGpCN(wave: endWave, gold: endWaveTotalGold);
    final goodColor = Colors.green;
    final badColor = Colors.red;

    final timeSelector = Wrap(
      alignment: .center,
      spacing: 8,
      runSpacing: 4,
      children: [
        ..._trendMinutesOptions.map((minutes) {
          final index = _trendMinutesOptions.indexOf(minutes);
          final isSelected = index == _selectedOptionIndex;
          return ChoiceChip(
            label: Text(_dropdownOptions[index]),
            selected: isSelected,
            onSelected: (selected) {
              if (selected) {
                setState(() {
                  _selectedOptionIndex = index;
                  _syncCustomFieldAnimations();
                });
              }
            },
          );
        }),
        ChoiceChip(
          label: Text(l10n.incomeTrendCustom),
          selected: _selectedOptionIndex == _customOptionIndex,
          onSelected: (_) {
            setState(() {
              _selectedOptionIndex = _customOptionIndex;
              _syncCustomFieldAnimations();
            });
          },
        ),
      ],
    );

    final gabBonusSelector = Wrap(
      alignment: .center,
      spacing: 8,
      runSpacing: 4,
      children: [
        ChoiceChip(
          label: Text('${user.gabBonus.format(fractionDigits: 2)}%'),
          selected: isFab || !_customGabBonusSelected,
          onSelected: (selected) {
            if (isFab || !selected) return;
            setState(() {
              _customGabBonusSelected = false;
              _syncCustomFieldAnimations();
            });
          },
        ),
        if (!isFab)
          ChoiceChip(
            label: Text(l10n.incomeTrendCustom),
            selected: _customGabBonusSelected,
            onSelected: (selected) {
              setState(() {
                _customGabBonusSelected = selected;
                _syncCustomFieldAnimations();
              });
            },
          ),
      ],
    );

    return Scaffold(
      appBar: AppBar(title: Text(l10n.incomeTrend)),
      body: SafeArea(
        top: false,
        child: Stack(
          children: [
            Positioned.fill(
              child: ListView(
                padding: UIs.padding.copyWith(top: _paddingTop),
                children: [
                  SectionHeader(l10n.incomeTrendTime),
                  Column(
                    children: [
                      Center(child: timeSelector),
                      SizeTransition(
                        axis: Axis.vertical,
                        alignment: Alignment.topCenter,
                        sizeFactor: _timeSizeAnimation,
                        child: FadeTransition(
                          opacity: _timeOpacityAnimation,
                          child: Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: CardField(
                              title: '${l10n.incomeTrendCustom} (d)',
                              controller: _customTimeController,
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                              ],
                              onChanged: (value) {
                                setState(() {
                                  _customTime = value;
                                });
                              },
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  SectionHeader(l10n.gabBonus),
                  Column(
                    children: [
                      Center(child: gabBonusSelector),
                      if (!isFab)
                        SizeTransition(
                          axis: Axis.vertical,
                          alignment: Alignment.topCenter,
                          sizeFactor: _gabBonusSizeAnimation,
                          child: FadeTransition(
                            opacity: _gabBonusOpacityAnimation,
                            child: Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: CardField(
                                title: '${l10n.incomeTrendCustom} (%)',
                                controller: _customGabBonusController,
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                      signed: true,
                                      decimal: true,
                                    ),
                                inputFormatters: [
                                  FilteringTextInputFormatter.allow(
                                    RegExp(r'^-?\d*\.?\d*$'),
                                  ),
                                ],
                                onChanged: (value) {
                                  setState(() => _customGabBonus = value);
                                },
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SectionHeader(l10n.incomeTrendNow),
                      SummaryCard(
                        children: [
                          SummaryRow(
                            title: Text(l10n.totalWave),
                            trailing: SummaryRow.text(startWave.format()),
                          ),
                          SummaryRow(
                            title: Text(l10n.labelGabCost),
                            trailing: SummaryRow.text(
                              startWaveGabCost.formatCompact(
                                english: english,
                                traditional: traditional,
                                englishStyle: englishStyle,
                              ),
                            ),
                          ),
                          SummaryRow(
                            title: Text(l10n.totalGold),
                            trailing: SummaryRow.text(
                              startWaveTotalGold.formatCompact(
                                english: english,
                                traditional: traditional,
                                englishStyle: englishStyle,
                              ),
                            ),
                          ),
                          SummaryRow(
                            title: Text(l10n.gp),
                            trailing: SummaryRow.text(
                              startGp.format(fractionDigits: 3),
                            ),
                          ),
                          SummaryRow(
                            title: Text(l10n.gpCN),
                            trailing: SummaryRow.text(
                              startGpCN.format(fractionDigits: 3),
                            ),
                          ),
                        ],
                      ),
                      SectionHeader(l10n.incomeTrendEnd),
                      SummaryCard(
                        children: [
                          SummaryRow(
                            title: Text(l10n.totalWave),
                            trailing: Row(
                              children: [
                                PillChip(
                                  leading: Icon(
                                    Icons.arrow_upward,
                                    size: PillChip.leadingIconSize,
                                  ),
                                  text: passedWave.format(),
                                ),
                                const SizedBox(width: 8),
                                SummaryRow.text(
                                  endWave.format(fractionDigits: 0),
                                ),
                              ],
                            ),
                          ),
                          SummaryRow(
                            title: Text(l10n.labelGabCost),
                            trailing: Row(
                              children: [
                                PillChip(
                                  leading: Icon(
                                    Icons.arrow_upward,
                                    size: PillChip.leadingIconSize,
                                  ),
                                  text: (endWaveGabCost - startWaveGabCost)
                                      .formatCompact(
                                        english: english,
                                        traditional: traditional,
                                        englishStyle: englishStyle,
                                      ),
                                ),
                                const SizedBox(width: 8),
                                SummaryRow.text(
                                  endWaveGabCost.formatCompact(
                                    english: english,
                                    traditional: traditional,
                                    englishStyle: englishStyle,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SummaryRow(
                            title: Text(l10n.totalGold),
                            trailing: Row(
                              children: [
                                PillChip(
                                  leading: Icon(
                                    totalIncome < 0
                                        ? Icons.arrow_downward
                                        : Icons.arrow_upward,
                                    size: PillChip.leadingIconSize,
                                  ),
                                  text: totalIncome.formatCompact(
                                    english: english,
                                    traditional: traditional,
                                    englishStyle: englishStyle,
                                  ),
                                  backgroundColor: totalIncome < 0
                                      ? badColor
                                      : goodColor,
                                ),
                                const SizedBox(width: 8),
                                SummaryRow.text(
                                  endWaveTotalGold.formatCompact(
                                    english: english,
                                    traditional: traditional,
                                    englishStyle: englishStyle,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SummaryRow(
                            title: Text(l10n.gp),
                            trailing: Row(
                              children: [
                                PillChip(
                                  leading: Icon(
                                    endGp - startGp < 0
                                        ? Icons.arrow_downward
                                        : Icons.arrow_upward,
                                    size: PillChip.leadingIconSize,
                                  ),
                                  text: (endGp - startGp).abs().format(
                                    fractionDigits: 3,
                                  ),
                                  backgroundColor: (endGp - startGp) >= 0
                                      ? goodColor
                                      : badColor,
                                ),
                                const SizedBox(width: 8),
                                SummaryRow.text(
                                  endGp.format(fractionDigits: 3),
                                ),
                              ],
                            ),
                          ),
                          SummaryRow(
                            title: Text(l10n.gpCN),
                            trailing: Row(
                              children: [
                                PillChip(
                                  leading: Icon(
                                    endGpCN - startGpCN < 0
                                        ? Icons.arrow_downward
                                        : Icons.arrow_upward,
                                    size: PillChip.leadingIconSize,
                                  ),
                                  text: (endGpCN - startGpCN).abs().format(
                                    fractionDigits: 3,
                                  ),
                                  backgroundColor: (endGpCN - startGpCN) >= 0
                                      ? goodColor
                                      : badColor,
                                ),
                                const SizedBox(width: 8),
                                SummaryRow.text(
                                  endGpCN.format(fractionDigits: 3),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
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
            Positioned(
              top: 0.0,
              left: 0.0,
              right: 0.0,
              child: MeasureSize(
                onChange: (size) {
                  setState(() => _paddingTop = size.height);
                },
                child: Padding(
                  padding: UIs.padding,
                  child: CardTile(
                    cardType: CardType.glass,
                    title: Text(username, overflow: TextOverflow.ellipsis),
                    trailing: Wrap(
                      spacing: 2.0,
                      children: [
                        PillChip(text: 'Lv. ${icLevel.format()}'),
                        PillChip(
                          text: '${gabBonus.format(fractionDigits: 2)}%',
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
