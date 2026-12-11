import 'package:gallery/app/models/settings/settings.dart';
import 'package:gallery/config/theme/icons.dart';
import 'package:gallery/views/components/common/basic/popup/menu_row.dart';
import 'package:gallery/views/components/common/extensions/build_context.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class MapItemTrackToggler extends StatelessWidget {
  final bool isMenuItem;
  final VoidCallback? onPressed;

  const new({
    super.key,
    this.isMenuItem = false,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = context.select<Settings, bool>((v) => v.mapShowItemTracks);
    final IconData conditionalValue;
    if (enabled) {
      conditionalValue = AIcons.routeOff;
    } else {
      conditionalValue = AIcons.route;
    }
    final icon = Icon(conditionalValue);
    final String text;
    if (enabled) {
      text = context.l10n.mapHideItemTracks;
    } else {
      text = context.l10n.mapShowItemTracks;
    }
    if (isMenuItem) {
      return MenuRow(text: text, icon: icon);
    } else {
      return IconButton(icon: icon, onPressed: onPressed, tooltip: text);
    }
  }
}
