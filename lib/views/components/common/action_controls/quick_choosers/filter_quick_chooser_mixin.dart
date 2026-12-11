import 'dart:math';

import 'package:gallery/app/models/filters/filters.dart';
import 'package:gallery/app/models/settings/modules/history.dart';
import 'package:gallery/views/components/common/identity/filter_chip.dart';
import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

mixin FilterQuickChooserMixin<T> {
  List<T> get options;

  static const int maxTotalOptionCount = HistorySettings.recentFilterHistoryMax;
  static const double _chipPadding = GalleryFilterChip.defaultPadding;
  static const bool _chipAllowGenericIcon = false;

  CollectionFilter buildFilter(BuildContext context, T option);

  Widget itemBuilder(BuildContext context, T option) {
    return GalleryFilterChip(
      filter: buildFilter(context, option),
      allowGenericIcon: _chipAllowGenericIcon,
      padding: _chipPadding,
      maxWidth: double.infinity,
    );
  }

  double computeItemHeight(BuildContext context) => GalleryFilterChip.minChipHeight;

  double? computeLargestItemWidth(BuildContext context) {
    if (options.isEmpty) return null;

    final textStyle = DefaultTextStyle.of(context).style.copyWith(
      fontSize: GalleryFilterChip.fontSize,
    );
    final textDirection = Directionality.of(context);
    final textScaler = MediaQuery.textScalerOf(context);
    final iconSize = textScaler.scale(GalleryFilterChip.iconSize);

    return options
        .map((option) {
          final filter = buildFilter(context, option);
          final icon = filter.iconBuilder(context, iconSize, allowGenericIcon: _chipAllowGenericIcon);
          final label = filter.getLabel(context);

          final paragraph = RenderParagraph(
            TextSpan(text: label, style: textStyle),
            textDirection: textDirection,
            textScaler: textScaler,
          )..layout(const BoxConstraints(), parentUsesSize: true);
          final labelWidth = paragraph.getMaxIntrinsicWidth(double.infinity);
          paragraph.dispose();

          double chipWidth = labelWidth + _chipPadding * 4;
          if (icon != null) {
            chipWidth += iconSize + _chipPadding;
          }
          return max(GalleryFilterChip.minChipWidth, chipWidth);
        })
        .reduce(max);
  }
}
