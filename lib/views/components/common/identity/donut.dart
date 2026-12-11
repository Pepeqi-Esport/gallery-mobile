import 'dart:math';

import 'package:gallery/app/models/settings/settings.dart';
import 'package:gallery/config/theme/colors.dart';
import 'package:gallery/config/theme/icons.dart';
import 'package:gallery/config/theme/themes.dart';
import 'package:gallery/views/components/common/basic/text/fading_line.dart';
import 'package:collection/collection.dart';
import 'package:community_charts_flutter/community_charts_flutter.dart' as charts;
import 'package:equatable/equatable.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

typedef DatumKeyFormatter = String Function(GalleryDonutDatum d);
typedef DatumValueFormatter = String Function(int d);
typedef DatumColorizer = Color Function(BuildContext context, GalleryDonutDatum d);
typedef DatumCallback = void Function(GalleryDonutDatum d);

class const GalleryDonut({
  super.key,
  required final Widget title,
  required final Map<String, int> byTypes,
  required final Duration animationDuration,
  required final DatumKeyFormatter formatKey,
  required final DatumValueFormatter formatValue,
  required final DatumColorizer colorize,
  final DatumCallback? onTap,
}) extends StatefulWidget {
  @override
  State<GalleryDonut> createState() => _GalleryDonutState();
}

class _GalleryDonutState extends State<GalleryDonut> with AutomaticKeepAliveClientMixin {
  Map<String, int> get byTypes => widget.byTypes;

  DatumKeyFormatter get formatKey => widget.formatKey;

  DatumValueFormatter get formatValue => widget.formatValue;

  DatumColorizer get colorize => widget.colorize;

  static const galleryDonutMinWidth = 124.0;

  @override
  Widget build(BuildContext context) {
    super.build(context);

    if (byTypes.isEmpty) return const SizedBox();

    final sum = byTypes.values.sum;

    final seriesData = byTypes.entries.map((kv) {
      final type = kv.key;
      return GalleryDonutDatum(
        key: type,
        value: kv.value,
      );
    }).toList();
    seriesData.sort((d1, d2) {
      final c = d2.value.compareTo(d1.value);
      if (c != 0) {
        return c;
      } else {
        return compareAsciiUpperCase(formatKey(d1), formatKey(d2));
      }
    });

    return GalleryColorsProvider(
      allowMonochrome: false,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final series = [
            charts.Series<GalleryDonutDatum, String>(
              id: 'type',
              colorFn: (d, i) => charts.ColorUtil.fromDartColor(colorize(context, d)),
              domainFn: (d, i) => formatKey(d),
              measureFn: (d, i) => d.value,
              data: seriesData,
              labelAccessorFn: (d, _) => '${formatKey(d)}: ${d.value}',
            ),
          ];

          final textScaler = MediaQuery.textScalerOf(context);
          final minWidth = textScaler.scale(galleryDonutMinWidth);
          final availableWidth = constraints.maxWidth;
          final int conditionalValue;
          if (availableWidth > 4 * minWidth) {
            conditionalValue = 4;
          } else {
            final int conditionalValue2;
            if (availableWidth > 2 * minWidth) {
              conditionalValue2 = 2;
            } else {
              conditionalValue2 = 1;
            }
            conditionalValue = (conditionalValue2);
          }
          final dim = max(minWidth, availableWidth / (conditionalValue));

          final donut = SizedBox(
            width: dim,
            height: dim,
            child: Stack(
              alignment: .center,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.all(Radius.circular(dim)),
                  child: Container(
                    width: dim * .7,
                    height: dim * .7,
                    color: Themes.secondLayerColor(context),
                  ),
                ),
                charts.PieChart(
                  series,
                  animate: context.select<Settings, bool>((v) => v.animate),
                  animationDuration: widget.animationDuration,
                  defaultRenderer: charts.ArcRendererConfig<String>(
                    arcWidth: 16,
                  ),
                ),
                Center(
                  child: Column(
                    mainAxisSize: .min,
                    children: [
                      widget.title,
                      Text(
                        formatValue(sum),
                        textAlign: .center,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
          final onTap = widget.onTap;
          final legend = SizedBox(
            width: dim,
            child: Column(
              mainAxisAlignment: .center,
              crossAxisAlignment: .start,
              children: seriesData
                  .map(
                    (d) => InkWell(
                      onTap: onTap != null ? () => onTap(d) : null,
                      borderRadius: const BorderRadius.all(Radius.circular(123)),
                      child: Row(
                        mainAxisSize: .min,
                        children: [
                          Icon(AIcons.circle, fill: 1, color: colorize(context, d)),
                          const SizedBox(width: 8),
                          Flexible(
                            child: FadingLine(formatKey(d)),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            formatValue(d.value),
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(width: 4),
                        ],
                      ),
                    ),
                  )
                  .toList(),
            ),
          );
          final children = [
            donut,
            legend,
          ];
          if (availableWidth > minWidth * 2) {
            return Row(mainAxisSize: .min, children: children);
          } else {
            return Column(mainAxisSize: .min, children: children);
          }
        },
      ),
    );
  }

  @override
  bool get wantKeepAlive => true;
}

@immutable
class const GalleryDonutDatum({
  required final String key,
  required final int value,
}) extends Equatable {
  @override
  List<Object?> get props => [key, value];
}
