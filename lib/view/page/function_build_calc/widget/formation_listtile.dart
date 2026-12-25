import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grow_castle_calculator_next/core/extension/num.dart';
import 'package:grow_castle_calculator_next/l10n/app_localizations.dart';
import 'package:grow_castle_calculator_next/provider/userdata/user_data_provider.dart';
import 'package:grow_castle_calculator_next/provider/userdata/user_data_selectors.dart';
import 'package:grow_castle_calculator_next/view/extension/context_l10n.dart';
import 'package:grow_castle_calculator_next/view/widget/card/cards.dart';
import 'package:grow_castle_calculator_next/view/widget/pill_chip/pill_chip.dart';
import 'package:material_ui/material_ui.dart';

/// 编辑面板的关闭动作
enum _FormationEditAction { delete }

/// 阵容页卡片行：点击打开编辑面板
class FormationCardTile extends ConsumerStatefulWidget {
  const FormationCardTile({
    super.key,
    required this.id,
    required this.index,
    required this.textController,
    required this.numberController,
    required this.textFocusNode,
    required this.numberFocusNode,
    required this.onRemove,
  });

  final int id;
  final int index;
  final TextEditingController textController;
  final TextEditingController numberController;
  final FocusNode textFocusNode;
  final FocusNode numberFocusNode;

  /// 删除回调
  final ValueChanged<int> onRemove;

  @override
  ConsumerState<FormationCardTile> createState() => _FormationCardTileState();
}

class _FormationCardTileState extends ConsumerState<FormationCardTile> {
  Future<void> _openEditSheet() async {
    FocusManager.instance.primaryFocus?.unfocus();
    final action = await showModalBottomSheet<_FormationEditAction>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      constraints: const BoxConstraints(maxWidth: 640),
      builder: (context) => _FormationEditSheet(
        id: widget.id,
        textController: widget.textController,
        numberController: widget.numberController,
        textFocusNode: widget.textFocusNode,
        numberFocusNode: widget.numberFocusNode,
      ),
    );
    if (!mounted) return;
    if (action == _FormationEditAction.delete) widget.onRemove(widget.id);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final bool applied = ref.watch(applyFlagProvider(widget.id));
    return CardTile(
      // 显式拖拽句柄，避免在 TextField 区域长按触发重排
      leading: Listener(
        onPointerDown: (_) {
          // 拖拽时条目会暂时移入 Overlay，先释放输入框焦点避免 Debug
          // 模式下 EditableText 的焦点与 RenderObject 状态不一致。
          FocusManager.instance.primaryFocus?.unfocus();
        },
        child: ReorderableDragStartListener(
          index: widget.index,
          child: CircleAvatar(
            radius: 12.0,
            backgroundColor: applied
                ? scheme.primaryContainer
                : scheme.surfaceContainerHighest,
            child: Text(
              (widget.index + 1).toString(),
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 11.0,
              ),
            ),
          ),
        ),
      ),
      title: _summaryView(applied),
      onTap: _openEditSheet,
    );
  }

  Widget _summaryView(bool applied) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final name = ref.watch(textValueProvider(widget.id));
    final level = int.tryParse(ref.watch(numberValueProvider(widget.id))) ?? 0;
    final gold = ref.watch(unitGoldProvider(widget.id));
    final totalGold = ref.watch(currentUserTotalGoldProvider);
    final wave = ref.watch(currentUserWaveProvider);
    final share = applied && totalGold > 0 ? gold / totalGold * 100 : 0.0;
    final oneOverRatio = level / wave;
    final ratio = 1 / oneOverRatio;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  name.isNotEmpty
                      ? name
                      : widget.id == 1
                      ? l10n.unitNameCastle
                      : widget.id == 2
                      ? l10n.unitNameTownArcher
                      : l10n.unitNameGeneric(widget.id),
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    decoration: applied ? null : TextDecoration.lineThrough,
                    color: applied ? null : theme.disabledColor,
                  ),
                ),
              ),
              const SizedBox(width: 8.0),
              Wrap(
                spacing: 2.0,
                children: [
                  PillChip(
                    text: 'Lv. ${level.format()}',
                    backgroundColor: applied ? null : theme.disabledColor,
                  ),
                  PillChip(
                    text: gold.formatCompact(
                      english: context.isCompactUnitEnglish,
                      traditional: context.isTraditionalChineseLocale,
                      englishStyle: context.compactEnglishStyle,
                    ),
                    backgroundColor: applied ? null : theme.disabledColor,
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 2.0),
          Wrap(
            spacing: 2.0,
            runSpacing: 1.0,
            children: [
              Tooltip(
                message: l10n.metricShare,
                child: PillChip(
                  text: '${share.format(fractionDigits: 2)}%',
                  backgroundColor: applied ? null : theme.disabledColor,
                ),
              ),
              Tooltip(
                message: l10n.metricOneOverRatio,
                child: PillChip(
                  text: oneOverRatio.format(fractionDigits: 3),
                  backgroundColor: applied ? Colors.green : theme.disabledColor,
                ),
              ),
              Tooltip(
                message: l10n.metricRatio,
                child: PillChip(
                  text: ratio.format(fractionDigits: 2),
                  backgroundColor: applied
                      ? Colors.orange
                      : theme.disabledColor,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// 单位编辑底部面板
class _FormationEditSheet extends ConsumerWidget {
  const _FormationEditSheet({
    required this.id,
    required this.textController,
    required this.numberController,
    required this.textFocusNode,
    required this.numberFocusNode,
  });

  final int id;
  final TextEditingController textController;
  final TextEditingController numberController;
  final FocusNode textFocusNode;
  final FocusNode numberFocusNode;

  String _nameLabel(AppLocalizations l10n) => id == 1
      ? l10n.nameLabelCastle
      : id == 2
      ? l10n.nameLabelTownArcher
      : l10n.nameLabelGeneric;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final bool applied = ref.watch(applyFlagProvider(id));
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
                title: _nameLabel(l10n),
                controller: textController,
                focusNode: textFocusNode,
                keyboardType: TextInputType.text,
              ),
              CardField(
                title: l10n.labelLevel,
                controller: numberController,
                focusNode: numberFocusNode,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                trailing: TextButton(
                  onPressed: () => numberController.text = '${numberController.text}000',
                  child: const Text('+000'),
                ),
              ),
              SwitchCardTile(
                title: Text(applied ? l10n.actionApplied : l10n.actionNotApplied),
                value: applied,
                onChanged: (value) => ref
                    .read(usersProvider.notifier)
                    .setApplyFlag(id, value),
              ),
              if (id != 1 && id != 2)
                CardTile(
                  title: Text(
                    l10n.actionDelete,
                    style: const TextStyle(color: Colors.red),
                  ),
                  onTap: () async {
                    final confirmed = await showDialog<bool>(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: Text(l10n.actionDelete),
                        content: Text(l10n.dialogDelete),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.of(context).pop(false),
                            child: Text(l10n.actionCancel),
                          ),
                          TextButton(
                            onPressed: () => Navigator.of(context).pop(true),
                            child: Text(l10n.actionDelete),
                          ),
                        ],
                      ),
                    );
                    if (confirmed == true && context.mounted) {
                      Navigator.of(context).pop(_FormationEditAction.delete);
                    }
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }
}
