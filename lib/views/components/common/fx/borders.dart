import 'package:gallery/views/components/common/extensions/theme.dart';
import 'package:material_ui/material_ui.dart';

class GalleryBorder {
  static Color _borderColor(BuildContext context) {
    if (Theme.of(context).isDark) {
      return Colors.white30;
    } else {
      return Colors.black26;
    }
  }

  // 1 device pixel for straight lines is fine
  static double straightBorderWidth(BuildContext context) => 1 / MediaQuery.devicePixelRatioOf(context);

  // 1 device pixel for curves is too thin
  static double curvedBorderWidth(BuildContext context) {
    if (MediaQuery.devicePixelRatioOf(context) > 2) {
      return 0.5;
    } else {
      return 1.0;
    }
  }

  static BorderSide straightSide(BuildContext context, {double? width}) => BorderSide(
    color: _borderColor(context),
    width: width ?? straightBorderWidth(context),
  );

  static BorderSide curvedSide(BuildContext context, {double? width}) => BorderSide(
    color: _borderColor(context),
    width: width ?? curvedBorderWidth(context),
  );

  static Border border(BuildContext context, {double? width}) => Border.fromBorderSide(curvedSide(context, width: width));
}
