import 'package:flutter/services.dart';
import 'package:grow_castle_calculator_next/core/calc/gold_income.dart';
import 'package:grow_castle_calculator_next/l10n/app_localizations.dart';
import 'package:grow_castle_calculator_next/provider/userdata/user_data_provider.dart';
import 'package:grow_castle_calculator_next/provider/userdata/user_data_selectors.dart';
import 'package:grow_castle_calculator_next/utils/ui.dart';
import 'package:grow_castle_calculator_next/view/page/feature_build_calc/widget/formation_listtile.dart';
import 'package:grow_castle_calculator_next/view/extension/context_l10n.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grow_castle_calculator_next/view/page/public/widget/button_wave_limit.dart';
import 'package:grow_castle_calculator_next/view/widget/card/cards.dart';
import 'package:grow_castle_calculator_next/view/widget/notice/top_notice.dart';
import 'package:grow_castle_calculator_next/view/widget/pill_chip/pill_chip.dart';
import 'package:material_ui/material_ui.dart';
import 'package:measure_size/measure_size.dart';

/// 阵容经济计算页
class BuildCalcPage extends ConsumerStatefulWidget {
  const BuildCalcPage({super.key});

  @override
  ConsumerState<BuildCalcPage> createState() => _FormationCalcPageState();
}

class _FormationCalcPageState extends ConsumerState<BuildCalcPage> {
  final Map<int, FocusNode> _numberFocusNodes = {};
  final Map<int, FocusNode> _textFocusNodes = {};
  final Map<int, TextEditingController> _numberControllers = {};
  final Map<int, TextEditingController> _textControllers = {};
  double _paddingTop = 0.0;

  FocusNode _focusNodeFor(int id, Map<int, FocusNode> cache) {
    return cache.putIfAbsent(id, () => FocusNode());
  }

  TextEditingController _numberControllerFor(int id) {
    return _numberControllers.putIfAbsent(id, () {
      final c = TextEditingController(
        text: ref.read(currentUserProvider).numberValues[id] ?? '',
      );
      c.addListener(() => ref.read(usersProvider.notifier).setNumberValue(id, c.text));
      return c;
    });
  }

  TextEditingController _textControllerFor(int id) {
    return _textControllers.putIfAbsent(id, () {
      final c = TextEditingController(
        text: ref.read(currentUserProvider).textValues[id] ?? '',
      );
      c.addListener(() => ref.read(usersProvider.notifier).setTextValue(id, c.text));
      return c;
    });
  }

  @override
  void initState() {
    super.initState();
    ref.listenManual(userReloadSignalProvider, (_, _) {
      if (!mounted) return;
      reloadForCurrentUser();
    });
  }

  @override
  void dispose() {
    _discardCardCaches();
    super.dispose();
  }

  /// 丢弃按卡片 id 缓存的控制器与焦点
  void _discardCardCaches() {
    for (final node in _numberFocusNodes.values) {
      node.dispose();
    }
    for (final node in _textFocusNodes.values) {
      node.dispose();
    }
    for (final c in _numberControllers.values) {
      c.dispose();
    }
    for (final c in _textControllers.values) {
      c.dispose();
    }
    _numberFocusNodes.clear();
    _textFocusNodes.clear();
    _numberControllers.clear();
    _textControllers.clear();
  }

  void _removeCard(int id) {
    _numberFocusNodes.remove(id)?.dispose();
    _textFocusNodes.remove(id)?.dispose();
    _numberControllers.remove(id)?.dispose();
    _textControllers.remove(id)?.dispose();
    ref.read(usersProvider.notifier).removeCard(id);
  }

  Future<void> _addCard() async {
    FocusManager.instance.primaryFocus?.unfocus();
    final draft = await showModalBottomSheet<_NewCardDraft>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      constraints: const BoxConstraints(maxWidth: 640),
      builder: (context) => const _NewCardSheet(),
    );
    if (!mounted || draft == null) return;
    ref
        .read(usersProvider.notifier)
        .addNewCard(
          textValue: draft.name,
          numberValue: draft.level,
          applyFlag: draft.applied,
        );
  }

  /// 切换用户：先丢弃上一个用户的输入缓存，重建后按新用户取值
  void reloadForCurrentUser() {
    _discardCardCaches();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cardIds = ref.watch(currentUserCardIdsProvider);
    final userWave = ref.watch(currentUserWaveProvider);

    final List<Widget> appBarActions = <Widget>[
      if (userWave < 100000) const ButtonWaveLimit(),
      IconButton(
        icon: const Icon(Icons.add),
        tooltip: l10n.tooltipAddEntry,
        onPressed: _addCard,
      ),
    ];

    final Widget formationContent = cardIds.isEmpty
        ? Center(
            child: Text(
              l10n.emptyFormationHint,
              style: const TextStyle(color: Colors.grey),
            ),
          )
        : ReorderableListView.builder(
            key: const PageStorageKey('formation_card_list'),
            itemCount: cardIds.length,
            padding: EdgeInsets.only(
              top: _paddingTop,
              bottom: 24.0,
              left: UIs.padding.left,
              right: UIs.padding.right,
            ),
            proxyDecorator: (child, index, animation) {
              return AnimatedBuilder(
                animation: animation,
                builder: (context, child) {
                  final double elevation = 4.0 * animation.value;
                  return Material(
                    elevation: elevation,
                    shadowColor: Colors.black26,
                    borderRadius: BorderRadius.circular(8.0),
                    child: IgnorePointer(child: child),
                  );
                },
                child: child,
              );
            },
            onReorderItem: (oldIndex, newIndex) {
              FocusManager.instance.primaryFocus?.unfocus();
              ref.read(usersProvider.notifier).reorderCard(oldIndex, newIndex);
            },
            itemBuilder: (context, index) {
              final id = cardIds[index];
              return FormationCardTile(
                key: ValueKey(id),
                id: id,
                index: index,
                textController: _textControllerFor(id),
                numberController: _numberControllerFor(id),
                textFocusNode: _focusNodeFor(id, _textFocusNodes),
                numberFocusNode: _focusNodeFor(id, _numberFocusNodes),
                onRemove: _removeCard,
              );
            },
            buildDefaultDragHandles: false,
            scrollDirection: .vertical,
          );

    final totalGold = ref.watch(currentUserTotalGoldProvider);
    final rTotalGold = ref.watch(currentUserRTotalGoldProvider);
    final gp = ref.watch(currentUserGpProvider);
    final gpCn = ref.watch(currentUserGpCnProvider);
    final username = ref.watch(currentUsernameProvider);
    final wave = ref.watch(currentUserWaveProvider);
    final tgStr = context.formatCompact(totalGold);
    final rtgStr = context.formatCompact(rTotalGold);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.tabBuild), actions: appBarActions),
      body: SafeArea(
        top: false,
        child: Stack(
          children: [
            Positioned.fill(child: formationContent),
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
                        Tooltip(
                          message: l10n.totalGold,
                          child: PillChip(
                            text: context.formatCompact(totalGold),
                          ),
                        ),
                        Tooltip(
                          message: l10n.gp,
                          child: PillChip(text: gp.toStringAsFixed(3)),
                        ),
                        Tooltip(
                          message: l10n.gpCN,
                          child: PillChip(text: gpCn.toStringAsFixed(3)),
                        ),
                      ],
                    ),
                    onTap: () => showTopNotice(
                      context,
                      duration: const Duration(seconds: 7),
                      content: Column(
                        children: [
                          SummaryRow(
                            title: Text(l10n.totalGold, overflow: TextOverflow.ellipsis),
                            trailing: SummaryRow.text('$tgStr ($rtgStr)'),
                          ),
                          SummaryRow(
                            title: Text(l10n.gp, overflow: TextOverflow.ellipsis),
                            trailing: SummaryRow.text(
                              '${gp.toStringAsFixed(3)} (${calcGp(wave: wave, gold: rTotalGold).toStringAsFixed(3)})',
                            ),
                          ),
                          SummaryRow(
                            title: Text(l10n.gpCN, overflow: TextOverflow.ellipsis),
                            trailing: SummaryRow.text(
                              '${gpCn.toStringAsFixed(3)} (${calcGpCN(wave: wave, gold: rTotalGold).toStringAsFixed(3)})',
                            ),
                          ),
                        ],
                      ),
                      noticeType: NoticeType.content,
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

class _NewCardDraft {
  const _NewCardDraft({
    required this.name,
    required this.level,
    required this.applied,
  });

  final String name;
  final String level;
  final bool applied;
}

class _NewCardSheet extends StatefulWidget {
  const _NewCardSheet();

  @override
  State<_NewCardSheet> createState() => _NewCardSheetState();
}

class _NewCardSheetState extends State<_NewCardSheet> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _levelController = TextEditingController();
  final FocusNode _nameFocusNode = FocusNode();
  final FocusNode _levelFocusNode = FocusNode();
  bool _applied = true;

  @override
  void dispose() {
    _nameController.dispose();
    _levelController.dispose();
    _nameFocusNode.dispose();
    _levelFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final viewInsets = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.only(bottom: viewInsets),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(8.0, 0.0, 8.0, 16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CardField(
                title: l10n.nameLabelGeneric,
                controller: _nameController,
                focusNode: _nameFocusNode,
                keyboardType: TextInputType.text,
              ),
              CardField(
                title: l10n.labelLevel,
                controller: _levelController,
                focusNode: _levelFocusNode,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                trailing: FilledButton.tonal(
                  onPressed: () =>
                      _levelController.text = '${_levelController.text}000',
                  child: const Text('+000'),
                ),
              ),
              SwitchCardTile(
                title: Text(
                  _applied ? l10n.actionApplied : l10n.actionNotApplied,
                ),
                value: _applied,
                onChanged: (value) => setState(() => _applied = value),
              ),
              Padding(
                padding: const EdgeInsets.only(top: 8.0, left: 8.0, right: 8.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: Text(l10n.actionCancel),
                    ),
                    const SizedBox(width: 8.0),
                    FilledButton(
                      onPressed: () => Navigator.of(context).pop(
                        _NewCardDraft(
                          name: _nameController.text,
                          level: _levelController.text,
                          applied: _applied,
                        ),
                      ),
                      child: Text(l10n.actionSave),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
