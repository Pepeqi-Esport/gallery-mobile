import 'package:gallery/app/models/settings/settings.dart';
import 'package:gallery/config/theme/styles.dart';
import 'package:gallery/config/theme/themes.dart';
import 'package:gallery/views/components/common/basic/text/outlined.dart';
import 'package:gallery/views/components/common/extensions/theme.dart';
import 'package:material_ui/material_ui.dart';

class const LinearPercentIndicatorText({
  super.key,
  required final double percent,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final percentFormatter = settings.galleryLocale.percentNumberFormat();

    final List<Shadow>? shadowsValue;
    if (Theme.of(context).isDark) {
      shadowsValue = AStyles.embossShadows;
    } else {
      shadowsValue = null;
    }
    return OutlinedText(
      textSpans: [
        TextSpan(
          text: percentFormatter.format(percent),
          style: TextStyle(
            shadows: shadowsValue,
          ),
        ),
      ],
      outlineColor: Themes.firstLayerColor(context),
    );
  }
}
