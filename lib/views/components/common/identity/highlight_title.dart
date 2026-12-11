import 'package:gallery/app/models/settings/settings.dart';
import 'package:gallery/config/theme/colors.dart';
import 'package:gallery/config/theme/styles.dart';
import 'package:gallery/config/theme/themes.dart';
import 'package:gallery/views/components/common/basic/text/outlined.dart';
import 'package:gallery/views/components/common/extensions/theme.dart';
import 'package:gallery/views/components/common/fx/highlight_decoration.dart';
import 'package:gallery/views/pages/settings/language/locales.dart';
import 'package:model/model.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class const HighlightTitle({
  super.key,
  required final String title,
  required final KnownLocale? locale,
  final Color? color,
  final double fontSize = 18,
  final bool enabled = true,
  final bool showHighlight = true,
}) extends StatelessWidget {
  static const disabledColor = Colors.grey;

  static List<Shadow> shadows(BuildContext context) => [
    Shadow(
      color: Theme.of(context).isDark ? Colors.black : Colors.white,
      offset: const Offset(0, 1),
      blurRadius: 2,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final effectiveShowHighlight = showHighlight && context.select<Settings, bool>((v) => v.themeColorMode == GalleryThemeColorMode.polychrome);

    final FontWeight? fontWeightValue;
    if (effectiveShowHighlight) {
      fontWeightValue = .normal;
    } else {
      fontWeightValue = null;
    }
    final style = AStyles.sectionTitleStyle(locale).copyWith(
      fontSize: fontSize,
      fontWeight: fontWeightValue,
      shadows: shadows(context),
    );

    final colors = context.watch<GalleryColorsData>();
    final HighlightDecoration? decorationValue;
    if (effectiveShowHighlight) {
      final Color colorValue;
      if (enabled) {
        colorValue = color ?? colors.fromString(title);
      } else {
        colorValue = disabledColor;
      }
      decorationValue = HighlightDecoration(color: colorValue);
    } else {
      decorationValue = null;
    }
    return Align(
      alignment: .centerStart,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 2),
        decoration: decorationValue,
        margin: const EdgeInsets.symmetric(vertical: 4.0),
        child: OutlinedText(
          textSpans: [
            TextSpan(
              text: title,
              style: style,
            ),
          ],
          outlineColor: Themes.firstLayerColor(context),
          softWrap: false,
          overflow: .fade,
          maxLines: 1,
        ),
      ),
    );
  }
}
