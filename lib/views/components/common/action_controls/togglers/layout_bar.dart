import 'package:gallery/app/models/settings/settings.dart';
import 'package:gallery/config/theme/icons.dart';
import 'package:gallery/views/components/common/basic/popup/menu_row.dart';
import 'package:gallery/views/components/common/extensions/build_context.dart';
import 'package:gallery/views/components/common/identity/buttons/captioned_button.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class const LayoutBarToggler({
  super.key,
  final bool isMenuItem = false,
  final FocusNode? focusNode,
  final VoidCallback? onPressed,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final enabled = context.select<Settings, bool>((v) => v.showCollectionLayoutBar);
    final IconData conditionalValue;
    if (enabled) {
      conditionalValue = AIcons.hideLayoutBar;
    } else {
      conditionalValue = AIcons.showLayoutBar;
    }
    final icon = Icon(conditionalValue);
    final String text;
    if (enabled) {
      text = context.l10n.collectionActionHideLayoutBar;
    } else {
      text = context.l10n.collectionActionShowLayoutBar;
    }
    if (isMenuItem) {
      return MenuRow(text: text, icon: icon);
    } else {
      return IconButton(icon: icon, onPressed: onPressed, focusNode: focusNode, tooltip: text);
    }
  }
}

class const LayoutBarTogglerCaption({
  super.key,
  required final bool enabled,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final enabled = context.select<Settings, bool>((v) => v.showCollectionLayoutBar);
    final String textValue;
    if (enabled) {
      textValue = context.l10n.collectionActionHideLayoutBar;
    } else {
      textValue = context.l10n.collectionActionShowLayoutBar;
    }
    return CaptionedButtonText(
      text: textValue,
      enabled: enabled,
    );
  }
}
