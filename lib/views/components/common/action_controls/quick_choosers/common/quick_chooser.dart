import 'package:gallery/config/theme/themes.dart';
import 'package:gallery/views/components/common/fx/blurred.dart';
import 'package:gallery/views/components/common/fx/borders.dart';
import 'package:gallery/views/components/dialogs/app_dialog.dart';
import 'package:material_ui/material_ui.dart';

class const QuickChooser({
  super.key,
  required final bool blurred,
  required final Widget child,
}) extends StatelessWidget {
  static const margin = EdgeInsets.all(8);
  static const padding = EdgeInsets.symmetric(horizontal: 8);

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final Color? backgroundColor;
    if (blurred) {
      backgroundColor = Themes.overlayBackgroundColor(brightness: brightness, blurred: blurred);
    } else {
      backgroundColor = null;
    }
    const borderRadius = BorderRadius.all(GalleryDialog.cornerRadius);
    return Padding(
      padding: margin,
      child: BlurredRRect(
        enabled: blurred,
        borderRadius: borderRadius,
        child: Material(
          borderRadius: borderRadius,
          color: backgroundColor,
          child: Ink(
            decoration: BoxDecoration(
              border: GalleryBorder.border(context),
              borderRadius: borderRadius,
            ),
            child: Padding(
              padding: padding,
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}
