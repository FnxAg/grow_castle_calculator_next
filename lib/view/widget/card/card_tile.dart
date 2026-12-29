import 'package:grow_castle_calculator_next/utils/ui.dart';
import 'package:grow_castle_calculator_next/view/widget/card/card_x.dart';
import 'package:material_ui/material_ui.dart';

class CardTile extends StatelessWidget {
  const CardTile({
    super.key,
    this.leading,
    this.title,
    this.subtitle,
    this.trailing,
    this.outTrailing,
    this.onTap,
    this.onLongPress,
    this.selected = false,
    this.enabled = true,
    this.dense,
    this.isThreeLine = false,
    this.titleAlignment,
    this.contentPadding,
    this.cardType = CardType.normal,
  });

  final Widget? leading;
  final Widget? title;
  final Widget? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final bool selected;
  final bool enabled;
  final bool? dense;
  final bool isThreeLine;
  final ListTileTitleAlignment? titleAlignment;
  final EdgeInsetsGeometry? contentPadding;
  final Widget? outTrailing;
  final CardType cardType;

  @override
  Widget build(BuildContext context) {
    final listTile = ListTile(
      leading: leading,
      title: title,
      subtitle: subtitle,
      trailing: trailing,
      // onTap: onTap,
      // onLongPress: onLongPress,
      selected: selected,
      enabled: enabled,
      dense: dense,
      isThreeLine: isThreeLine,
      contentPadding: contentPadding,
      titleAlignment: titleAlignment,
      style: ListTileStyle.list,
    );

    return CardX(
      cardType: cardType,
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        child: Padding(
          padding: EdgeInsets.only(
            right: outTrailing != null ? UIs.cardFieldPadding.right : 0,
          ),
          child: outTrailing == null
              ? listTile
              : Row(
                  children: [
                    Expanded(child: listTile),
                    outTrailing!,
                  ],
                ),
        ),
      ),
    );
  }
}
