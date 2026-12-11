import 'package:gallery/app/models/entry/entry.dart';
import 'package:gallery/app/models/entry/extensions/location.dart';
import 'package:gallery/app/models/settings/enums/coordinate_format.dart';
import 'package:gallery/app/models/settings/settings.dart';
import 'package:gallery/config/theme/format.dart';
import 'package:gallery/config/theme/icons.dart';
import 'package:gallery/config/theme/text.dart';
import 'package:gallery/app/utils/file_utils.dart';
import 'package:gallery/views/pages/collection/grid/list_details_theme.dart';
import 'package:gallery/views/components/common/basic/text/icon_span.dart';
import 'package:gallery/views/components/common/extensions/build_context.dart';
import 'package:gallery/views/components/common/fx/borders.dart';
import 'package:utils/utils.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class const EntryListDetails({
  super.key,
  required final GalleryEntry entry,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final detailsTheme = context.watch<EntryListDetailsThemeData>();

    final TextOverflow overflowValue;
    if (detailsTheme.titleMaxLines == 1) {
      overflowValue = .fade;
    } else {
      overflowValue = .ellipsis;
    }
    return Container(
      padding: EntryListDetailsTheme.contentPadding,
      foregroundDecoration: BoxDecoration(
        border: Border(top: GalleryBorder.straightSide(context)),
      ),
      margin: EntryListDetailsTheme.contentMargin,
      child: IconTheme.merge(
        data: detailsTheme.iconTheme,
        child: Column(
          mainAxisSize: .min,
          crossAxisAlignment: .start,
          children: [
            Text(
              entry.bestTitle ?? context.l10n.viewerInfoUnknown,
              style: detailsTheme.titleStyle,
              softWrap: false,
              overflow: overflowValue,
              maxLines: detailsTheme.titleMaxLines,
            ),
            const SizedBox(height: EntryListDetailsTheme.titleDetailPadding),
            if (detailsTheme.showDate) _buildDateRow(context, detailsTheme.captionStyle),
            if (detailsTheme.showLocation && entry.hasGps) _buildLocationRow(context, detailsTheme.captionStyle),
          ],
        ),
      ),
    );
  }

  Widget _buildRow(List<InlineSpan> spans, TextStyle style) {
    return Text.rich(
      TextSpan(
        children: spans,
      ),
      style: style,
      softWrap: false,
      overflow: .fade,
    );
  }

  WidgetSpan _buildIconSpan(IconData icon, {EdgeInsetsDirectional padding = EdgeInsetsDirectional.zero}) {
    return IconSpan(
      icon: icon,
      padding: const EdgeInsetsDirectional.only(end: 8, bottom: 1) + padding,
    );
  }

  Widget _buildDateRow(BuildContext context, TextStyle style) {
    final locale = settings.galleryLocale;
    final use24hour = MediaQuery.alwaysUse24HourFormatOf(context);
    final date = entry.bestDate;
    final String dateText;
    if (date != null) {
      dateText = formatDateTime(date, locale, use24hour);
    } else {
      dateText = AText.valueNotAvailable;
    }

    final size = entry.stackedEntries?.map((v) => v.sizeBytes).sum ?? entry.sizeBytes;
    final String sizeText;
    if (size != null) {
      sizeText = formatFileSize(locale, size);
    } else {
      sizeText = AText.valueNotAvailable;
    }

    return Wrap(
      spacing: 8,
      children: [
        _buildRow(
          [_buildIconSpan(AIcons.date), TextSpan(text: dateText)],
          style,
        ),
        _buildRow(
          [_buildIconSpan(AIcons.size), TextSpan(text: sizeText)],
          style,
        ),
      ],
    );
  }

  Widget _buildLocationRow(BuildContext context, TextStyle style) {
    final String location;
    if (entry.hasAddress) {
      location = entry.shortAddress;
    } else {
      location = settings.coordinateFormat.format(context, entry.latLng!);
    }

    return _buildRow(
      [_buildIconSpan(AIcons.location), TextSpan(text: location)],
      style,
    );
  }
}
