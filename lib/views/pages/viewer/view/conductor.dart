import 'package:gallery/app/models/entry/entry.dart';
import 'package:gallery/app/models/viewer/view_state.dart';
import 'package:gallery/views/pages/viewer/view/controller.dart';
import 'package:magnifier/magnifier.dart';
import 'package:collection/collection.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:leak_tracker/leak_tracker.dart';

class ViewStateConductor {
  final List<ViewStateController> _controllers = [];
  Size _viewportSize = Size.zero;

  static const maxControllerCount = 3;

  new() {
    if (kFlutterMemoryAllocationsEnabled) {
      LeakTracking.dispatchObjectCreated(
        library: 'gallery',
        className: '$ViewStateConductor',
        object: this,
      );
    }
  }

  Future<void> dispose() async {
    if (kFlutterMemoryAllocationsEnabled) {
      LeakTracking.dispatchObjectDisposed(object: this);
    }
    _controllers.forEach((v) => v.dispose());
    _controllers.clear();
  }

  set viewportSize(Size size) => _viewportSize = size;

  ViewStateController getOrCreateController(GalleryEntry entry) {
    var controller = getController(entry);
    if (controller != null) {
      _controllers.remove(controller);
      if (controller.entry != entry) {
        // same content, but different entry instance
        // so we a build a new controller for the that entry instance
        // while preserving the current view state
        final obsoleteController = controller;
        controller = ViewStateController(
          entry: entry,
          initialViewState: obsoleteController.viewStateNotifier.value,
        );
        obsoleteController.dispose();
      }
    } else {
      // try to initialize the view state to match magnifier initial state
      const initialScale = ScaleLevel(ref: ScaleReference.contained);
      final initialValue = ViewState(
        position: Offset.zero,
        scale: ScaleBoundaries(
          allowOriginalScaleBeyondRange: true,
          minScale: initialScale,
          maxScale: initialScale,
          initialScale: initialScale,
          viewportSize: _viewportSize,
          contentSize: entry.displaySize,
        ).initialScale,
        viewportSize: _viewportSize,
        contentSize: entry.displaySize,
      );
      controller = ViewStateController(
        entry: entry,
        initialViewState: initialValue,
      );
    }
    _controllers.insert(0, controller);
    while (_controllers.length > maxControllerCount) {
      _controllers.removeLast().dispose();
    }
    return controller;
  }

  ViewStateController? getController(GalleryEntry entry) {
    return _controllers.firstWhereOrNull((c) => c.entry.uri == entry.uri && c.entry.pageId == entry.pageId);
  }

  void reset(GalleryEntry entry) {
    // dispose controllers for specific entry instances, not by URI
    final obsoleteEntries = <GalleryEntry>{
      entry,
      ...?entry.stackedEntries,
    };
    final entryControllers = _controllers.where((v) => obsoleteEntries.contains(v.entry)).toSet();
    entryControllers.forEach((controller) {
      _controllers.remove(controller);
      controller.dispose();
    });
  }
}
