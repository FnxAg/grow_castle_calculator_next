import 'package:grow_castle_calculator_next/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

class ButtonWaveLimit extends StatelessWidget {
  const ButtonWaveLimit({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return IconButton(
      icon: const Icon(Icons.warning_amber_rounded, color: Colors.amber),
      onPressed: () {
        showDialog<void>(
          context: context,
          builder: (context) {
            return AlertDialog(
              title: Text(l10n.dialogWarning),
              content: Text(l10n.dialogWaveLimit),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(l10n.actionGotIt),
                ),
              ],
            );
          },
        );
      },
    );
  }
}