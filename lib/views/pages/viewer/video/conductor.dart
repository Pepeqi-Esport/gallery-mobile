import 'dart:async';
import 'dart:math';

import 'package:gallery/app/models/entry/entry.dart';
import 'package:gallery/app/models/entry/extensions/props.dart';
import 'package:gallery/app/models/settings/settings.dart';
import 'package:gallery/app/models/source/collection_lens.dart';
import 'package:gallery/app/services/common/services.dart';
import 'package:gallery/views/pages/viewer/video/db_playback_state_handler.dart';
import 'package:video/video.dart';
import 'package:collection/collection.dart';
import 'package:flutter/foundation.dart';
import 'package:leak_tracker/leak_tracker.dart';

class VideoConductor {
  final CollectionLens? _collection;
  final List<GalleryVideoController> _controllers = [];
  final Map<GalleryVideoController, StreamSubscription> _statusSubscriptions = {};
  final Map<GalleryVideoController, StreamSubscription> _eventSubscriptions = {};
  final PlaybackStateHandler _playbackStateHandler = DatabasePlaybackStateHandler();

  final ValueNotifier<GalleryVideoController?> playingVideoControllerNotifier = ValueNotifier(null);

  static const _defaultMaxControllerCount = 3;

  new({this._collection}) {
    if (kFlutterMemoryAllocationsEnabled) {
      LeakTracking.dispatchObjectCreated(
        library: 'gallery',
        className: '$VideoConductor',
        object: this,
      );
    }
  }

  Future<void> dispose() async {
    if (kFlutterMemoryAllocationsEnabled) {
      LeakTracking.dispatchObjectDisposed(object: this);
    }
    await _disposeAll();
    playingVideoControllerNotifier.dispose();
    _controllers.clear();
    if (settings.keepScreenOn == .videoPlayback) {
      await windowService.keepScreenOn(false);
    }
  }

  Future<GalleryVideoController> getOrCreateController(GalleryEntry entry, {int? maxControllerCount}) async {
    var controller = getController(entry);
    if (controller != null) {
      _controllers.remove(controller);
    } else {
      maxControllerCount = max(_defaultMaxControllerCount, maxControllerCount ?? 0);
      while (_controllers.length >= maxControllerCount) {
        await _disposeController(_controllers.removeLast());
      }
      await deviceService.requestGarbageCollection();
      controller = videoControllerFactory.buildController(
        entry,
        playbackStateHandler: _playbackStateHandler,
        settings: settings,
      );
      _statusSubscriptions[controller] = controller.statusStream.listen((event) => _onControllerStatusChanged(entry, controller!, event));
      _eventSubscriptions[controller] = controller.eventStream.listen((event) => _onControllerEvent(entry, controller!, event));
    }
    _controllers.insert(0, controller);
    return controller;
  }

  GalleryVideoController? getPlayingController() => _controllers.firstWhereOrNull((c) => c.isPlaying);

  GalleryVideoController? getController(GalleryEntry entry) {
    return _controllers.firstWhereOrNull((c) => c.entry.uri == entry.uri && c.entry.pageId == entry.pageId);
  }

  Future<void> _onControllerStatusChanged(GalleryEntry entry, GalleryVideoController controller, PlaybackStatus status) async {
    bool canSkipToNext = false, canSkipToPrevious = false;
    final entries = _collection?.sortedEntries;
    if (entries != null) {
      final currentIndex = entries.indexOf(entry);
      if (currentIndex != -1) {
        bool isVideo(GalleryEntry entry) => entry.isVideo;
        canSkipToPrevious = entries.take(currentIndex).lastWhereOrNull(isVideo) != null;
        canSkipToNext = entries.skip(currentIndex + 1).firstWhereOrNull(isVideo) != null;
      }
    }

    await mediaSessionService.update(
      entry: entry,
      controller: controller,
      canSkipToNext: canSkipToNext,
      canSkipToPrevious: canSkipToPrevious,
    );
    if (settings.keepScreenOn == .videoPlayback) {
      await windowService.keepScreenOn(status == .playing);
    }

    playingVideoControllerNotifier.value = getPlayingController();
  }

  Future<void> _onControllerEvent(GalleryEntry entry, GalleryVideoController controller, VideoEvent event) async {
    if (event is LagEvent) {
      debugPrint('Video lag detected: disposing video controllers, keeping only the one for entry=$entry');
      final otherControllers = List.of(_controllers)..remove(controller);
      _controllers.removeWhere(otherControllers.contains);
      await Future.forEach<GalleryVideoController>(otherControllers, _disposeController);
    }
  }

  Future<void> _applyToAll(Future Function(GalleryVideoController controller) action) {
    // local copy to prevent concurrent modification
    return Future.forEach<GalleryVideoController>(List.of(_controllers), action);
  }

  Future<void> _disposeAll() => _applyToAll(_disposeController);

  Future<void> pauseAll() => _applyToAll((controller) => controller.pause());

  Future<void> muteAll(bool muted) => _applyToAll((controller) => controller.mute(muted));

  Future<void> _disposeController(GalleryVideoController controller) async {
    await _statusSubscriptions.remove(controller)?.cancel();
    await _eventSubscriptions.remove(controller)?.cancel();
    await controller.dispose();
  }
}
