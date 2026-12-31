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
import 'package:grow_castle_calculator_next/view/widget/app_bar/app_bar_info.dart';
import 'package:grow_castle_calculator_next/view/widget/app_bar/app_bar_item.dart';
import 'package:grow_castle_calculator_next/view/widget/card/cards.dart';
import 'package:grow_castle_calculator_next/view/widget/pill_chip/pill_chip.dart';
import 'package:grow_castle_calculator_next/view/widget/section_header.dart';
import 'package:material_ui/material_ui.dart';
import 'package:measure_size/measure_size.dart';

enum _UpgradeUnitType { castle, townArcher, heroCommanderTower }

const _upgradeCostMotionDuration = Duration(milliseconds: 260);
const _upgradeCostMotionCurve = Curves.easeInOutCubic;

int _unitIdOf(_UpgradeUnitType type) => switch (type) {
  _UpgradeUnitType.castle => 1,
  _UpgradeUnitType.townArcher => 2,
  _UpgradeUnitType.heroCommanderTower => 3,
};

String _typeLabel(AppLocalizations l10n, _UpgradeUnitType type) =>
    switch (type) {
      _UpgradeUnitType.castle => l10n.unitNameCastle,
      _UpgradeUnitType.townArcher => l10n.unitNameTownArcher,
      _UpgradeUnitType.heroCommanderTower => l10n.upgradeCostHeroLeaderTower,
    };

class _SavedTransferUnit {
  const _SavedTransferUnit({
    required this.type,
    required this.from,
    required this.to,
  });

  final _UpgradeUnitType type;
  final String from;
  final String to;
}

class _TransferUnit {
  _TransferUnit({
    this.type = _UpgradeUnitType.heroCommanderTower,
    String from = '',
    String to = '',
  }) : fromController = TextEditingController(text: from),
       toController = TextEditingController(text: to);

  _UpgradeUnitType type;
  final TextEditingController fromController;
  final TextEditingController toController;

  void dispose() {
    fromController.dispose();
    toController.dispose();
  }
}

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
  static _UpgradeUnitType _savedType = _UpgradeUnitType.heroCommanderTower;
  static String _savedFrom = '';
  static String _savedTo = '';
  static List<_SavedTransferUnit> _savedTransferUnits = const [
    _SavedTransferUnit(type: _UpgradeUnitType.heroCommanderTower, from: '', to: ''),
  ];

  final TextEditingController _fromController = TextEditingController();
  final TextEditingController _toController = TextEditingController();
  final List<_TransferUnit> _transferUnits = [
    for (final saved in _savedTransferUnits)
      _TransferUnit(type: saved.type, from: saved.from, to: saved.to),
  ];

  late _UpgradeUnitType _type;
  double _paddingHeight = 0.0;
  bool _updatingAutomaticLevel = false;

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
    for (final unit in _transferUnits) {
      unit.fromController.addListener(_onInputChanged);
      unit.toController.addListener(_onInputChanged);
    }
  }

  @override
  void dispose() {
    _savedType = _type;
    _savedFrom = _fromController.text;
    _savedTo = _toController.text;
    _savedTransferUnits = [
      for (final unit in _transferUnits)
        _SavedTransferUnit(
          type: unit.type,
          from: unit.fromController.text,
          to: unit.toController.text,
        ),
    ];
    _fromController
      ..removeListener(_onInputChanged)
      ..dispose();
    _toController
      ..removeListener(_onInputChanged)
      ..dispose();
    for (final unit in _transferUnits) {
      unit.dispose();
    }
    super.dispose();
  }

  void _onInputChanged() {
    if (!mounted || _updatingAutomaticLevel) return;
    _syncAutomaticTransferLevel();
    setState(() {});
  }

  void _syncAutomaticTransferLevel() {
    if (_transferUnits.length != 1) return;

    final from = int.tryParse(_fromController.text.trim());
    final to = int.tryParse(_toController.text.trim());
    final transferFrom = int.tryParse(
      _transferUnits.single.fromController.text.trim(),
    );
    if (from == null ||
        to == null ||
        from < 0 ||
        to < 0 ||
        transferFrom == null ||
        transferFrom < 0) {
      _setAutomaticTransferLevel('');
      return;
    }

    final difference =
        unitLevelSpendGold(to, _unitIdOf(_type)) -
        unitLevelSpendGold(from, _unitIdOf(_type));
    if (difference >= 0) {
      _setAutomaticTransferLevel('');
      return;
    }

    final targetLevel = _maxAffordableLevel(
      from: transferFrom,
      budget: -difference,
      unitId: _unitIdOf(_transferUnits.single.type),
    );
    _setAutomaticTransferLevel('$targetLevel');
  }

  void _setAutomaticTransferLevel(String text) {
    final controller = _transferUnits.single.toController;
    if (controller.text == text) return;

    _updatingAutomaticLevel = true;
    controller.text = text;
    _updatingAutomaticLevel = false;
  }

  int _maxAffordableLevel({
    required int from,
    required double budget,
    required int unitId,
  }) {
    final fromCost = unitLevelSpendGold(from, unitId);
    bool isAffordable(int level) =>
        unitLevelSpendGold(level, unitId) - fromCost <= budget;

    var low = from;
    var high = from + 1;
    while (high > low && isAffordable(high)) {
      low = high;
      if (high > 0x3FFFFFFFFFFFFFFF) return high;
      high *= 2;
    }

    while (low + 1 < high) {
      final middle = low + (high - low) ~/ 2;
      if (isAffordable(middle)) {
        low = middle;
      } else {
        high = middle;
      }
    }
    return low;
  }

  void _addTransferUnit() {
    final unit = _TransferUnit()
      ..fromController.addListener(_onInputChanged)
      ..toController.addListener(_onInputChanged);
    final clearAutomaticTarget = _transferUnits.length == 1;
    setState(() {
      _transferUnits.add(unit);
      if (clearAutomaticTarget) {
        _updatingAutomaticLevel = true;
        _transferUnits.first.toController.clear();
        _updatingAutomaticLevel = false;
      }
    });
  }

  void _removeTransferUnit(_TransferUnit unit) {
    if (_transferUnits.length <= 1) return;
    unit
      ..fromController.removeListener(_onInputChanged)
      ..toController.removeListener(_onInputChanged)
      ..dispose();
    setState(() => _transferUnits.remove(unit));
    _syncAutomaticTransferLevel();
  }

  void _reset() {
    setState(() {
      _type = _UpgradeUnitType.heroCommanderTower;
      _fromController.text = '';
      _toController.text = '';
      for (final unit in _transferUnits.skip(1).toList()) {
        unit
          ..fromController.removeListener(_onInputChanged)
          ..toController.removeListener(_onInputChanged)
          ..dispose();
      }
      _transferUnits
        ..removeRange(1, _transferUnits.length)
        ..first.type = _UpgradeUnitType.heroCommanderTower
        ..first.fromController.text = ''
        ..first.toController.text = '';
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
    _UpgradeUnitType type,
  ) {
    final ids = switch (type) {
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
    final suggestions = _suggestionsFor(user, l10n, _type);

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
    final transferBudget = valid && difference < 0 ? -difference : null;
    final transferCosts = [
      for (final unit in _transferUnits) _transferCost(unit),
    ];
    final transferTotal = transferCosts.fold<double>(
      0,
      (total, cost) => total + (cost ?? 0),
    );

    final fromField = _buildFromLevelField(
      controller: _fromController,
      suggestions: suggestions,
      key: ValueKey(_type),
      user: user,
      l10n: l10n,
      theme: theme,
      scheme: scheme,
    );

    final appBarInfo = AppBarInfo(children: [AppBarItem.currentUser()]);

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.tabUpgradeCostAndGoldTransfer,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            appBarInfo,
          ],
        ),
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
                  SectionHeader(l10n.upgradeCostTitle),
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
                            if (selected) {
                              setState(() => _type = type);
                              _syncAutomaticTransferLevel();
                            }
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
                    helperText: (int.tryParse(_toController.text) == null
                        ? '-'
                        : ('${(int.parse(_toController.text) / user.wave).format(fractionDigits: 3)}'
                              ' / '
                              '${(user.wave / int.parse(_toController.text)).format(fractionDigits: 3)}')),
                    trailing: Tooltip(
                      message: '${l10n.upgradeCostToLevel} -> 10000',
                      child: FilledButton.tonal(
                        onPressed: () => _toController.text = '10000',
                        child: Text('-> 10000'),
                      ),
                    ),
                  ),
                  AnimatedSize(
                    duration: _upgradeCostMotionDuration,
                    curve: _upgradeCostMotionCurve,
                    alignment: Alignment.topCenter,
                    child: AnimatedSwitcher(
                      duration: _upgradeCostMotionDuration,
                      switchInCurve: _upgradeCostMotionCurve,
                      switchOutCurve: _upgradeCostMotionCurve,
                      transitionBuilder: (child, animation) => SizeTransition(
                        alignment: Alignment.topCenter,
                        sizeFactor: animation,
                        child: FadeTransition(opacity: animation, child: child),
                      ),
                      child: transferBudget == null
                          ? const SizedBox.shrink(key: ValueKey('no-transfer'))
                          : Column(
                              key: const ValueKey('transfer'),
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                AnimatedSize(
                                  duration: _upgradeCostMotionDuration,
                                  curve: _upgradeCostMotionCurve,
                                  alignment: Alignment.topCenter,
                                  child: Column(
                                    children: [
                                      for (
                                        var index = 0;
                                        index < _transferUnits.length;
                                        index++
                                      )
                                        TweenAnimationBuilder<double>(
                                          key: ObjectKey(_transferUnits[index]),
                                          tween: Tween(begin: 0, end: 1),
                                          duration: _upgradeCostMotionDuration,
                                          curve: _upgradeCostMotionCurve,
                                          builder: (context, value, child) =>
                                              Opacity(
                                                opacity: value,
                                                child: Transform.translate(
                                                  offset: Offset(
                                                    0,
                                                    (1 - value) * 10,
                                                  ),
                                                  child: child,
                                                ),
                                              ),
                                          child: _buildTransferUnit(
                                            _transferUnits[index],
                                            index,
                                            user,
                                            l10n,
                                            theme,
                                            scheme,
                                            transferCosts[index],
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.only(
                                    top: 8,
                                    bottom: 8,
                                  ),
                                  child: Center(
                                    child: ConstrainedBox(
                                      constraints: const BoxConstraints(
                                        maxWidth: 240,
                                      ),
                                      child: SizedBox(
                                        width: double.infinity,
                                        child: FilledButton.icon(
                                          onPressed: _addTransferUnit,
                                          icon: const Icon(Icons.add),
                                          label: Text(l10n.actionAdd),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                    ),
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
                    outTrailing: AnimatedSize(
                      duration: _upgradeCostMotionDuration,
                      curve: _upgradeCostMotionCurve,
                      alignment: Alignment.centerRight,
                      child: AnimatedSwitcher(
                        duration: _upgradeCostMotionDuration,
                        switchInCurve: _upgradeCostMotionCurve,
                        switchOutCurve: _upgradeCostMotionCurve,
                        transitionBuilder: (child, animation) =>
                            ScaleTransition(
                              scale: animation,
                              child: FadeTransition(
                                opacity: animation,
                                child: child,
                              ),
                            ),
                        child:
                            transferBudget == null || _transferUnits.length <= 1
                            ? const SizedBox.shrink(
                                key: ValueKey('no-transfer-summary'),
                              )
                            : ConstrainedBox(
                                key: const ValueKey('transfer-summary'),
                                constraints: const BoxConstraints(
                                  maxWidth: 144,
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    AnimatedTextSwitcher(
                                      alignment: Alignment.centerRight,
                                      child: Text(
                                        context.formatCompact(transferTotal),
                                        textAlign: TextAlign.end,
                                        style: theme.textTheme.bodyMedium,
                                        key: ValueKey(transferTotal),
                                      ),
                                    ),
                                    PillChip(
                                      text:
                                          (-difference - transferTotal > 0
                                              ? '+'
                                              : '') +
                                          context.formatCompact(
                                            -difference - transferTotal,
                                          ),
                                      backgroundColor: switch (-difference -
                                          transferTotal) {
                                        > 0 => Colors.green,
                                        < 0 => Colors.red,
                                        _ => null,
                                      },
                                    ),
                                  ],
                                ),
                              ),
                      ),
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

  double? _transferCost(_TransferUnit unit) {
    final from = int.tryParse(unit.fromController.text.trim());
    final to = int.tryParse(unit.toController.text.trim());
    if (from == null || to == null || from < 0 || to < from) return null;

    final unitId = _unitIdOf(unit.type);
    return unitLevelSpendGold(to, unitId) - unitLevelSpendGold(from, unitId);
  }

  Widget _buildTransferUnit(
    _TransferUnit unit,
    int index,
    UserData user,
    AppLocalizations l10n,
    ThemeData theme,
    ColorScheme scheme,
    double? cost,
  ) {
    final isAutomatic = _transferUnits.length == 1;
    final suggestions = _suggestionsFor(user, l10n, unit.type);
    return Column(
      children: [
        SectionHeader(
          '${l10n.upgradeCostTransferTitle} - ${l10n.unitNameGeneric(index + 1)}',
          trailing: Row(
            children: [
              PillChip(text: cost == null ? '-' : context.formatCompact(cost)),
            ],
          ),
        ),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          runSpacing: 4,
          children: [
            for (final type in _UpgradeUnitType.values) ...[
              ChoiceChip(
                label: Text(_typeLabel(l10n, type)),
                selected: unit.type == type,
                onSelected: (selected) {
                  if (selected) {
                    setState(() => unit.type = type);
                    _syncAutomaticTransferLevel();
                  }
                },
              ),
            ],
          ],
        ),
        _buildFromLevelField(
          controller: unit.fromController,
          suggestions: suggestions,
          key: ValueKey(unit.type),
          user: user,
          l10n: l10n,
          theme: theme,
          scheme: scheme,
        ),
        CardField(
          title: l10n.upgradeCostToLevel,
          controller: unit.toController,
          enabled: !isAutomatic,
          keyboardType: const TextInputType.numberWithOptions(),
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          helperText: suggestions.isEmpty
              ? null
              : (int.tryParse(unit.toController.text) == null
                  ? '-'
                  : ('${(int.parse(unit.toController.text) / user.wave).format(fractionDigits: 3)}'
                        ' / '
                        '${(user.wave / int.parse(unit.toController.text)).format(fractionDigits: 3)}')),
          trailing: AnimatedSize(
            duration: _upgradeCostMotionDuration,
            curve: _upgradeCostMotionCurve,
            alignment: Alignment.centerLeft,
            child: AnimatedSwitcher(
              duration: _upgradeCostMotionDuration,
              switchInCurve: _upgradeCostMotionCurve,
              switchOutCurve: _upgradeCostMotionCurve,
              transitionBuilder: (child, animation) => ScaleTransition(
                scale: animation,
                child: FadeTransition(opacity: animation, child: child),
              ),
              child: _transferUnits.length > 1
                  ? IconButton(
                      key: const ValueKey('remove-transfer-unit'),
                      tooltip: l10n.actionRemove,
                      color: scheme.error,
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () => _removeTransferUnit(unit),
                    )
                  : const SizedBox.shrink(
                      key: ValueKey('no-remove-transfer-unit'),
                    ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFromLevelField({
    required TextEditingController controller,
    required List<_UnitLevelSuggestion> suggestions,
    required Key key,
    required UserData user,
    required AppLocalizations l10n,
    required ThemeData theme,
    required ColorScheme scheme,
  }) {
    return CardAutocomplete<_UnitLevelSuggestion>(
      key: key,
      title: l10n.upgradeCostFromLevel,
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(),
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      helperText: (int.tryParse(controller.text) == null
          ? '-'
          : ('${(int.parse(controller.text) / user.wave).format(fractionDigits: 3)}'
                ' / '
                '${(user.wave / int.parse(controller.text)).format(fractionDigits: 3)}')),
      optionsBuilder: (value) {
        final query = value.text.trim().toLowerCase();
        if (query.isEmpty) return suggestions;
        return suggestions.where(
          (suggestion) =>
              suggestion.name.toLowerCase().contains(query) ||
              '${suggestion.level}'.contains(query) ||
              'lv.${suggestion.level}'.contains(query),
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
  }
}
