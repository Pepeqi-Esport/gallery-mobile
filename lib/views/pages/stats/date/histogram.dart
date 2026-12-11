import 'dart:async';
import 'dart:math';

import 'package:gallery/app/utils/locale/app_locale.dart';
import 'package:gallery/app/utils/locale/calendar/calendar_utils.dart';
import 'package:gallery/app/models/entry/entry.dart';
import 'package:gallery/app/models/entry/sort.dart';
import 'package:gallery/app/models/filters/date.dart';
import 'package:gallery/app/models/settings/settings.dart';
import 'package:gallery/config/theme/durations.dart';
import 'package:gallery/config/theme/themes.dart';
import 'package:gallery/app/utils/time_utils.dart';
import 'package:gallery/views/components/common/fx/transitions.dart';
import 'package:gallery/views/components/common/identity/filter_chip.dart';
import 'package:gallery/views/pages/stats/date/axis.dart';
import 'package:collection/collection.dart';
import 'package:community_charts_flutter/community_charts_flutter.dart' as charts;
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class const Histogram({
  super.key,
  required final Set<GalleryEntry> entries,
  required final Duration animationDuration,
  required final AFilterCallback onFilterSelection,
}) extends StatefulWidget {
  @override
  State<Histogram> createState() => _HistogramState();
}

class _HistogramState extends State<Histogram> with AutomaticKeepAliveClientMixin {
  DateLevel _level = DateLevel.y;
  DateTime? _firstDate, _lastDate;
  final Map<DateTime, int> _entryCountPerDate = {};
  final ValueNotifier<_EntryByDate?> _selection = ValueNotifier(null);
  List<_EntryByDate>? _seriesData;
  late Future<List<_EntryByDate>?> _interpolatedDataLoader;
  late Future<void> _areaChartLoader;

  static const histogramHeight = 200.0;

  Duration get animationDuration => widget.animationDuration;

  @override
  void initState() {
    super.initState();

    final entriesByDateDescending = List.of(widget.entries)..sort(GalleryEntrySort.compareByDate);
    var lastDate = entriesByDateDescending.firstWhereOrNull((entry) => entry.bestDate != null)?.bestDate;
    var firstDate = entriesByDateDescending.lastWhereOrNull((entry) => entry.bestDate != null)?.bestDate;

    if (lastDate != null && firstDate != null) {
      final rangeDays = lastDate.difference(firstDate).inHumanDays;
      if (rangeDays > 1) {
        final calendar = settings.calendar;
        final calOps = calendar.ops;

        if (rangeDays <= calendar.maxDaysInMonth) {
          _level = DateLevel.ymd;
        } else if (rangeDays <= calendar.maxDaysInYear) {
          _level = DateLevel.ym;
        }

        late DateTime Function(DateTime) normalizeDate;
        switch (_level) {
          case .ymd:
            normalizeDate = calOps.dateOnly;
          case .ym:
            normalizeDate = calOps.monthDateOnly;
          default:
            normalizeDate = calOps.yearDateOnly;
        }
        _firstDate = normalizeDate(firstDate);
        _lastDate = normalizeDate(lastDate);

        final dates = entriesByDateDescending.map((entry) => entry.bestDate).nonNulls;
        _entryCountPerDate.addAll(groupBy<DateTime, DateTime>(dates, normalizeDate).map((k, v) => MapEntry(k, v.length)));
        if (_entryCountPerDate.isNotEmpty) {
          // discrete points
          _seriesData = _entryCountPerDate.entries.map((kv) {
            return _EntryByDate(date: kv.key, entryCount: kv.value);
          }).toList();

          // smooth curve
          _interpolatedDataLoader = compute<_DataInterpolationArg, List<_EntryByDate>?>(
            _computeInterpolatedData,
            _DataInterpolationArg(
              calendar: calendar,
              firstDate: _firstDate,
              lastDate: _lastDate,
              level: _level,
              entryCountPerDate: _entryCountPerDate,
            ),
          );
          _areaChartLoader = _interpolatedDataLoader.then((_) => Future.pause(animationDuration * timeDilation));
        }
      }
    }
  }

  @override
  void dispose() {
    _selection.dispose();
    super.dispose();
  }

  static List<_EntryByDate>? _computeInterpolatedData(_DataInterpolationArg arg) {
    final calendar = arg.calendar;
    final level = arg.level;
    final firstDate = arg.firstDate;
    final lastDate = arg.lastDate;
    final entryCountPerDate = arg.entryCountPerDate;

    if (firstDate == null || lastDate == null) return null;

    final calOps = calendar.ops;
    final xRange = lastDate.difference(firstDate);
    final xRangeInMillis = xRange.inMilliseconds;
    late int xCount;
    late DateTime Function(DateTime date) incrementDate;
    switch (level) {
      case .ymd:
        xCount = xRange.inHumanDays;
        incrementDate = (date) => calOps.addDaysToDate(date, 1);
      case .ym:
        xCount = calOps.monthDelta(firstDate, lastDate);
        incrementDate = (date) => calOps.addMonthsToMonthDate(date, 1);
      default:
        xCount = calOps.yearDelta(firstDate, lastDate);
        incrementDate = (date) => calOps.addYearsToYearDate(date, 1);
    }
    final yMax = entryCountPerDate.values.reduce(max).toDouble();
    final xInterval = yMax / xCount;
    final controlPoints = <Offset>[];
    var date = firstDate;
    for (int i = 0; i <= xCount; i++) {
      controlPoints.add(Offset(i * xInterval, (entryCountPerDate[date] ?? 0).toDouble()));
      date = incrementDate(date);
    }
    final List<Offset> interpolatedPoints;
    if (controlPoints.length > 3) {
      interpolatedPoints = CatmullRomSpline(controlPoints).generateSamples().map((sample) => sample.value).toList();
    } else {
      interpolatedPoints = controlPoints;
    }
    final interpolatedData = interpolatedPoints.map((p) {
      final date = firstDate.add(Duration(milliseconds: p.dx * xRangeInMillis ~/ yMax));
      final entryCount = p.dy.clamp(0, yMax);
      return _EntryByDate(date: date, entryCount: entryCount);
    }).toList();

    return interpolatedData;
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    if (_seriesData == null) return const SizedBox();

    return FutureBuilder<List<_EntryByDate>?>(
      future: _interpolatedDataLoader,
      builder: (context, snapshot) {
        final interpolatedData = snapshot.data;
        final RenderObjectWidget childValue;
        if (interpolatedData != null) {
          childValue = Stack(children: [FutureBuilder<void>(future: _areaChartLoader, builder: (context, snapshot) {Widget child = const SizedBox(); if (snapshot.connectionState == ConnectionState.done) {child = _buildChart(context, interpolatedData, isInterpolated: true, isArea: true);} return AnimatedSwitcher(duration: animationDuration, child: child);}), _buildChart(context, interpolatedData, isInterpolated: true, isArea: false), _buildChart(context, _seriesData!, isInterpolated: false, isArea: false)]);
        } else {
          childValue = const SizedBox();
        }
        return Column(
          mainAxisSize: .min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              height: histogramHeight,
              child: AnimatedSwitcher(
                duration: animationDuration,
                child: childValue,
              ),
            ),
            _buildSelectionRow(),
          ],
        );
      },
    );
  }

  Widget _buildChart(BuildContext context, List<_EntryByDate> seriesData, {required bool isInterpolated, required bool isArea}) {
    final drawArea = isInterpolated && isArea;
    final drawLine = isInterpolated && !isArea;
    final drawPoints = !isInterpolated;

    final colorScheme = Theme.of(context).colorScheme;
    final accentColor = colorScheme.primary;
    final Color conditionalValue;
    if (drawPoints) {
      conditionalValue = colorScheme.onSurface;
    } else {
      conditionalValue = Colors.transparent;
    }
    final axisColor = charts.ColorUtil.fromDartColor(conditionalValue);
    final Color conditionalValue2;
    if (drawPoints) {
      conditionalValue2 = colorScheme.onSurface.withValues(alpha: .1);
    } else {
      conditionalValue2 = Colors.transparent;
    }
    final measureLineColor = charts.ColorUtil.fromDartColor(conditionalValue2);
    final Color conditionalValue3;
    if (drawLine) {
      conditionalValue3 = accentColor;
    } else {
      conditionalValue3 = Colors.white;
    }
    final histogramLineColor = charts.ColorUtil.fromDartColor(conditionalValue3);
    final Color conditionalValue4;
    if (drawPoints) {
      conditionalValue4 = colorScheme.onSurface;
    } else {
      conditionalValue4 = Colors.transparent;
    }
    final histogramPointStrikeColor = charts.ColorUtil.fromDartColor(conditionalValue4);
    final histogramPointFillColor = charts.ColorUtil.fromDartColor(Themes.firstLayerColor(context));

    final series = [
      if (drawLine || drawArea)
        charts.Series<_EntryByDate, DateTime>(
          id: 'curve',
          data: seriesData,
          domainFn: (d, i) => d.date,
          measureFn: (d, i) => d.entryCount,
          colorFn: (d, i) => histogramLineColor,
        ),
      if (drawPoints && !drawArea)
        charts.Series<_EntryByDate, DateTime>(
          id: 'points',
          data: seriesData,
          domainFn: (d, i) => d.date,
          measureFn: (d, i) => d.entryCount,
          colorFn: (d, i) => histogramPointStrikeColor,
          fillColorFn: (d, i) => histogramPointFillColor,
        )..setAttribute(charts.rendererIdKey, 'customPoint'),
    ];

    final locale = settings.galleryLocale;
    final TimeAxisSpec? timeAxisSpec;
    if (_firstDate != null && _lastDate != null) {
      timeAxisSpec = TimeAxisSpec.forLevel(locale: locale, level: _level, first: _firstDate!, last: _lastDate!);
    } else {
      timeAxisSpec = null;
    }
    final tickFormatter = locale.decimalNumberFormat();

    final charts.StaticDateTimeTickProviderSpec? tickProviderSpecValue;
    if (timeAxisSpec != null && timeAxisSpec.tickSpecs.isNotEmpty) {
      tickProviderSpecValue = charts.StaticDateTimeTickProviderSpec(timeAxisSpec.tickSpecs);
    } else {
      tickProviderSpecValue = null;
    }
    final domainAxis = charts.DateTimeAxisSpec(
      renderSpec: charts.SmallTickRendererSpec(
        labelStyle: charts.TextStyleSpec(color: axisColor),
        lineStyle: charts.LineStyleSpec(color: axisColor),
      ),
      tickProviderSpec: tickProviderSpecValue,
    );

    final List<charts.ChartBehavior<DateTime>>? behaviorsValue;
    if (drawPoints) {
      behaviorsValue = [charts.SelectNearest(), charts.LinePointHighlighter(defaultRadiusPx: 8, radiusPaddingPx: 2, showHorizontalFollowLine: charts.LinePointHighlighterFollowLineType.nearest, showVerticalFollowLine: charts.LinePointHighlighterFollowLineType.nearest)];
    } else {
      behaviorsValue = null;
    }
    Widget chart = charts.TimeSeriesChart(
      series,
      animate: false,
      animationDuration: animationDuration,
      domainAxis: domainAxis,
      primaryMeasureAxis: charts.NumericAxisSpec(
        renderSpec: charts.GridlineRendererSpec(
          labelStyle: charts.TextStyleSpec(color: axisColor),
          lineStyle: charts.LineStyleSpec(color: measureLineColor),
        ),
        tickFormatterSpec: charts.BasicNumericTickFormatterSpec((v) {
          // localize and hide 0
          if ((v == null || v == 0)) {
            return '';
          } else {
            return tickFormatter.format(v);
          }
        }),
      ),
      defaultRenderer: charts.LineRendererConfig(
        includeArea: drawArea,
        areaOpacity: 1,
      ),
      customSeriesRenderers: [
        charts.PointRendererConfig(
          customRendererId: 'customPoint',
          strokeWidthPx: 2,
          symbolRenderer: _CircleSymbolRenderer(isSolid: false),
        ),
      ],
      defaultInteractions: false,
      behaviors: behaviorsValue,
      selectionModels: [
        charts.SelectionModelConfig(
          changedListener: (model) => _selection.value = model.selectedDatum.firstOrNull?.datum as _EntryByDate?,
        ),
      ],
    );
    if (drawArea) {
      chart = ShaderMask(
        shaderCallback: LinearGradient(
          begin: .topCenter,
          end: .bottomCenter,
          colors: [
            accentColor.withAlpha(180),
            accentColor.withAlpha(0),
          ],
        ).createShader,
        blendMode: BlendMode.srcIn,
        child: chart,
      );
    }
    return chart;
  }

  Widget _buildSelectionRow() {
    final itemCountFormatter = settings.galleryLocale.decimalNumberFormat();

    return ValueListenableBuilder<_EntryByDate?>(
      valueListenable: _selection,
      builder: (context, selection, child) {
        late Widget child;
        if (selection == null) {
          child = const SizedBox();
        } else {
          final calendar = settings.calendar;
          final filter = DateFilter(calendar, _level, selection.date);
          final count = selection.entryCount;
          child = Padding(
            padding: const EdgeInsets.all(8),
            child: Row(
              children: [
                GalleryFilterChip(
                  filter: filter,
                  onTap: widget.onFilterSelection,
                ),
                const Spacer(),
                Text(
                  itemCountFormatter.format(count),
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                  textAlign: .end,
                ),
              ],
            ),
          );
        }

        return AnimatedSwitcher(
          duration: context.read<DurationsData>().formTransition,
          switchInCurve: Curves.easeInOutCubic,
          switchOutCurve: Curves.easeInOutCubic,
          transitionBuilder: GalleryTransitions.formTransitionBuilder,
          child: child,
        );
      },
    );
  }

  @override
  bool get wantKeepAlive => true;
}

@immutable
class const _EntryByDate({
  required final DateTime date,
  required final num entryCount,
}) extends Equatable {
  @override
  List<Object?> get props => [date, entryCount];
}

class _CircleSymbolRenderer({super.isSolid = true}) extends charts.CircleSymbolRenderer {
  @override
  charts.Color? getSolidFillColor(charts.Color? fillColor) => fillColor;
}

class const _DataInterpolationArg({
  required final ACalendar calendar,
  required final DateLevel level,
  required final DateTime? firstDate,
  required final DateTime? lastDate,
  required final Map<DateTime, int> entryCountPerDate,
});
