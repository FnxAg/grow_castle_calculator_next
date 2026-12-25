import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grow_castle_calculator_next/core/calc/wave_speed.dart';
import 'package:grow_castle_calculator_next/core/extension/num.dart';
import 'package:grow_castle_calculator_next/l10n/app_localizations.dart';
import 'package:grow_castle_calculator_next/model/userdata/user_data.dart';
import 'package:grow_castle_calculator_next/provider/userdata/user_data_provider.dart';
import 'package:grow_castle_calculator_next/provider/userdata/user_data_selectors.dart';
import 'package:grow_castle_calculator_next/utils/ui.dart';
import 'package:grow_castle_calculator_next/view/extension/context_l10n.dart';
import 'package:grow_castle_calculator_next/view/responsive/breakpoints.dart';
import 'package:grow_castle_calculator_next/view/widget/app_bar/app_bar_info.dart';
import 'package:grow_castle_calculator_next/view/widget/app_bar/app_bar_item.dart';
import 'package:grow_castle_calculator_next/view/widget/card/cards.dart';
import 'package:grow_castle_calculator_next/view/widget/pill_chip/pill_chip.dart';
import 'package:grow_castle_calculator_next/view/widget/section_header.dart';
import 'package:material_ui/material_ui.dart';

/// 金挂 / 时挂时间合计超过 24h 的提示
const String _timeSumError = 'gabTime + tabTime > 24h';

/// 输入框里展示的原始输入值（整数不带小数位）
String _doubleText(double value) => value == value.roundToDouble()
    ? value.toStringAsFixed(0)
    : value.toString();

/// 收入页可编辑的数值项
enum _IncomeField {
  /// 通天塔等级
  infiniteColony,

  /// 额外殖民地 C
  icCooldown,

  /// 额外殖民地 G
  icGold,

  /// 金挂平均收益
  gabBonus,

  /// GPH
  gpw,

  /// 每日金挂时间
  gabTime,

  /// 每日时挂时间
  tabTime;

  bool get digitsOnly => switch (this) {
    infiniteColony || icCooldown || icGold => true,
    gabBonus || gpw || gabTime || tabTime => false,
  };

  /// FAB 下不可编辑
  bool get disabledInFab => this == gabBonus || this == gpw;

  String title(AppLocalizations l10n) => switch (this) {
    infiniteColony => '${l10n.labelInfiniteColonyLevel} (Lv.)',
    icCooldown => l10n.labelExtraColonyCooldownSkill,
    icGold => l10n.labelExtraColonyGoldSkill,
    gabBonus => '${l10n.labelGabAverageBonus} (%)',
    gpw => 'GPW',
    gabTime => '${l10n.labelDailyGabTime} (h)',
    tabTime => '${l10n.labelDailyTabTime} (h)',
  };

  String inputText(UserData user) => switch (this) {
    infiniteColony => '${user.infiniteColony}',
    icCooldown => '${user.icCooldownSkill}',
    icGold => '${user.icGoldSkill}',
    gabBonus => _doubleText(user.gabBonus),
    gpw => ((user.gabBonus / 100 + 1) * 456).toStringAsFixed(2),
    gabTime => _doubleText(user.gabTime),
    tabTime => _doubleText(user.tabTime),
  };
}

/// 收入计算页
class IncomePage extends ConsumerStatefulWidget {
  const IncomePage({super.key});

  @override
  ConsumerState<IncomePage> createState() => _IncomePageState();
}

class _IncomePageState extends ConsumerState<IncomePage> {
  late final Map<_IncomeField, TextEditingController> _controllers;
  late final Map<_IncomeField, FocusNode> _focusNodes;
  final Map<_IncomeField, String?> _errors = {};

  @override
  void initState() {
    super.initState();
    final user = ref.read(currentUserProvider);
    _controllers = {
      for (final field in _IncomeField.values)
        field: TextEditingController(text: field.inputText(user)),
    };
    _focusNodes = {
      for (final field in _IncomeField.values)
        field: FocusNode()..addListener(() => _onFocusChanged(field)),
    };
  }

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    for (final focusNode in _focusNodes.values) {
      focusNode.dispose();
    }
    super.dispose();
  }

  void _onFocusChanged(_IncomeField field) {
    if (!_focusNodes[field]!.hasFocus) _commit(field, revertOnError: true);
  }

  /// 校验并保存；[revertOnError] 时非法输入回退为已保存的值
  void _commit(_IncomeField field, {bool revertOnError = false}) {
    if (field.disabledInFab &&
        ref.read(currentUserProvider).waveStatus == WaveStatus.fab) {
      return;
    }
    final text = _controllers[field]!.text.trim();
    if (text.isEmpty) {
      if (revertOnError) _reset(field);
      return;
    }
    final String? error;
    if (!field.digitsOnly && double.tryParse(text) == null) {
      error = AppLocalizations.of(context).errorValueNotNumber;
    } else {
      error = _validate(field, text);
    }
    if (error != null) {
      _setError(field, error);
      if (revertOnError) _reset(field);
      return;
    }
    _setError(field, null);
    _save(field, text);
  }

  String? _validate(_IncomeField field, String text) {
    final value = double.tryParse(text) ?? 0.0;
    final other = switch (field) {
      _IncomeField.gabTime => _textValue(_IncomeField.tabTime),
      _IncomeField.tabTime => _textValue(_IncomeField.gabTime),
      _ => null,
    };
    return other != null && value + other > 24.0 + 1e-9 ? _timeSumError : null;
  }

  double _textValue(_IncomeField field) =>
      double.tryParse(_controllers[field]!.text.trim()) ?? 0.0;

  void _save(_IncomeField field, String text) {
    final users = ref.read(usersProvider.notifier);
    switch (field) {
      case _IncomeField.infiniteColony:
        users.update(infiniteColony: int.tryParse(text) ?? 0);
      case _IncomeField.icCooldown:
        users.update(icCooldownSkill: int.tryParse(text) ?? 0);
      case _IncomeField.icGold:
        users.update(icGoldSkill: int.tryParse(text) ?? 0);
      case _IncomeField.gabBonus:
        users.update(gabBonus: double.tryParse(text) ?? 0.0);
      case _IncomeField.gpw:
        final gph = double.tryParse(text) ?? 0.0;
        final gabBonus = (gph / 456 - 1) * 100;
        users.update(gabBonus: double.parse(gabBonus.toStringAsFixed(2)));
      case _IncomeField.gabTime:
        users.update(gabTime: double.tryParse(text) ?? 0.0);
      case _IncomeField.tabTime:
        users.update(tabTime: double.tryParse(text) ?? 0.0);
    }
  }

  void _setError(_IncomeField field, String? error) {
    if (_errors[field] == error) return;
    setState(() => _errors[field] = error);
  }

  void _reset(_IncomeField field) {
    final text = field.inputText(ref.read(currentUserProvider));
    _controllers[field]!.text = text;
    setState(() => _errors.remove(field));
  }

  /// 外部数据变化时同步输入框；[force] 时覆盖聚焦中的输入框（切换用户/重载）
  void _syncFromUser(UserData user, {bool force = false}) {
    var errorsChanged = false;
    for (final field in _IncomeField.values) {
      if (!force && _focusNodes[field]!.hasFocus) continue;
      final text = field.inputText(user);
      final controller = _controllers[field]!;
      if (controller.text != text) controller.text = text;
      if (_errors[field] != null) errorsChanged = true;
    }
    if (errorsChanged) setState(() => _errors.clear());
  }

  String? _errorText(_IncomeField field) {
    final error = _errors[field];
    if (error != null) return error;
    if (field == _IncomeField.gabTime || field == _IncomeField.tabTime) {
      final sum =
          _textValue(_IncomeField.gabTime) + _textValue(_IncomeField.tabTime);
      if (sum > 24.0 + 1e-9) return _timeSumError;
    }
    return null;
  }

  Widget _field(
    _IncomeField field,
    AppLocalizations l10n,
    UserData user, {
    bool enabled = true,
  }) {
    return CardField(
      title: field.title(l10n),
      controller: _controllers[field]!,
      focusNode: _focusNodes[field]!,
      enabled: enabled,
      keyboardType: TextInputType.numberWithOptions(decimal: !field.digitsOnly),
      inputFormatters: field.digitsOnly
          ? [FilteringTextInputFormatter.digitsOnly]
          : null,
      trailing: field == _IncomeField.infiniteColony
          ? PillChip(text: (user.infiniteColony * 1000 / user.wave).format())
          : null,
      errorText: _errorText(field),
      onChanged: (_) => _commit(field),
    );
  }

  Widget _buildList({required bool wide, required AppLocalizations l10n}) {
    final english = context.isCompactUnitEnglish;
    final traditional = context.isTraditionalChineseLocale;
    final englishStyle = context.compactEnglishStyle;
    final income = ref.watch(dailyIncomeProvider);
    final user = ref.watch(currentUserProvider);
    final isFab = user.waveStatus == WaveStatus.fab;
    Widget sectionHeaderTrailing(_, String text) => PillChip(text: text);

    final list = ListView(
      padding: UIs.padding,
      children: [
        SectionHeader(l10n.labelTime),
        _field(_IncomeField.gabTime, l10n, user),
        _field(_IncomeField.tabTime, l10n, user),
        SectionHeader(
          l10n.tabIncomeWave,
          trailing: sectionHeaderTrailing(
            Icons.bolt,
            income.autoBattle.formatCompact(
              english: english,
              traditional: traditional,
              englishStyle: englishStyle,
            ),
          ),
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Expanded(
              child: _field(
                _IncomeField.gabBonus,
                l10n,
                user,
                enabled: !isFab,
              ),
            ),
            const Text('/'),
            Expanded(
              child: _field(_IncomeField.gpw, l10n, user, enabled: !isFab),
            ),
          ],
        ),
        SectionHeader(
          l10n.tabIncomeColony,
          trailing: sectionHeaderTrailing(
            Icons.terrain,
            income.colony.formatCompact(
              english: english,
              traditional: traditional,
              englishStyle: englishStyle,
            ),
          ),
        ),
        _field(_IncomeField.infiniteColony, l10n, user),
        _field(_IncomeField.icCooldown, l10n, user),
        _field(_IncomeField.icGold, l10n, user),
        SwitchCardTile(
          title: Text(l10n.labelWheel),
          value: ref.watch(currentUserProvider.select((u) => u.equipWheel)),
          onChanged: (value) => ref.read(usersProvider.notifier).update(equipWheel: value),
        ),
        SwitchCardTile(
          title: Text(l10n.labelWhip),
          value: ref.watch(currentUserProvider.select((u) => u.equipWhip)),
          onChanged: (value) => ref.read(usersProvider.notifier).update(equipWhip: value),
        ),
        SectionHeader(
          l10n.tabIncomeOther,
          trailing: sectionHeaderTrailing(
            Icons.park,
            income.other.formatCompact(
              english: english,
              traditional: traditional,
              englishStyle: englishStyle,
            ),
          ),
        ),
        SwitchCardTile(
          title: Text(l10n.labelSeasonColony),
          value: ref.watch(currentUserProvider.select((u) => u.seasonColony)),
          onChanged: (value) => ref.read(usersProvider.notifier).update(seasonColony: value),
        ),
        SwitchCardTile(
          title: Text(l10n.labelGoldenTree),
          value: ref.watch(currentUserProvider.select((u) => u.goldenTree)),
          onChanged: (value) => ref.read(usersProvider.notifier).update(goldenTree: value),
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
    );
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final wide = context.isWideContent;
    ref.listen(currentUserProvider, (_, next) => _syncFromUser(next));
    ref.listen(userReloadSignalProvider, (previous, next) {
      if (previous?.username != next.username ||
          previous?.dataVersion != next.dataVersion) {
        _syncFromUser(ref.read(currentUserProvider), force: true);
      }
    });
    final list = _buildList(wide: wide, l10n: l10n);

    final appBarInfo = AppBarInfo(
      children: [AppBarItem.currentUser(), AppBarItem.currentUserDailyIncome()],
    );

    final appBarActions = [
      IconButton(
        icon: const Icon(Icons.info_outline),
        tooltip: l10n.tooltipInfo,
        onPressed: () {
          showDialog<void>(
            context: context,
            builder: (context) {
              return AlertDialog(
                title: Text(l10n.tooltipInfo),
                content: Text(l10n.dialogIncomeNotice),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(l10n.actionClose),
                  ),
                ],
              );
            },
          );
        },
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: .start,
          children: [Text(l10n.tabIncome), appBarInfo],
        ),
        actions: appBarActions,
      ),
      body: SafeArea(
        top: false,
        child: KeyedSubtree(
          key: ValueKey(ref.watch(userReloadSignalProvider)),
          child: list,
        ),
      ),
    );
  }
}
