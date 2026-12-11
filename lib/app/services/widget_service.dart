import 'package:gallery/app/services/common/channel.dart';
import 'package:gallery/app/services/common/services.dart';
import 'package:flutter/services.dart';

class WidgetService {
  static const _configureChannel = GalleryMethodChannel('codenameryuu.gallery/widget_configure');
  static const _updateChannel = GalleryMethodChannel('codenameryuu.gallery/widget_update');

  static Future<bool> configure() async {
    try {
      await _configureChannel.invokeMethod('configure');
      return true;
    } on PlatformException catch (e, stack) {
      await reportService.recordError(e, stack);
    }
    return false;
  }

  static Future<bool> update(int widgetId) async {
    try {
      await _updateChannel.invokeMethod('update', <String, Object?>{
        'widgetId': widgetId,
      });
      return true;
    } on PlatformException catch (e, stack) {
      await reportService.recordError(e, stack);
    }
    return false;
  }
}
