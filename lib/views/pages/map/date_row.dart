import 'package:gallery/app/models/entry/entry.dart';
import 'package:gallery/app/models/settings/settings.dart';
import 'package:gallery/config/theme/format.dart';
import 'package:gallery/config/theme/icons.dart';
import 'package:gallery/config/theme/text.dart';
import 'package:gallery/views/components/common/basic/text/icon_span.dart';
import 'package:gallery/views/pages/map/info_row.dart';
import 'package:material_ui/material_ui.dart';

class MapDateRow extends StatelessWidget {
  final GalleryEntry? entry;

  const new({
    super.key,
    required this.entry,
  });

  @override
  Widget build(BuildContext context) {
    final use24hour = MediaQuery.alwaysUse24HourFormatOf(context);

    final date = entry?.bestDate;
    final String dateText;
    if (date != null) {
      dateText = formatDateTime(date, settings.galleryLocale, use24hour);
    } else {
      dateText = AText.valueNotAvailable;
    }
    return Text.rich(
      TextSpan(
        children: [
          IconSpan(
            icon: AIcons.date,
            size: MapInfoRow.getIconSize(context),
            padding: const EdgeInsets.symmetric(horizontal: MapInfoRow.iconPadding),
          ),
          TextSpan(text: dateText),
        ],
      ),
      softWrap: false,
      overflow: .fade,
      maxLines: 1,
    );
  }
}
