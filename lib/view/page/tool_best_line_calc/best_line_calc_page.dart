import 'package:grow_castle_calculator_next/core/calc/item_dps.dart';
import 'package:grow_castle_calculator_next/core/src/item/item_lines.dart';
import 'package:grow_castle_calculator_next/l10n/app_localizations.dart';
import 'package:grow_castle_calculator_next/utils/divider.dart';
import 'package:grow_castle_calculator_next/utils/ui.dart';
import 'package:grow_castle_calculator_next/view/widget/animated_widget/animated_text_switcher.dart';
import 'package:grow_castle_calculator_next/view/widget/section_header.dart';
import 'package:grow_castle_calculator_next/view/widget/card/cards.dart';
import 'package:material_ui/material_ui.dart';

/// (Damage, Critical Chance, Critical Damage, Attack Speed)
typedef _LineCombo = (int, int, int, int);

class _BestLineCalcSessionCache {
  static List<double>? presetValues;
  static List<String>? baseValues;
  static bool? speedEnabled;
}

List<_LineCombo> _lineCombos(int slot) {
  return [
    for (var damage = 0; damage <= 4; damage++)
      for (var chance = 0; chance <= 4; chance++)
        for (var critDmg = 0; critDmg <= 4; critDmg++)
          for (var atkSpeed = 0; atkSpeed <= 4; atkSpeed++)
            if (damage + chance + critDmg + atkSpeed <= slot)
              (damage, chance, critDmg, atkSpeed),
  ];
}

/// 最优词条组合计算
class BestLineCalcPage extends StatefulWidget {
  const BestLineCalcPage({super.key});

  @override
  State<BestLineCalcPage> createState() => _BestLineCalcPageState();
}

class _BestLineCalcPageState extends State<BestLineCalcPage> {
  /// $0 Damage、$1 Critical Chance、$2 Critical Damage、$3 Attack Speed
  static const List<(String name, String short, double min, double max)>
  presetLines = [
    ('Dmg.', 'Avg. Dmg', 18, 25),
    ('Crit. Chance', 'Crit. Chance', 9, 10),
    ('Crit. Damage', 'Crit. Dmg', 44, 50),
    ('Atk. Speed', 'Atk. Speed', 18, 20),
  ];

  static final List<_LineCombo> sixLineNum = _lineCombos(6);
  static final List<_LineCombo> fiveLineNum = _lineCombos(5);
  static final List<_LineCombo> fourLineNum = _lineCombos(4);

  final _increasedDmgCtrl = TextEditingController();
  final _critChanceCtrl = TextEditingController();
  final _critDmgCtrl = TextEditingController();
  final _speedCtrl = TextEditingController();

  List<TextEditingController> get _baseCtrls => [
    _increasedDmgCtrl,
    _critChanceCtrl,
    _critDmgCtrl,
    _speedCtrl,
  ];

  /// 各词条的预设单条数值
  late final List<double> _presetValues = [
    for (final (_, _, _, max) in presetLines) max,
  ];

  int _lineSlots = 6;
  bool _speedEnabled = false;

  @override
  void initState() {
    super.initState();
    _restoreFromSessionCache();
    for (final ctrl in _baseCtrls) {
      ctrl.addListener(_onInputChanged);
    }
  }

  @override
  void dispose() {
    for (final ctrl in _baseCtrls) {
      ctrl.dispose();
    }
    super.dispose();
  }

  void _onInputChanged() {
    _saveToSessionCache();
    setState(() {});
  }

  void _restoreFromSessionCache() {
    final presetValues = _BestLineCalcSessionCache.presetValues;
    if (presetValues != null && presetValues.length == _presetValues.length) {
      for (var i = 0; i < _presetValues.length; i++) {
        _presetValues[i] = presetValues[i];
      }
    }
    final baseValues = _BestLineCalcSessionCache.baseValues;
    if (baseValues != null && baseValues.length == _baseCtrls.length) {
      for (var i = 0; i < _baseCtrls.length; i++) {
        _baseCtrls[i].text = baseValues[i];
      }
    }
    _speedEnabled = _BestLineCalcSessionCache.speedEnabled ?? _speedEnabled;
  }

  void _saveToSessionCache() {
    _BestLineCalcSessionCache.presetValues = List<double>.from(_presetValues);
    _BestLineCalcSessionCache.baseValues = [
      for (final ctrl in _baseCtrls) ctrl.text,
    ];
    _BestLineCalcSessionCache.speedEnabled = _speedEnabled;
  }

  double _valueOf(TextEditingController ctrl) =>
      double.tryParse(ctrl.text.trim()) ?? 0;

  /// DPS 计算
  ItemDpsResult _compute({List<ItemDpsLine> lines = const []}) {
    return computeItemDps(
      baseAttack: 1,
      increasedDmg: _valueOf(_increasedDmgCtrl),
      moreDmg: 0,
      critChance: _valueOf(_critChanceCtrl),
      critDmg: _valueOf(_critDmgCtrl) == 0 ? 100 : _valueOf(_critDmgCtrl),
      baseAps: 1,
      increasedSpeed: _speedEnabled ? _valueOf(_speedCtrl) : null,
      lines: lines,
    );
  }

  /// 某数量搭配 + 预设数值下的 DPS
  ItemDpsResult _resultOf(_LineCombo combo) {
    final (damage, chance, critDmg, atkSpeed) = combo;
    final presets = _presetValues;
    return _compute(
      lines: [
        if (damage > 0)
          (line: ItemLine.damagePercent, value: presets[0] * damage),
        if (chance > 0)
          (line: ItemLine.criticalChance, value: presets[1] * chance),
        if (critDmg > 0)
          (line: ItemLine.criticalDamage, value: presets[2] * critDmg),
        if (atkSpeed > 0)
          (line: ItemLine.attackSpeed, value: presets[3] * atkSpeed),
      ],
    );
  }

  /// 全部搭配按“较基础面板的提升”降序；提升相同保持枚举顺序
  List<(int index, _LineCombo combo, double gain)> _ranked(
    List<_LineCombo> combos,
    ItemDpsResult base,
  ) {
    final baseDps = base.dps;
    final items = <(int, _LineCombo, double)>[
      for (final (i, combo) in combos.indexed)
        (i, combo, baseDps > 0 ? _resultOf(combo).dps / baseDps - 1 : 0),
    ];
    items.sort((a, b) {
      final byGain = b.$3.compareTo(a.$3);
      return byGain != 0 ? byGain : a.$1.compareTo(b.$1);
    });
    return items;
  }

  String _comboText(AppLocalizations l10n, _LineCombo combo) {
    final (damage, chance, critDmg, atkSpeed) = combo;
    final tokens = <String>[
      if (damage > 0) '${presetLines[0].$1} ×$damage',
      if (chance > 0) '${presetLines[1].$1} ×$chance',
      if (critDmg > 0) '${presetLines[2].$1} ×$critDmg',
      if (atkSpeed > 0) '${presetLines[3].$1} ×$atkSpeed',
    ];
    return tokens.isEmpty ? l10n.labelNoDamageLines : tokens.join(divider);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final combos = switch (_lineSlots) {
      6 => sixLineNum,
      5 => fiveLineNum,
      _ => fourLineNum,
    };
    final base = _compute();
    final ranked = _ranked(combos, base);
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.toolBestLineCalc),
        actions: [
          IconButton(
            icon: const Icon(Icons.help_outline),
            tooltip: l10n.aboutGuide,
            onPressed: () => showDialog<void>(
              context: context,
              builder: (dialogContext) => AlertDialog(
                scrollable: true,
                title: Text(l10n.aboutGuide),
                content: Text(l10n.dialogBestLineHelpAvgDmg),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(dialogContext).pop(),
                    child: Text(l10n.actionClose),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: ListView.builder(
          padding: UIs.padding.copyWith(bottom: 24.0),
          itemCount: ranked.length + 2,
          itemBuilder: (context, index) {
            if (index == 0) {
              return _buildBasePanel(context);
            }
            if (index == 1) {
              return _buildListHeader(context, ranked.length);
            }
            final (_, combo, gain) = ranked[index - 2];
            final best = index == 2;
            return CardTile(
              dense: true,
              contentPadding: const EdgeInsets.symmetric(horizontal: 8),
              selected: best,
              title: AnimatedTextSwitcher(
                child: Text(_comboText(l10n, combo), key: ValueKey(combo)),
              ),
              trailing: AnimatedTextSwitcher(
                child: Text(
                  _gainText(gain),
                  key: ValueKey(gain),
                  style: best
                      ? TextStyle(
                          color: scheme.primary,
                          fontWeight: FontWeight.bold,
                        )
                      : null,
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildBasePanel(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(l10n.labelPanelWithoutItem),
        CardField(title: 'Increased Damage (%)', controller: _increasedDmgCtrl),
        CardField(title: 'Critical Chance (%)', controller: _critChanceCtrl),
        CardField(title: 'Critical Damage (%)', controller: _critDmgCtrl),
        CardField(
          title: 'Increased Speed (%)',
          controller: _speedCtrl,
          trailing: Switch(
            value: _speedEnabled,
            onChanged: (v) => setState(() {
              _speedEnabled = v;
              _saveToSessionCache();
            }),
          ),
        ),
        SectionHeader(l10n.labelExpectedValueOfEachLine),
        SummaryCard(
          children: <Widget>[
            GridView(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisExtent: 60,
              ),
              children: [
                for (final (i, (_, short, min, max)) in presetLines.indexed)
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '$short ${_numText(_presetValues[i])}%',
                        maxLines: 1,
                        overflow: TextOverflow.fade,
                        softWrap: false,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      SizedBox(
                        height: 44,
                        child: Slider(
                          value: _presetValues[i].clamp(min, max),
                          min: min,
                          max: max,
                          onChanged: (v) => setState(() {
                            _presetValues[i] = (v * 10).round() / 10;
                            _saveToSessionCache();
                          }),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildListHeader(BuildContext context, int count) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 8),
      child: Row(
        children: [
          SegmentedButton<int>(
            showSelectedIcon: false,
            style: const ButtonStyle(visualDensity: VisualDensity.compact),
            segments: [
              ButtonSegment(value: 6, label: Text(l10n.labelLineSlot(6))),
              ButtonSegment(value: 5, label: Text(l10n.labelLineSlot(5))),
              ButtonSegment(value: 4, label: Text(l10n.labelLineSlot(4))),
            ],
            selected: {_lineSlots},
            onSelectionChanged: (selection) => setState(() {
              _lineSlots = selection.first;
            }),
          ),
          const Spacer(),
          Text(
            l10n.labelComboCount(count),
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  /// 单条数值文本：整数不带小数点，其余保留 1 位小数
  String _numText(double value) => value == value.roundToDouble()
      ? '${value.round()}'
      : value.toStringAsFixed(1);

  String _gainText(double gain) {
    if (gain == 0) {
      return '0%';
    }
    final value = gain * 100;
    final abs = value.abs();
    final prefix = value < 0 ? '-' : '+';
    final text = abs == abs.roundToDouble()
        ? '${abs.round()}%'
        : '${abs.toStringAsFixed(1)}%';
    return '$prefix$text';
  }
}
