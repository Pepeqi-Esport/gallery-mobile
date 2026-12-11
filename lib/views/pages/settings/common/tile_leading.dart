import 'package:gallery/config/theme/durations.dart';
import 'package:gallery/config/theme/styles.dart';
import 'package:gallery/config/theme/themes.dart';
import 'package:gallery/views/components/common/extensions/theme.dart';
import 'package:gallery/views/components/common/identity/filter_chip.dart';
import 'package:material_ui/material_ui.dart';

class const SettingsTileLeading({
  super.key,
  required final IconData icon,
  required final Color color,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final List<Shadow>? shadowsValue;
    if (Theme.of(context).isDark) {
      shadowsValue = AStyles.embossShadows;
    } else {
      shadowsValue = null;
    }
    return AnimatedContainer(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: Themes.firstLayerColor(context),
        border: Border.fromBorderSide(
          BorderSide(
            color: color,
            width: GalleryFilterChip.outlineWidth,
          ),
        ),
        shape: BoxShape.circle,
      ),
      duration: ADurations.themeColorModeAnimation,
      child: Icon(
        icon,
        size: 18,
        color: DefaultTextStyle.of(context).style.color,
        shadows: shadowsValue,
      ),
    );
  }
}
