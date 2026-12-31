import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grow_castle_calculator_next/core/extension/num.dart';
import 'package:grow_castle_calculator_next/l10n/app_localizations.dart';
import 'package:grow_castle_calculator_next/provider/userdata/user_data_provider.dart';
import 'package:grow_castle_calculator_next/provider/userdata/user_data_selectors.dart';
import 'package:grow_castle_calculator_next/view/extension/context_l10n.dart';
import 'package:grow_castle_calculator_next/view/widget/animated_widget/animated_text_switcher.dart';
import 'package:grow_castle_calculator_next/view/widget/card/cards.dart';
import 'package:material_ui/material_ui.dart';

/// 编辑面板的关闭动作
enum _FormationEditAction { remove }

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
    if (action == _FormationEditAction.remove) widget.onRemove(widget.id);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = Theme.of(context).colorScheme;
    final bool applied = ref.watch(applyFlagProvider(widget.id));
    final wave = ref.watch(currentUserWaveProvider);
    final name = ref.watch(textValueProvider(widget.id));
    final level = int.tryParse(ref.watch(numberValueProvider(widget.id))) ?? 0;
    final gold = ref.watch(unitGoldProvider(widget.id));
    final oneOverRatio = level / wave;
    final ratio = 1 / oneOverRatio;
    final totalGold = ref.watch(currentUserTotalGoldProvider);
    final share = applied && totalGold > 0 ? gold / totalGold * 100 : 0.0;

    final title = Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          name.isNotEmpty
              ? name
              : widget.id == 1
              ? l10n.unitNameCastle
              : widget.id == 2
              ? l10n.unitNameTownArcher
              : l10n.unitNameGeneric(widget.id),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.listTileTheme.titleTextStyle?.copyWith(
            decoration: applied ? null : TextDecoration.lineThrough,
            color: applied ? null : theme.disabledColor,
          ),
        ),
      ],
    );

    final subtitle = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AnimatedTextSwitcher(
          child: Text(
            level.format(),
            style: theme.listTileTheme.subtitleTextStyle?.copyWith(
              color: theme.listTileTheme.titleTextStyle?.color,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            key: ValueKey(level),
          ),
        ),
        AnimatedTextSwitcher(
          child: Text(
            context.formatCompact(gold),
            style: theme.listTileTheme.subtitleTextStyle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            key: ValueKey(level),
          ),
        ),
      ],
    );

    final trailing = Column(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Tooltip(
          message: l10n.metricInvestment,
          child: AnimatedTextSwitcher(
            child: Text(
              '${widget.id == 1 ? '${l10n.metricInvestment} ' : ''}${share.format(fractionDigits: 2)}%',
              style: theme.listTileTheme.subtitleTextStyle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              key: ValueKey(level),
            ),
          ),
        ),
        Tooltip(
          message: l10n.metricOneOverRatio,
          child: AnimatedTextSwitcher(
            child: Text(
              '${widget.id == 1 ? '${l10n.metricOneOverRatio} ' : ''}${oneOverRatio.format(fractionDigits: 3)}',
              style: theme.listTileTheme.subtitleTextStyle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              key: ValueKey(level),
            ),
          ),
        ),
        Tooltip(
          message: l10n.metricRatio,
          child: AnimatedTextSwitcher(
            child: Text(
              '${widget.id == 1 ? '${l10n.metricRatio} ' : ''}${ratio.format(fractionDigits: 2)}',
              style: theme.listTileTheme.subtitleTextStyle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              key: ValueKey(level),
            ),
          ),
        ),
      ],
    );

    return CardTile(
      title: title,
      subtitle: subtitle,
      outTrailing: trailing,
      onTap: () => _openEditSheet(),
      leading: ReorderableDragStartListener(
        index: widget.index,
        child: CircleAvatar(
          radius: 12.0,
          backgroundColor: applied
              ? scheme.primaryContainer
              : scheme.surfaceContainerHighest,
          child: Text(
            (widget.index + 1).toString(),
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11.0),
          ),
        ),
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
                trailing: FilledButton.tonal(
                  onPressed: () =>
                      numberController.text = '${numberController.text}000',
                  child: const Text('+000'),
                ),
              ),
              SwitchCardTile(
                title: Text(
                  applied ? l10n.actionApplied : l10n.actionNotApplied,
                ),
                value: applied,
                onChanged: (value) =>
                    ref.read(usersProvider.notifier).setApplyFlag(id, value),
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
                      Navigator.of(context).pop(_FormationEditAction.remove);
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
