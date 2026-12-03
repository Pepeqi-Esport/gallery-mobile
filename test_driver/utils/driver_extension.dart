import 'package:aves/widgets/debug/app_debug_action.dart';
import 'package:flutter_driver/flutter_driver.dart';

import 'adb_utils.dart';

extension ExtraFlutterDriver on FlutterDriver {
  Future<void> tapKeyAndWait(String key, {bool waitUntilNoTransient = true}) async {
    final finder = find.byValueKey(key);
    await waitFor(finder);
    await tap(finder);
    if (waitUntilNoTransient) {
      await waitUntilNoTransientCallbacks();
    }
  }

  Future<void> doubleTap(SerializableFinder finder, {Duration gap = const Duration(milliseconds: 100)}) async {
    await tap(finder);
    await Future.pause(gap);
    await tap(finder);
  }

  Future<void> scrollY(SerializableFinder finder, double dy) async {
    await scroll(finder, 0, dy, const Duration(milliseconds: 500));
  }

  Future<void> scanMediaDir(String dir) async {
    await tapKeyAndWait('appbar-menu-button');
    await tapKeyAndWait('menu-debug');

    await tapKeyAndWait('appbar-menu-button');
    await tapKeyAndWait('menu-${AppDebugAction.mediaStoreScanDir.name}');

    await tap(find.byType('TextField'));
    await enterText(dir);

    await tap(find.byType('TextButton'));
    await waitUntilNoTransientCallbacks();

    await pressDeviceBackButton();
    await waitUntilNoTransientCallbacks();
  }
}
