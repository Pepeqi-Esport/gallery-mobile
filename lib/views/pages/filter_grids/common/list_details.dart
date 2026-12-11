import 'package:gallery/app/models/entry/entry.dart';
import 'package:gallery/app/models/filters/container/dynamic_album.dart';
import 'package:gallery/app/models/filters/container/group_base.dart';
import 'package:gallery/app/models/filters/covered/stored_album.dart';
import 'package:gallery/app/models/filters/filters.dart';
import 'package:gallery/app/models/settings/settings.dart';
import 'package:gallery/app/models/source/collection_source.dart';
import 'package:gallery/config/theme/format.dart';
import 'package:gallery/config/theme/icons.dart';
import 'package:gallery/config/theme/text.dart';
import 'package:gallery/app/utils/android_file_utils.dart';
import 'package:gallery/app/utils/file_utils.dart';
import 'package:gallery/views/components/common/basic/text/fading_line.dart';
import 'package:gallery/views/components/common/extensions/build_context.dart';
import 'package:gallery/views/components/common/fx/borders.dart';
import 'package:gallery/views/pages/filter_grids/common/list_details_theme.dart';
import 'package:collection/collection.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class const FilterListDetails<T extends CollectionFilter>({
  super.key,
  required final FilterGridItem<T> gridItem,
  required final bool pinned,
  required final bool locked,
}) extends StatelessWidget {
  T get filter => gridItem.filter;

  GalleryEntry? get entry => gridItem.entry;

  @override
  Widget build(BuildContext context) {
    final detailsTheme = context.watch<FilterListDetailsThemeData>();

    final leading = filter.iconBuilder(context, detailsTheme.titleIconSize, allowGenericIcon: false);
    final hasTitleLeading = leading != null;

    final TextOverflow overflowValue;
    if (detailsTheme.titleMaxLines == 1) {
      overflowValue = .fade;
    } else {
      overflowValue = .ellipsis;
    }
    return Container(
      padding: FilterListDetailsTheme.contentPadding,
      foregroundDecoration: BoxDecoration(
        border: Border(top: GalleryBorder.straightSide(context)),
      ),
      margin: FilterListDetailsTheme.contentMargin,
      child: Column(
        mainAxisSize: .min,
        crossAxisAlignment: .start,
        children: [
          Text.rich(
            TextSpan(
              children: [
                if (hasTitleLeading)
                  WidgetSpan(
                    alignment: .middle,
                    child: Padding(
                      padding: const EdgeInsetsDirectional.only(end: FilterListDetailsTheme.titleIconPadding),
                      child: IconTheme(
                        data: IconThemeData(color: detailsTheme.titleStyle.color),
                        child: leading,
                      ),
                    ),
                  ),
                TextSpan(
                  text: filter.getLabel(context),
                  style: detailsTheme.titleStyle,
                ),
              ],
            ),
            softWrap: false,
            overflow: overflowValue,
            maxLines: detailsTheme.titleMaxLines,
            // `textScaler` is applied to font size and icon size at the theme level,
            // otherwise the leading icon will be low-res scaled up/down
            textScaler: TextScaler.noScaling,
          ),
          if (!locked) ...[
            const SizedBox(height: FilterListDetailsTheme.titleDetailPadding),
            if (detailsTheme.showDate) _buildDateRow(context, detailsTheme, hasTitleLeading),
            if (detailsTheme.showCount) _buildCountRow(context, detailsTheme, hasTitleLeading),
          ],
        ],
      ),
    );
  }

  Widget _buildDateRow(BuildContext context, FilterListDetailsThemeData detailsTheme, bool hasTitleLeading) {
    final use24hour = MediaQuery.alwaysUse24HourFormatOf(context);
    final date = entry?.bestDate;
    final String dateText;
    if (date != null) {
      dateText = formatDateTime(date, settings.galleryLocale, use24hour);
    } else {
      dateText = AText.valueNotAvailable;
    }

    Widget leading = const Icon(AIcons.date);
    if (hasTitleLeading) {
      leading = ConstrainedBox(
        constraints: BoxConstraints(minWidth: detailsTheme.titleIconSize),
        child: leading,
      );
    }
    return IconTheme.merge(
      data: detailsTheme.captionIconTheme,
      child: Row(
        children: [
          leading,
          const SizedBox(width: 8),
          Expanded(
            child: FadingLine(
              dateText,
              style: detailsTheme.captionStyle,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCountRow(BuildContext context, FilterListDetailsThemeData detailsTheme, bool hasTitleLeading) {
    final _filter = filter;
    final removableStorage = _filter is StoredAlbumFilter && androidFileUtils.isOnRemovableStorage(_filter.album);

    List<Widget> leadingIcons = [
      if (pinned) const Icon(AIcons.pin),
      if (removableStorage) const Icon(AIcons.storageCard),
      if (_filter is DynamicAlbumFilter) const Icon(AIcons.dynamicAlbum),
      if (_filter is GroupBaseFilter) const Icon(AIcons.group),
    ];

    Widget? leading;
    if (leadingIcons.isNotEmpty) {
      leading = Row(
        children: leadingIcons
            .mapIndexed(
              (i, child) {
                if (i > 0) {
                  return Padding(padding: const EdgeInsetsDirectional.only(start: 8), child: child);
                } else {
                  return child;
                }
              },
            )
            .toList(),
      );
    }

    final double minWidthValue;
    if (hasTitleLeading) {
      minWidthValue = detailsTheme.titleIconSize;
    } else {
      minWidthValue = detailsTheme.captionIconTheme.size!;
    }
    leading = ConstrainedBox(
      constraints: BoxConstraints(minWidth: minWidthValue),
      child: Center(child: leading ?? const SizedBox()),
    );

    final source = context.read<CollectionSource>();

    return IconTheme.merge(
      data: detailsTheme.captionIconTheme,
      child: Row(
        children: [
          leading,
          const SizedBox(width: 8),
          FadingLine(
            '${context.l10n.itemCount(source.count(filter))}${AText.separator}${formatFileSize(settings.galleryLocale, source.size(filter))}',
            style: detailsTheme.captionStyle,
          ),
        ],
      ),
    );
  }
}
