import 'package:flutter/services.dart';
import 'package:grow_castle_calculator_next/core/extension/num.dart';
import 'package:grow_castle_calculator_next/l10n/app_localizations.dart';
import 'package:grow_castle_calculator_next/view/widget/card/cards.dart';
import 'package:grow_castle_calculator_next/view/widget/pill_chip/pill_chip.dart';
import 'package:material_ui/material_ui.dart';

/// 单条收入样本行
class IncomeTile extends StatelessWidget {
  const IncomeTile({
    super.key,
    required this.index,
    required this.income,
    required this.rate,
    required this.onTap,
  });

  final int index;
  final int income;
  final double rate;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CardTile(
      leading: CircleAvatar(
        radius: 12.0,
        backgroundColor: scheme.primaryContainer,
        child: Text(
          '${index + 1}',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 12.0,
            color: scheme.onPrimaryContainer,
          ),
        ),
      ),
      title: Text(
        income.format(),
        style: const TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 16.0,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Wrap(
            spacing: 2.0,
            children: [
              PillChip(text: '${rate.format(fractionDigits: 2)}%'),
              PillChip(
                text: ((rate / 100 + 1) * 456).format(fractionDigits: 2),
              ),
            ],
          ),
        ],
      ),
      onTap: onTap,
    );
  }
}

Future<void> showIncomeEditorSheet({
  required BuildContext context,
  required int? initialIncome,
  required ValueChanged<int> onSave,
  VoidCallback? onRemove,
}) async {
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    constraints: const BoxConstraints(maxWidth: 640),
    builder: (_) => _IncomeEditorSheet(
      initialIncome: initialIncome,
      onSave: onSave,
      onRemove: onRemove,
    ),
  );
}

class _IncomeEditorSheet extends StatefulWidget {
  const _IncomeEditorSheet({
    required this.initialIncome,
    required this.onSave,
    required this.onRemove,
  });

  final int? initialIncome;
  final ValueChanged<int> onSave;
  final VoidCallback? onRemove;

  @override
  State<_IncomeEditorSheet> createState() => _IncomeEditorSheetState();
}

class _IncomeEditorSheetState extends State<_IncomeEditorSheet> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initialIncome?.toString() ?? '',
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final viewInsets = MediaQuery.viewInsetsOf(context).bottom;

    void submit() {
      final gold = int.tryParse(_controller.text);
      if (gold != null) widget.onSave(gold);
      Navigator.of(context).pop();
    }

    return Padding(
      padding: EdgeInsets.only(bottom: viewInsets),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(8.0, 0.0, 8.0, 16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CardField(
                title: l10n.labelIncome,
                controller: _controller,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                helperText:
                    int.tryParse(_controller.text.trim())?.format() ?? '-',
                trailing: FilledButton.tonal(
                  onPressed: () => setState(
                    () => _controller.text = '${_controller.text}000',
                  ),
                  child: const Text('+000'),
                ),
                onChanged: (_) => setState(() {}),
                autofocus: true,
              ),
              if (widget.onRemove != null)
                CardTile(
                  title: Text(
                    l10n.actionRemove,
                    style: const TextStyle(color: Colors.red),
                  ),
                  onTap: () => showDialog<void>(
                    context: context,
                    builder: (dialogContext) => AlertDialog(
                      title: Text(l10n.actionRemove),
                      content: Text(l10n.dialogRemove),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.of(dialogContext).pop(),
                          child: Text(l10n.actionCancel),
                        ),
                        TextButton(
                          onPressed: () {
                            widget.onRemove!();
                            Navigator.of(dialogContext).pop();
                            Navigator.of(context).pop();
                          },
                          child: Text(l10n.actionRemove),
                        ),
                      ],
                    ),
                  ),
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
                      onPressed: _controller.text.trim().isEmpty
                          ? null
                          : widget.initialIncome != null &&
                                widget.initialIncome.toString() ==
                                    _controller.text
                          ? null
                          : submit,
                      child: Text(
                        widget.initialIncome == null
                            ? l10n.actionAdd
                            : l10n.actionSave,
                      ),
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
