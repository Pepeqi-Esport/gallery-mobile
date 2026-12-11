import 'package:gallery/app/models/entry/entry.dart';
import 'package:gallery/app/models/entry/extensions/props.dart';
import 'package:gallery/app/models/settings/settings.dart';
import 'package:gallery/config/theme/format.dart';
import 'package:gallery/config/theme/icons.dart';
import 'package:gallery/config/theme/text.dart';
import 'package:gallery/views/pages/viewer/multipage/controller.dart';
import 'package:gallery/views/pages/viewer/overlay/top/details/details.dart';
import 'package:material_ui/material_ui.dart';

class const OverlayDateRow({
  super.key,
  required final GalleryEntry entry,
  required final MultiPageController? multiPageController,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final locale = settings.galleryLocale;
    final use24hour = MediaQuery.alwaysUse24HourFormatOf(context);

    final date = entry.bestDate;
    final String dateText;
    if (date != null) {
      dateText = formatDateTime(date, locale, use24hour);
    } else {
      dateText = AText.valueNotAvailable;
    }
    final String resolutionText;
    if (entry.isSvg) {
      resolutionText = entry.aspectRatioText;
    } else {
      resolutionText = entry.getResolutionText(locale);
    }

    return Row(
      children: [
        Icon(
          AIcons.date,
          size: ViewerDetailOverlayContent.iconSize,
          shadows: ViewerDetailOverlayContent.shadows(context),
        ),
        const SizedBox(width: ViewerDetailOverlayContent.iconPadding),
        Expanded(flex: 3, child: Text(dateText)),
        Expanded(flex: 2, child: Text(resolutionText)),
      ],
    );
  }
}
