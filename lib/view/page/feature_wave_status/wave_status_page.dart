import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grow_castle_calculator_next/core/calc/wave_speed.dart';
import 'package:grow_castle_calculator_next/l10n/app_localizations.dart';
import 'package:grow_castle_calculator_next/model/userdata/user_data.dart';
import 'package:grow_castle_calculator_next/provider/userdata/user_data_provider.dart';
import 'package:grow_castle_calculator_next/provider/userdata/user_data_selectors.dart';
import 'package:grow_castle_calculator_next/utils/ui.dart';
import 'package:grow_castle_calculator_next/view/widget/animated_widget/animated_text_switcher.dart';
import 'package:grow_castle_calculator_next/view/widget/app_bar/app_bar_info.dart';
import 'package:grow_castle_calculator_next/view/widget/app_bar/app_bar_item.dart';
import 'package:grow_castle_calculator_next/view/widget/card/cards.dart';
import 'package:grow_castle_calculator_next/view/widget/section_header.dart';
import 'package:material_ui/material_ui.dart';

enum _ExpansionCardControllerType {
  gameSpeed,
  chronoBonus,
  devilHornSkip,
}

/// 跳波状态页
class WaveStatusPage extends ConsumerStatefulWidget {
  const WaveStatusPage({super.key});

  @override
  ConsumerState<WaveStatusPage> createState() => _WaveStatusPageState();
}

class _WaveStatusPageState extends ConsumerState<WaveStatusPage> {
  final Map<_ExpansionCardControllerType, ExpansibleController>
  _expansionCardControllers = {
    for (final type in _ExpansionCardControllerType.values)
      type: ExpansibleController(),
  };

  static List<(GameSpeed, String)> _gameSpeedEntries(AppLocalizations l10n) => [
    (GameSpeed.x1, l10n.optionSpeed1x),
    (GameSpeed.x2, l10n.optionSpeed2x),
    (GameSpeed.x3, l10n.optionSpeed3x),
  ];

  static List<(ChronoBonus, String)> _chronoEntries(AppLocalizations l10n) => [
    (ChronoBonus.none, l10n.optionNone),
    (ChronoBonus.white, l10n.optionChronoWhite),
    (ChronoBonus.yellow, l10n.optionChronoYellow),
    (ChronoBonus.blue, l10n.optionChronoBlue),
  ];

  static List<(bool, String)> _equipEntries(AppLocalizations l10n) => [
    (false, l10n.optionNotEquipped),
    (true, l10n.optionEquipped),
  ];

  static List<(DevilHornSkip, String)> _devilHornEntries(
    AppLocalizations l10n,
  ) => [
    (DevilHornSkip.none, l10n.optionNone),
    (DevilHornSkip.plus1, '+1'),
    (DevilHornSkip.plus2, '+2'),
    (DevilHornSkip.plus3, '+3'),
    (DevilHornSkip.plus4, '+4'),
    (DevilHornSkip.plus5, '+5'),
  ];

  @override
  Widget build(BuildContext context) {
    final ref = this.ref;
    final l10n = AppLocalizations.of(context);
    final user = ref.watch(currentUserProvider);
    final wph = ref.watch(theoreticalWphProvider);
    final rwph = ref.watch(theoreticalRwphProvider);
    final wps = ref.watch(theoreticalWpsProvider);

    final appBarInfo = AppBarInfo(children: [AppBarItem.currentUser()]);

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: .start,
          children: [Text(l10n.tabWaveStatus), appBarInfo],
        ),
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: UIs.padding,
          children: [
            _ResultCard(wph: wph, rwph: rwph, wps: wps),
            _DailyPlayTimeFields(),
            SectionHeader(l10n.tabWaveStatus),
            // 游戏速度：gameSpeed
            ExpansionCardTile(
              controller:
                  _expansionCardControllers[_ExpansionCardControllerType
                      .gameSpeed],
              title: Text(l10n.labelGameSpeed),
              subtitle: Text(
                _gameSpeedEntries(l10n)
                    .firstWhere((entry) => entry.$1 == user.gameSpeed)
                    .$2,
              ),
              children: [
                RadioGroup<GameSpeed>(
                  groupValue: user.gameSpeed,
                  onChanged: (value) {
                    if (value != null) {
                      ref.read(usersProvider.notifier).update(gameSpeed: value);
                      _expansionCardControllers[_ExpansionCardControllerType
                              .gameSpeed]!
                          .collapse();
                    }
                  },
                  child: Column(
                    children: [
                      for (final (value, label) in _gameSpeedEntries(l10n))
                        RadioCardTile<GameSpeed>(
                          title: Text(label),
                          value: value,
                        ),
                    ],
                  ),
                ),
              ],
            ),
            // 闹钟转职：chronoBonus
            ExpansionCardTile(
              controller:
                  _expansionCardControllers[_ExpansionCardControllerType
                      .chronoBonus],
              title: Text(l10n.labelChronoType),
              subtitle: Text(
                _chronoEntries(l10n)
                    .firstWhere((entry) => entry.$1 == user.chronoBonus)
                    .$2,
              ),
              children: [
                RadioGroup<ChronoBonus>(
                  groupValue: user.chronoBonus,
                  onChanged: (value) {
                    if (value != null) {
                      ref
                          .read(usersProvider.notifier)
                          .update(chronoBonus: value);
                      _expansionCardControllers[_ExpansionCardControllerType
                              .chronoBonus]!
                          .collapse();
                    }
                  },
                  child: Column(
                    children: [
                      for (final (value, label) in _chronoEntries(l10n))
                        RadioCardTile<ChronoBonus>(
                          title: Text(label),
                          value: value,
                        ),
                    ],
                  ),
                ),
              ],
            ),
            // 10%角：horn
            SwitchCardTile(
              title: Text(l10n.itemHorn),
              subtitle: Text(
                _equipEntries(l10n)
                    .firstWhere((entry) => entry.$1 == user.horn)
                    .$2,
              ),
              value: user.horn,
              onChanged: (value) =>
                  ref.read(usersProvider.notifier).update(horn: value),
            ),
            // 30%角：goldenHorn
            SwitchCardTile(
              title: Text(l10n.itemGoldenHorn),
              subtitle: Text(
                _equipEntries(l10n)
                    .firstWhere((entry) => entry.$1 == user.goldenHorn)
                    .$2,
              ),
              value: user.goldenHorn,
              onChanged: (value) =>
                  ref.read(usersProvider.notifier).update(goldenHorn: value),
            ),
            // 恶魔号角跳波数：devilHornSkip
            ExpansionCardTile(
              controller:
                  _expansionCardControllers[_ExpansionCardControllerType
                      .devilHornSkip],
              title: Text(l10n.labelDevilHornSkip),
              subtitle: Text(
                _devilHornEntries(l10n)
                    .firstWhere((entry) => entry.$1 == user.devilHornSkip)
                    .$2,
              ),
              children: [
                RadioGroup<DevilHornSkip>(
                  groupValue: user.devilHornSkip,
                  onChanged: (value) {
                    if (value != null) {
                      ref
                          .read(usersProvider.notifier)
                          .update(devilHornSkip: value);
                      _expansionCardControllers[_ExpansionCardControllerType
                              .devilHornSkip]!
                          .collapse();
                    }
                  },
                  child: Column(
                    children: [
                      for (final (value, label) in _devilHornEntries(l10n))
                        RadioCardTile<DevilHornSkip>(
                          title: Text(label),
                          value: value,
                        ),
                    ],
                  ),
                ),
              ],
            ),
            // 兽人号角：orcBand
            SwitchCardTile(
              title: Text(l10n.unitOrcBand),
              subtitle: Text(
                _equipEntries(l10n)
                    .firstWhere((entry) => entry.$1 == user.orcBand)
                    .$2,
              ),
              value: user.orcBand,
              onChanged: (value) =>
                  ref.read(usersProvider.notifier).update(orcBand: value),
            ),
            // 经验号角：militaryBandF
            SwitchCardTile(
              title: Text(l10n.unitMilitaryBandF),
              subtitle: Text(
                _equipEntries(l10n)
                    .firstWhere((entry) => entry.$1 == user.militaryBandF)
                    .$2,
              ),
              value: user.militaryBandF,
              onChanged: (value) => ref
                  .read(usersProvider.notifier)
                  .update(militaryBandF: value),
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

  /// 理论 WPS（按每日活跃时长折算的 120 小时波数）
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

enum _DailyPlayTimeField {
  fabTime,
  gabTime,
  tabTime;

  String title(AppLocalizations l10n) => switch (this) {
    fabTime => '${l10n.labelDailyFabTime} (h)',
    gabTime => '${l10n.labelDailyGabTime} (h)',
    tabTime => '${l10n.labelDailyTabTime} (h)',
  };

  String inputText(UserData user) => switch (this) {
    fabTime => _doubleText(user.fabTime),
    gabTime => _doubleText(user.gabTime),
    tabTime => _doubleText(user.tabTime),
  };
}

String _doubleText(double value) => value == value.roundToDouble()
    ? value.toStringAsFixed(0)
    : value.toString();

class _DailyPlayTimeFields extends ConsumerStatefulWidget {
  const _DailyPlayTimeFields();

  @override
  ConsumerState<_DailyPlayTimeFields> createState() =>
      _DailyPlayTimeFieldsState();
}

class _DailyPlayTimeFieldsState extends ConsumerState<_DailyPlayTimeFields> {
  static const _timeSumError = 'FAB + GAB + TAB > 24h';

  late final Map<_DailyPlayTimeField, TextEditingController> _controllers = {
    for (final field in _DailyPlayTimeField.values)
      field: TextEditingController(),
  };
  late final Map<_DailyPlayTimeField, FocusNode> _focusNodes;
  final Map<_DailyPlayTimeField, String?> _errors = {};

  @override
  void initState() {
    super.initState();
    final user = ref.read(currentUserProvider);
    for (final field in _DailyPlayTimeField.values) {
      _controllers[field]!.text = field.inputText(user);
    }
    _focusNodes = {
      for (final field in _DailyPlayTimeField.values)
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

  void _onFocusChanged(_DailyPlayTimeField field) {
    if (!_focusNodes[field]!.hasFocus) _commit(field, revertOnError: true);
  }

  void _commit(_DailyPlayTimeField field, {bool revertOnError = false}) {
    final text = _controllers[field]!.text.trim();
    if (text.isEmpty) {
      if (revertOnError) _reset(field);
      return;
    }
    final error = double.tryParse(text) == null
        ? AppLocalizations.of(context).errorValueNotNumber
        : _validate(field, text);
    if (error != null) {
      _setError(field, error);
      if (revertOnError) _reset(field);
      return;
    }
    _setError(field, null);
    final value = double.parse(text);
    switch (field) {
      case _DailyPlayTimeField.fabTime:
        ref.read(usersProvider.notifier).update(fabTime: value);
      case _DailyPlayTimeField.gabTime:
        ref.read(usersProvider.notifier).update(gabTime: value);
      case _DailyPlayTimeField.tabTime:
        ref.read(usersProvider.notifier).update(tabTime: value);
    }
  }

  String? _validate(_DailyPlayTimeField field, String text) {
    var sum = double.parse(text);
    for (final other in _DailyPlayTimeField.values) {
      if (other != field) sum += _textValue(other);
    }
    return sum > 24.0 + 1e-9 ? _timeSumError : null;
  }

  double _textValue(_DailyPlayTimeField field) =>
      double.tryParse(_controllers[field]!.text.trim()) ?? 0.0;

  void _setError(_DailyPlayTimeField field, String? error) {
    if (_errors[field] == error) return;
    setState(() => _errors[field] = error);
  }

  void _reset(_DailyPlayTimeField field) {
    _controllers[field]!.text = field.inputText(ref.read(currentUserProvider));
    setState(() => _errors.remove(field));
  }

  void _syncFromUser(UserData user, {bool force = false}) {
    var errorsChanged = false;
    for (final field in _DailyPlayTimeField.values) {
      if (!force && _focusNodes[field]!.hasFocus) continue;
      final text = field.inputText(user);
      final controller = _controllers[field]!;
      if (controller.text != text) controller.text = text;
      if (_errors[field] != null) errorsChanged = true;
    }
    if (errorsChanged) setState(() => _errors.clear());
  }

  String? _errorText(_DailyPlayTimeField field) {
    final error = _errors[field];
    if (error != null) return error;
    final sum = _DailyPlayTimeField.values.fold<double>(
      0.0,
      (total, item) => total + _textValue(item),
    );
    return sum > 24.0 + 1e-9 ? _timeSumError : null;
  }

  Widget _field(_DailyPlayTimeField field, AppLocalizations l10n) {
    return CardField(
      title: field.title(l10n),
      controller: _controllers[field]!,
      focusNode: _focusNodes[field]!,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      errorText: _errorText(field),
      onChanged: (_) => _commit(field),
      trailing: FilledButton.tonal(
        onPressed: () {
          for (final f in _DailyPlayTimeField.values) {
            _controllers[f]!.text = f == field ? '24' : '0';
          }
          for (final f in _DailyPlayTimeField.values) {
            _commit(f);
          }
          setState(() {});
        },
        child: const Text('-> 24'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(currentUserProvider, (_, next) => _syncFromUser(next));
    ref.listen(userReloadSignalProvider, (previous, next) {
      if (previous?.username != next.username ||
          previous?.dataVersion != next.dataVersion) {
        _syncFromUser(ref.read(currentUserProvider), force: true);
      }
    });
    ref.watch(
      currentUserProvider.select(
        (user) => (user.fabTime, user.gabTime, user.tabTime),
      ),
    );

    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(l10n.labelTime),
        for (final field in _DailyPlayTimeField.values) _field(field, l10n),
      ],
    );
  }
}
