import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grow_castle_calculator_next/core/calc/level_spend_gold.dart';
import 'package:grow_castle_calculator_next/core/extension/num.dart';
import 'package:grow_castle_calculator_next/l10n/app_localizations.dart';
import 'package:grow_castle_calculator_next/model/userdata/user_data.dart';
import 'package:grow_castle_calculator_next/provider/userdata/user_data_selectors.dart';
import 'package:grow_castle_calculator_next/utils/ui.dart';
import 'package:grow_castle_calculator_next/view/extension/context_l10n.dart';
import 'package:grow_castle_calculator_next/view/widget/animated_widget/animated_text_switcher.dart';
import 'package:grow_castle_calculator_next/view/widget/card/cards.dart';
import 'package:material_ui/material_ui.dart';
import 'package:measure_size/measure_size.dart';

enum _UpgradeUnitType { castle, townArcher, heroCommanderTower }

int _unitIdOf(_UpgradeUnitType type) => switch (type) {
  _UpgradeUnitType.castle => 1,
  _UpgradeUnitType.townArcher => 2,
  _UpgradeUnitType.heroCommanderTower => 3,
};

String _typeLabel(AppLocalizations l10n, _UpgradeUnitType type) => switch (type) {
  _UpgradeUnitType.castle => l10n.unitNameCastle,
  _UpgradeUnitType.townArcher => l10n.unitNameTownArcher,
  _UpgradeUnitType.heroCommanderTower => l10n.upgradeCostHeroCommanderTower,
};

/// 当前用户某个单位的名称与等级，用于第一等级输入框联想
class _UnitLevelSuggestion {
  const _UnitLevelSuggestion({required this.name, required this.level});

  final String name;
  final int level;
}

/// 升级花费计算页
class UpgradeCostPage extends ConsumerStatefulWidget {
  const UpgradeCostPage({super.key});

  @override
  ConsumerState<UpgradeCostPage> createState() => _UpgradeCostPageState();
}

class _UpgradeCostPageState extends ConsumerState<UpgradeCostPage> {
  static _UpgradeUnitType _savedType = _UpgradeUnitType.castle;
  static String _savedFrom = '';
  static String _savedTo = '';

  final TextEditingController _fromController = TextEditingController();
  final TextEditingController _toController = TextEditingController();

  late _UpgradeUnitType _type;
  double _paddingHeight = 0.0;

  @override
  void initState() {
    super.initState();
    _type = _savedType;
    _fromController
      ..text = _savedFrom
      ..addListener(_onInputChanged);
    _toController
      ..text = _savedTo
      ..addListener(_onInputChanged);
  }

  @override
  void dispose() {
    _savedType = _type;
    _savedFrom = _fromController.text;
    _savedTo = _toController.text;
    _fromController
      ..removeListener(_onInputChanged)
      ..dispose();
    _toController
      ..removeListener(_onInputChanged)
      ..dispose();
    super.dispose();
  }

  void _onInputChanged() {
    if (mounted) setState(() {});
  }

  void _reset() {
    setState(() {
      _type = _UpgradeUnitType.castle;
      _fromController.text = '';
      _toController.text = '';
    });
  }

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

  List<_UnitLevelSuggestion> _suggestionsFor(
    UserData user,
    AppLocalizations l10n,
  ) {
    final ids = switch (_type) {
      _UpgradeUnitType.castle => const <int>[1],
      _UpgradeUnitType.townArcher => const <int>[2],
      _UpgradeUnitType.heroCommanderTower => [
        for (final id in user.cardIds)
          if (id != 1 && id != 2) id,
      ],
    };
    return [
      for (final id in ids)
        _UnitLevelSuggestion(
          name: () {
            final custom = user.textValues[id]?.trim() ?? '';
            if (custom.isNotEmpty) return custom;
            return id == 1
                ? l10n.unitNameCastle
                : id == 2
                ? l10n.unitNameTownArcher
                : l10n.unitNameGeneric(id);
          }(),
          level: int.tryParse(user.numberValues[id] ?? '') ?? 0,
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final user = ref.watch(currentUserProvider);
    final suggestions = _suggestionsFor(user, l10n);

    final from = int.tryParse(_fromController.text.trim());
    final to = int.tryParse(_toController.text.trim());
    final valid = from != null && to != null && from >= 0 && to >= 0;
    final unitId = _unitIdOf(_type);
    final fromCost = valid ? unitLevelSpendGold(from, unitId) : 0.0;
    final toCost = valid ? unitLevelSpendGold(to, unitId) : 0.0;
    final difference = toCost - fromCost;
    final resultText = valid
        ? '${difference > 0 ? '+' : ''}${context.formatCompact(difference)}'
        : '-';
    final detailText = valid
        ? 'Lv. ${from.format()} -> Lv. ${to.format()}'
        : l10n.upgradeCostInvalid;

    final fromField = CardAutocomplete<_UnitLevelSuggestion>(
      key: ValueKey(_type),
      title: l10n.upgradeCostFromLevel,
      controller: _fromController,
      optionsBuilder: (value) {
        final query = value.text.trim().toLowerCase();
        if (query.isEmpty) return suggestions;
        return suggestions.where(
          (s) =>
              s.name.toLowerCase().contains(query) ||
              '${s.level}'.contains(query) ||
              'lv.${s.level}'.contains(query),
        );
      },
      displayStringForOption: (suggestion) => '${suggestion.level}',
      optionBuilder: (context, suggestion) => Row(
        children: [
          Expanded(
            child: Text(suggestion.name, overflow: TextOverflow.ellipsis),
          ),
          const SizedBox(width: 8.0),
          Text(
            'Lv. ${suggestion.level.format()}',
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
      onSelected: (_) => setState(() {}),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.upgradeCost),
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
                padding: UIs.padding.copyWith(
                  top: _paddingHeight,
                  bottom: 24.0,
                ),
                children: [
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      for (final type in _UpgradeUnitType.values) ...[
                        ChoiceChip(
                          label: Text(_typeLabel(l10n, type)),
                          selected: _type == type,
                          onSelected: (selected) {
                            if (selected) setState(() => _type = type);
                          },
                        ),
                      ],
                    ],
                  ),
                  fromField,
                  CardField(
                    title: l10n.upgradeCostToLevel,
                    controller: _toController,
                    keyboardType: const TextInputType.numberWithOptions(),
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  ),
                ],
              ),
            ),
            Positioned(
              top: 0.0,
              left: 0.0,
              right: 0.0,
              child: MeasureSize(
                onChange: (size) {
                  setState(() => _paddingHeight = size.height);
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
