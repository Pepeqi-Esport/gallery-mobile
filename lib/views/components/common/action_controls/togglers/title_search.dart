import 'package:gallery/app/models/query.dart';
import 'package:gallery/config/theme/icons.dart';
import 'package:gallery/views/components/common/basic/popup/menu_row.dart';
import 'package:gallery/views/components/common/extensions/build_context.dart';
import 'package:gallery/views/components/common/identity/buttons/captioned_button.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class const TitleSearchToggler({
  super.key,
  required final bool queryEnabled,
  final bool isMenuItem = false,
  final FocusNode? focusNode,
  final VoidCallback? onPressed,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final IconData conditionalValue;
    if (queryEnabled) {
      conditionalValue = AIcons.hideTitleFilter;
    } else {
      conditionalValue = AIcons.showTitleFilter;
    }
    final icon = Icon(conditionalValue);
    final String text;
    if (queryEnabled) {
      text = context.l10n.collectionActionHideTitleSearch;
    } else {
      text = context.l10n.collectionActionShowTitleSearch;
    }
    if (isMenuItem) {
      return MenuRow(text: text, icon: icon);
    } else {
      return IconButton(icon: icon, onPressed: onPressed, focusNode: focusNode, tooltip: text);
    }
  }
}

class const TitleSearchTogglerCaption({
  super.key,
  required final bool enabled,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    // `Query` may not be available during hero
    return Selector<Query?, bool>(
      selector: (context, query) => query?.enabled ?? false,
      builder: (context, queryEnabled, child) {
        final String textValue;
        if (queryEnabled) {
          textValue = context.l10n.collectionActionHideTitleSearch;
        } else {
          textValue = context.l10n.collectionActionShowTitleSearch;
        }
        return CaptionedButtonText(
          text: textValue,
          enabled: enabled,
        );
      },
    );
  }
}
