import 'dart:async';

import 'package:flutter/services.dart';
import 'package:grow_castle_calculator_next/core/calc/cd_calculator.dart';
import 'package:grow_castle_calculator_next/core/extension/num.dart';
import 'package:grow_castle_calculator_next/l10n/app_localizations.dart';
import 'package:grow_castle_calculator_next/utils/ui.dart';
import 'package:grow_castle_calculator_next/view/responsive/breakpoints.dart';
import 'package:grow_castle_calculator_next/view/widget/animated_widget/animated_text_switcher.dart';
import 'package:grow_castle_calculator_next/view/widget/card/cards.dart';
import 'package:grow_castle_calculator_next/view/widget/section_header.dart';
import 'package:material_ui/material_ui.dart';
import 'package:measure_size/measure_size.dart';

/// CD 计算器
class CdCalculatorPage extends StatefulWidget {
  const CdCalculatorPage({super.key});

  @override
  State<CdCalculatorPage> createState() => _CdCalculatorPageState();
}

class _CdCalculatorPageState extends State<CdCalculatorPage> {
  static int _savedCharacter = 0;
  static String _savedBaseCd = '30';
  static bool _savedMaxSkill = true;
  static bool _savedEquipSpring = true;
  static bool _savedMaxGuildSkill = true;
  static int _savedCde = 25;
  static bool _savedCdRune = true;
  static bool _savedSharedSand = false;
  static String _savedEquipWhiteCd = '';
  static String _savedEquipRedCd = '';

  static const double _cdeButtonMaxWidth = 160.0;
  static const double _cdeStepButtonsMaxWidth =
      _cdeButtonMaxWidth * 4 + 8.0 * 3;
  static const double _cdePresetButtonsMaxWidth = _cdeButtonMaxWidth * 2 + 8.0;

  final TextEditingController _baseCdController = TextEditingController();
  final TextEditingController _equipWhiteCdController = TextEditingController();
  final TextEditingController _equipRedCdController = TextEditingController();

  late int _selectedCharacter;
  int _cde = _savedCde;
  late bool _sharedSand;
  late bool _maxSkill;
  late bool _equipSpring;
  late bool _maxGuildSkill;
  late bool _cdRune;

  double _paddingHeight = 0;
  Timer? _cdeRepeatTimer;

  @override
  void initState() {
    super.initState();
    _selectedCharacter = _savedCharacter;
    _sharedSand = _savedSharedSand;
    _maxSkill = _savedMaxSkill;
    _equipSpring = _savedEquipSpring;
    _maxGuildSkill = _savedMaxGuildSkill;
    _cdRune = _savedCdRune;
    _baseCdController.text = _savedBaseCd;
    _cde = _savedCde;
    _equipWhiteCdController.text = _savedEquipWhiteCd;
    _equipRedCdController.text = _savedEquipRedCd;
  }

  @override
  void dispose() {
    _cdeRepeatTimer?.cancel();
    _savedCharacter = _selectedCharacter;
    _savedBaseCd = _baseCdController.text;
    _savedCde = _cde;
    _savedSharedSand = _sharedSand;
    _savedMaxSkill = _maxSkill;
    _savedEquipSpring = _equipSpring;
    _savedMaxGuildSkill = _maxGuildSkill;
    _savedCdRune = _cdRune;
    _savedEquipWhiteCd = _equipWhiteCdController.text;
    _savedEquipRedCd = _equipRedCdController.text;
    _baseCdController.dispose();
    _equipWhiteCdController.dispose();
    _equipRedCdController.dispose();
    super.dispose();
  }

  static String _trimNumber(double value) {
    if (value == value.roundToDouble()) return value.toStringAsFixed(0);
    return value.toString();
  }

  void _reset() {
    setState(() {
      _selectedCharacter = 0;
      _cde = 25;
      _sharedSand = false;
      _baseCdController.text = '30';
      _maxSkill = true;
      _equipSpring = true;
      _maxGuildSkill = true;
      _cdRune = true;
      _equipWhiteCdController.text = '';
      _equipRedCdController.text = '';
    });
  }

  void _updateCde(int value) {
    if (_cde + value < 0) return;
    setState(() {
      _cde += value;
    });
  }

  void _startCdeRepeat(int delta) {
    _cdeRepeatTimer?.cancel();
    if (_cde + delta < 0) return;

    _updateCde(delta);
    _cdeRepeatTimer = Timer.periodic(const Duration(milliseconds: 50), (_) {
      if (_cde + delta < 0) {
        _stopCdeRepeat();
        return;
      }
      _updateCde(delta);
    });
  }

  void _stopCdeRepeat() {
    _cdeRepeatTimer?.cancel();
    _cdeRepeatTimer = null;
  }

  Widget _cdeStepButton(int delta, String label) => Expanded(
    child: Listener(
      onPointerUp: (_) => _stopCdeRepeat(),
      onPointerCancel: (_) => _stopCdeRepeat(),
      child: FilledButton.tonal(
        onPressed: _cde + delta < 0 ? null : () => _updateCde(delta),
        onLongPress: _cde + delta < 0 ? null : () => _startCdeRepeat(delta),
        child: Text(label),
      ),
    ),
  );

  Widget _cdePresetButton(String label, int target) => Expanded(
    child: OutlinedButton(
      onPressed: _cde == target
          ? null
          : () => setState(() => _updateCde(target - _cde)),
      child: Text(label),
    ),
  );

  Future<void> _confirmReset(AppLocalizations l10n) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.actionReset),
        content: Text(l10n.dialogReset),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.actionCancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.actionConfirm),
          ),
        ],
      ),
    );
    if (confirmed == true) _reset();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    final baseCd = double.tryParse(_baseCdController.text.trim());
    final equipWhiteCd =
        double.tryParse(_equipWhiteCdController.text.trim()) ?? 0;
    final equipRedCd = double.tryParse(_equipRedCdController.text.trim()) ?? 0;
    final calculation = baseCd == null
        ? null
        : calculateCd(
            baseCd: baseCd,
            cde: _cde,
            sharedSand: _sharedSand,
            maxSkill: _maxSkill,
            equipSpring: _equipSpring,
            maxGuildSkill: _maxGuildSkill,
            equipCdRune: _cdRune,
            equipWhiteCdPercent: equipWhiteCd,
            equipRedCd: equipRedCd,
          );

    final resultText = calculation == null
        ? 'Null'
        : '${calculation.panelCd.toStringAsFixed(2)} s';
    final detailText = calculation == null
        ? '-'
        : () {
            final pwPart = _sharedSand ? ' − 1' : '';
            final ewValue = _trimNumber(equipWhiteCd / 100);
            final erValue = _trimNumber(equipRedCd);
            return '(${_trimNumber(baseCd!)} ÷ ${calculation.denominator.format(fractionDigits: 3)}$pwPart) '
                '× (1 − $ewValue) − $erValue = '
                '${calculation.panelCd.toStringAsFixed(4)} s';
          }();

    final unitSection = Column(
      children: [
        CardDropdown<int>(
          key: ValueKey(_selectedCharacter),
          title: '单位',
          value: _selectedCharacter,
          items: [
            for (var i = 0; i < cdCharacters.length; i++)
              DropdownMenuItem(
                value: i,
                child: Text(
                  '${cdCharacters[i].name} (CD ${_trimNumber(cdCharacters[i].baseCd)}s)',
                  overflow: TextOverflow.ellipsis,
                ),
              ),
          ],
          onChanged: (value) {
            if (value == null) return;
            setState(() {
              _selectedCharacter = value;
              _baseCdController.text = _trimNumber(cdCharacters[value].baseCd);
            });
          },
        ),
        CardField(
          title: '原始 CD',
          controller: _baseCdController,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: const [_DecimalTextInputFormatter()],
          onChanged: (_) => setState(() {}),
        ),
      ],
    );

    final baseCdOptions = <Widget>[
      CheckboxCardTile(
        value: _maxSkill,
        onChanged: (value) => setState(() => _maxSkill = value ?? false),
        title: const Text('满级等级'),
        subtitle: Text('${(-maxCdwSkill * cdPerSkill * 100).format()}%'),
      ),
      CheckboxCardTile(
        value: _equipSpring,
        onChanged: (value) => setState(() => _equipSpring = value ?? false),
        title: const Text('泉水'),
        subtitle: Text('${(-cdFromSpring * 100).format()}%'),
      ),
      CheckboxCardTile(
        value: _maxGuildSkill,
        onChanged: (value) => setState(() => _maxGuildSkill = value ?? false),
        title: const Text('满级公会'),
        subtitle: Text('${(-cdFromGuild * 100).format()}%'),
      ),
    ];

    final baseCdSection = Column(
      children: [
        SectionHeader('基础 CD'),
        if (context.isWideContent)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final option in baseCdOptions) Expanded(child: option),
            ],
          )
        else
          Column(children: baseCdOptions),
      ],
    );

    final cdeSection = Column(
      children: [
        SectionHeader('CDE'),
        CheckboxCardTile(
          value: _cdRune,
          onChanged: (value) => setState(() => _cdRune = value ?? false),
          title: Text('CD 符文'),
          subtitle: Text(
            '${(-cdPerSkill * maxCdbSkill * 100).format(fractionDigits: 1)}%',
          ),
        ),
        CardTile(
          title: Text('CDE'),
          subtitle: AnimatedTextSwitcher(
            child: Text(
              '($_cde) '
              '${(-_cde * cdPerSkill * 100).format(fractionDigits: 1)}%',
              style: TextStyle(color: _cde > 25 ? Colors.red : null),
              key: ValueKey(_cde),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 4.0),
          child: Column(
            children: [
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: _cdeStepButtonsMaxWidth,
                  ),
                  child: Row(
                    children: [
                      _cdeStepButton(-10, '-10'),
                      const SizedBox(width: 8.0),
                      _cdeStepButton(-1, '-'),
                      const SizedBox(width: 8.0),
                      _cdeStepButton(1, '+'),
                      const SizedBox(width: 8.0),
                      _cdeStepButton(10, '+10'),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8.0),
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: _cdePresetButtonsMaxWidth,
                  ),
                  child: Row(
                    children: [
                      _cdePresetButton('0', 0),
                      const SizedBox(width: 8.0),
                      _cdePresetButton('25', 25),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );

    final specialSection = Column(
      children: [
        SectionHeader('特殊项'),
        CheckboxCardTile(
          value: _sharedSand,
          onChanged: (value) => setState(() => _sharedSand = value ?? false),
          title: Text('站边白袍'),
          subtitle: Text('-1s'),
        ),
      ],
    );

    final itemSection = Column(
      children: [
        SectionHeader('装备'),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Expanded(
              child: CardField(
                title: '白 CD 词条 (%)',
                controller: _equipWhiteCdController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: const [_DecimalTextInputFormatter()],
                onChanged: (_) => setState(() {}),
                errorText: equipWhiteCd > 50 ? '> 50' : null,
              ),
            ),
            Expanded(
              child: CardField(
                title: '红 CD 词条 (s)',
                controller: _equipRedCdController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: const [_DecimalTextInputFormatter()],
                onChanged: (_) => setState(() {}),
                errorText: equipRedCd > 5 ? '> 5' : null,
              ),
            ),
          ],
        ),
      ],
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.toolCdCalculator),
        actions: [
          IconButton(
            tooltip: l10n.actionReset,
            icon: const Icon(Icons.refresh),
            onPressed: () => _confirmReset(l10n),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Stack(
          children: [
            Positioned.fill(
              child: ListView(
                padding: UIs.padding.copyWith(top: _paddingHeight, bottom: 24),
                children: [
                  unitSection,
                  baseCdSection,
                  cdeSection,
                  itemSection,
                  specialSection,
                ],
              ),
            ),
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: MeasureSize(
                onChange: (size) {
                  setState(() {
                    _paddingHeight = size.height;
                  });
                },
                child: Padding(
                  padding: UIs.padding,
                  child: CardTile(
                    cardType: CardType.glass,
                    title: AnimatedTextSwitcher(
                      child: Text(resultText, key: ValueKey(resultText)),
                    ),
                    subtitle: AnimatedTextSwitcher(
                      child: Text(detailText, key: ValueKey(detailText)),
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

/// 小数输入只允许一个点
class _DecimalTextInputFormatter extends TextInputFormatter {
  const _DecimalTextInputFormatter();

  static final RegExp _pattern = RegExp(r'^\d*\.?\d*$');

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    return _pattern.hasMatch(newValue.text) ? newValue : oldValue;
  }
}
