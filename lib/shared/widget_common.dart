import 'dart:async';

import 'package:gallery/config/app_flavor.dart';
import 'package:gallery/app/models/device.dart';
import 'package:gallery/app/models/entry/entry.dart';
import 'package:gallery/app/models/entry/sort.dart';
import 'package:gallery/app/models/settings/enums/widget_outline.dart';
import 'package:gallery/app/models/settings/settings.dart';
import 'package:gallery/app/models/source/collection_lens.dart';
import 'package:gallery/app/models/source/media_store_source.dart';
import 'package:gallery/app/services/common/channel.dart';
import 'package:gallery/app/services/common/services.dart';
import 'package:gallery/app/utils/android_file_utils.dart';
import 'package:gallery/views/pages/home_widget.dart';
import 'package:model/model.dart';
import 'package:collection/collection.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

const _widgetDrawChannel = GalleryMethodChannel('codenameryuu.gallery/widget_draw');

void widgetMainCommon(AppFlavor flavor) async {
  debugPrint('Widget main start');
  WidgetsFlutterBinding.ensureInitialized();
  EquatableConfig.stringify = true;
  initPlatformServices();
  await device.init();
  await settings.init(monitorPlatformSettings: false, shouldSanitize: false);
  await reportService.init();
  videoThumbnailFetcher.init();

  debugPrint('Widget channel method handling setup');
  _widgetDrawChannel.setMethodCallHandler((call) async {
    // widget settings may be modified in a different process after channel setup
    await settings.reload();

    switch (call.method) {
      case 'drawWidget':
        return _drawWidget(call.arguments);
      default:
        throw PlatformException(code: 'not-implemented', message: 'failed to handle method=${call.method}');
    }
  });
}

Future<Map<String, Object>> _drawWidget(Object? args) async {
  if (args is! Map) return {};

  final argMap = args.cast<String, Object?>();
  final widgetId = argMap['widgetId'] as int;
  final sizesDip = (argMap['sizesDip'] as List).cast<Map>().map((kv) {
    final widthDip = (kv['widthDip'] as num).toDouble();
    final heightDip = (kv['heightDip'] as num).toDouble();
    return Size(widthDip, heightDip);
  }).toList();
  final cornerRadiusPx = (argMap['cornerRadiusPx'] as num?)?.toDouble();
  final devicePixelRatio = (argMap['devicePixelRatio'] as num).toDouble();
  final drawEntryImage = argMap['drawEntryImage'] as bool;
  final reuseEntry = argMap['reuseEntry'] as bool;
  final isSystemThemeDark = argMap['isSystemThemeDark'] as bool;

  await reportService.log('Draw widget with widgetId=$widgetId');

  final Brightness brightness;
  if (isSystemThemeDark) {
    brightness = Brightness.dark;
  } else {
    brightness = Brightness.light;
  }
  final outline = await settings.getWidgetOutline(widgetId).color(brightness);

  final GalleryEntry? entry;
  if (drawEntryImage) {
    entry = await _getWidgetEntry(widgetId, reuseEntry);
  } else {
    entry = null;
  }
  final painter = HomeWidgetPainter(
    entry: entry,
    devicePixelRatio: devicePixelRatio,
  );
  final bytesBySizeDip = <Map<String, Object>>[];
  await Future.forEach(sizesDip, (sizeDip) async {
    final bytes = await painter.drawWidget(
      sizeDip: sizeDip,
      cornerRadiusPx: cornerRadiusPx,
      outline: outline,
      shape: settings.getWidgetShape(widgetId),
    );
    bytesBySizeDip.add({
      'widthDip': sizeDip.width,
      'heightDip': sizeDip.height,
      'bytes': bytes,
    });
  });
  return {
    'bytesBySizeDip': bytesBySizeDip,
    'updateOnTap': settings.getWidgetOpenPage(widgetId) == WidgetOpenPage.updateWidget,
  };
}

Future<GalleryEntry?> _getWidgetEntry(int widgetId, bool reuseEntry) async {
  final String? uri;
  if (reuseEntry) {
    uri = settings.getWidgetUri(widgetId);
  } else {
    uri = null;
  }
  if (uri != null) {
    final entry = await mediaFetchService.getEntry(uri, null);
    if (entry != null) return entry;
  }

  await androidFileUtils.init();

  final filters = settings.getWidgetCollectionFilters(widgetId);
  final source = MediaStoreSource();
  final readyCompleter = Completer();
  source.stateNotifier.addListener(() {
    if (source.isReady) {
      readyCompleter.complete();
    }
  });
  source.canAnalyze = false;
  await source.init(scope: filters);
  await readyCompleter.future;

  final entries = List.of(CollectionLens(source: source, filters: filters).sortedEntries);
  switch (settings.getWidgetDisplayedItem(widgetId)) {
    case .random:
      entries.shuffle();
    case .mostRecent:
      entries.sort(GalleryEntrySort.compareByDate);
  }
  final entry = entries.firstOrNull;
  if (entry != null) {
    settings.setWidgetUri(widgetId, entry.uri);
  }
  source.dispose();
  return entry;
}
