import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grow_castle_calculator_next/core/calc/ic_break_even_time.dart';
import 'package:grow_castle_calculator_next/core/extension/num.dart';
import 'package:grow_castle_calculator_next/l10n/app_localizations.dart';
import 'package:grow_castle_calculator_next/provider/userdata/user_data_selectors.dart';
import 'package:grow_castle_calculator_next/utils/ui.dart';
import 'package:grow_castle_calculator_next/view/extension/context_l10n.dart';
import 'package:grow_castle_calculator_next/view/widget/card/cards.dart';
import 'package:grow_castle_calculator_next/view/widget/notice/top_notice.dart';
import 'package:grow_castle_calculator_next/view/widget/pill_chip/pill_chip.dart';
import 'package:material_ui/material_ui.dart';
import 'package:measure_size/measure_size.dart';

class IcBreakEvenTimePage extends ConsumerStatefulWidget {
  const IcBreakEvenTimePage({super.key});

  @override
  ConsumerState<IcBreakEvenTimePage> createState() =>
      _IcBreakEvenTimePageState();
}

class _IcBreakEvenTimePageState extends ConsumerState<IcBreakEvenTimePage> {
  double _paddingTop = 0.0;

  static String _icGrowthValue = '';
  static String _costTime = '';

  final TextEditingController _icGrowthValueController =
      TextEditingController();
  final TextEditingController _costTimeController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _icGrowthValueController.text = _icGrowthValue;
    _costTimeController.text = _costTime;
  }

  @override
  void dispose() {
    _icGrowthValue = _icGrowthValueController.text;
    _costTime = _costTimeController.text;
    _icGrowthValueController.dispose();
    _costTimeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final userdata = ref.watch(currentUserProvider);
    final growthValue = int.tryParse(_icGrowthValueController.text);
    final costTimeMinutes = int.tryParse(_costTimeController.text);
    final calculation =
        growthValue != null &&
            growthValue > 0 &&
            costTimeMinutes != null &&
            costTimeMinutes >= 0
        ? calculateIcBreakEven(
            user: userdata,
            icGrowthValue: growthValue,
            costTimeMinutes: costTimeMinutes,
          )
        : null;
    final english = context.isCompactUnitEnglish;
    final traditional = context.isTraditionalChineseLocale;
    final englishStyle = context.compactEnglishStyle;
    final icOpportunityCost =
        calculation?.tabOpportunityCost.formatCompact(
          english: english,
          traditional: traditional,
          englishStyle: englishStyle,
        ) ??
        '—';
    final icDailyGain =
        calculation?.dailyColonyGain.formatCompact(
          english: english,
          traditional: traditional,
          englishStyle: englishStyle,
        ) ??
        '—';
    final icBreakEvenResult = calculation == null
        ? '—'
        : calculation.breakEvenDays == null
        ? l10n.icBreakEvenNoDailyGain
        : l10n.icBreakEvenDays(
            calculation.breakEvenDays!.format(fractionDigits: 2),
          );

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.icBreakEvenTime),
        actions: [
          IconButton(
            tooltip: l10n.actionReset,
            onPressed: () {
              setState(() {
                _icGrowthValueController.clear();
                _costTimeController.clear();
              });
            },
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Stack(
          children: [
            Positioned.fill(
              child: ListView(
                padding: UIs.padding.copyWith(top: _paddingTop),
                children: [
                  CardField(
                    controller: _icGrowthValueController,
                    title: '${l10n.icGrowthValueLabel} (Lv.)',
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    onChanged: (_) => setState(() {}),
                  ),
                  CardField(
                    controller: _costTimeController,
                    title: '${l10n.icInvestmentTimeLabel} (min)',
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    onChanged: (_) => setState(() {}),
                  ),
                ],
              ),
            ),
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: MeasureSize(
                onChange: (Size value) {
                  setState(() {
                    _paddingTop = value.height;
                  });
                },
                child: Padding(
                  padding: UIs.padding,
                  child: CardTile(
                    title: Text(
                      userdata.username,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: Wrap(
                      spacing: 2.0,
                      children: [
                        Tooltip(
                          message: l10n.gabBonus,
                          child: PillChip(
                            text: '${userdata.gabBonus.toStringAsFixed(2)}%',
                          ),
                        ),
                        PillChip(
                          text:
                              '${(userdata.gabTime + userdata.tabTime).toStringAsFixed(1)}h',
                        ),
                        Tooltip(
                          message: l10n.icBreakEvenResultLabel,
                          child: PillChip(text: icBreakEvenResult),
                        ),
                      ],
                    ),
                    onTap: () {
                      return showTopNotice(
                        context,
                        duration: const Duration(seconds: 7),
                        content: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SummaryRow(
                              title: Text(
                                l10n.icOpportunityCostLabel,
                                overflow: TextOverflow.ellipsis,
                              ),
                              trailing: SummaryRow.text(icOpportunityCost),
                            ),
                            SummaryRow(
                              title: Text(
                                l10n.icDailyGainLabel,
                                overflow: TextOverflow.ellipsis,
                              ),
                              trailing: SummaryRow.text(icDailyGain),
                            ),
                            SummaryRow(
                              title: Text(
                                l10n.icBreakEvenResultLabel,
                                overflow: TextOverflow.ellipsis,
                              ),
                              trailing: SummaryRow.text(icBreakEvenResult),
                            ),
                          ],
                        ),
                        noticeType: NoticeType.content,
                      );
                    },
                    cardType: CardType.glass,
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
