import 'dart:async';
import 'dart:math';

import 'package:gallery/app/models/entry/entry.dart';
import 'package:gallery/app/models/entry/extensions/keys.dart';
import 'package:gallery/app/models/entry/extensions/location.dart';
import 'package:gallery/app/models/entry/extensions/props.dart';
import 'package:gallery/app/models/filters/covered/stored_album.dart';
import 'package:gallery/app/models/source/collection_lens.dart';
import 'package:gallery/app/services/common/services.dart';
import 'package:gallery/app/services/media/enums.dart';
import 'package:gallery/app/utils/android_file_utils.dart';
import 'package:gallery/views/pages/collection/collection_page.dart';
import 'package:gallery/views/components/common/action_mixins/feedback.dart';
import 'package:gallery/views/components/common/action_mixins/permission_aware.dart';
import 'package:gallery/views/components/common/action_mixins/size_aware.dart';
import 'package:gallery/views/components/common/extensions/build_context.dart';
import 'package:gallery/views/components/dialogs/app_dialog.dart';
import 'package:gallery/views/components/dialogs/video_speed_dialog.dart';
import 'package:gallery/views/components/dialogs/video_track_selection_dialog.dart';
import 'package:gallery/views/pages/settings/video/video_settings_page.dart';
import 'package:gallery/views/pages/viewer/controls/notifications.dart';
import 'package:model/model.dart';
import 'package:video/video.dart';
import 'package:collection/collection.dart';
import 'package:flutter/foundation.dart';
import 'package:leak_tracker/leak_tracker.dart';
import 'package:material_ui/material_ui.dart';

class VideoActionDelegate with FeedbackMixin, PermissionAwareMixin, SizeAwareMixin {
  final CollectionLens? collection;

  new({
    required this.collection,
  }) {
    if (kFlutterMemoryAllocationsEnabled) {
      LeakTracking.dispatchObjectCreated(
        library: 'gallery',
        className: '$VideoActionDelegate',
        object: this,
      );
    }
  }

  void dispose() {
    if (kFlutterMemoryAllocationsEnabled) {
      LeakTracking.dispatchObjectDisposed(object: this);
    }
  }

  Future<void> onActionSelected(BuildContext context, GalleryEntry entry, GalleryVideoController controller, EntryAction action) async {
    // make sure overlay is not disappearing when selecting an action
    const ToggleOverlayNotification(visible: true).dispatch(context);

    switch (action) {
      case .videoCaptureFrame:
        await _captureFrame(context, entry, controller);
      case .videoToggleMute:
        await controller.mute(!controller.isMuted);
      case .videoSelectTracks:
        await _showTrackSelectionDialog(context, controller);
      case .videoSetSpeed:
        await _showSpeedDialog(context, controller);
      case .videoABRepeat:
        controller.toggleABRepeat();
      case .videoSettings:
        await _showSettings(context, controller);
      case .videoTogglePlay:
        await _togglePlayPause(context, controller);
      case .videoReplay10:
        await controller.seekTo(max(controller.currentPosition - 10000, 0));
      case .videoSkip10:
        await controller.seekTo(controller.currentPosition + 10000);
      case .videoShowPreviousFrame:
        await controller.skipFrames(-1);
      case .videoShowNextFrame:
        await controller.skipFrames(1);
      case .openVideoPlayer:
        await appService.open(entry.uri, entry.mimeTypeAnySubtype, forceChooser: false).then((success) {
          if (!success) showNoMatchingAppDialog(context);
        });
      default:
        throw UnsupportedError('$action is not a video action');
    }
  }

  Future<void> _captureFrame(BuildContext context, GalleryEntry entry, GalleryVideoController controller) async {
    final destinationAlbum = androidFileUtils.galleryVideoCapturesPath;
    final positionMillis = controller.currentPosition;
    final Map<String, dynamic> newFields = {};

    final bytes = await controller.captureFrame();
    if (bytes != null) {
      if (!await checkStoragePermissionForAlbums(context, {destinationAlbum})) return;

      if (!await checkFreeSpace(context, bytes.length, destinationAlbum)) return;

      final rotationDegrees = entry.rotationDegrees;
      final latLng = entry.latLng;
      final exif = <String, num>{
        if (rotationDegrees != 0) 'rotationDegrees': rotationDegrees,
        'dateTimeMillis': ?entry.catalogDateMillis,
        'timeZoneOffsetMinutes': ?entry.catalogTimeZoneOffsetMinutes,
        if (latLng != null) ...{
          'latitude': latLng.latitude,
          'longitude': latLng.longitude,
        },
      };

      newFields.addAll(
        await mediaEditService.captureFrame(
          entry,
          desiredName: '${entry.bestTitle}_${'$positionMillis'.padLeft(8, '0')}',
          exif: exif,
          bytes: bytes,
          destinationAlbum: destinationAlbum,
          nameConflictStrategy: NameConflictStrategy.rename,
        ),
      );
    }
    final success = newFields.isNotEmpty;

    final l10n = context.l10n;
    if (success) {
      final _collection = collection;
      // get navigator beforehand because
      // local context may be deactivated when action is triggered after navigation
      final navigator = Navigator.maybeOf(context);
      final SnackBarAction? showAction;
      if (_collection != null) {
        showAction = SnackBarAction(label: l10n.showButtonLabel, onPressed: () {if (navigator != null) {final source = _collection.source; final newUri = newFields[EntryFields.uri] as String?; navigator.pushAndRemoveUntil(MaterialPageRoute(settings: const RouteSettings(name: CollectionPage.routeName), builder: (context) => CollectionPage(source: source, filters: {StoredAlbumFilter(destinationAlbum, source.getStoredAlbumDisplayName(context, destinationAlbum))}, highlightTest: (entry) => entry.uri == newUri)), (route) => false);}});
      } else {
        showAction = null;
      }
      showFeedback(context, FeedbackType.info, l10n.genericSuccessFeedback, showAction);
    } else {
      showFeedback(context, FeedbackType.warn, l10n.genericFailureFeedback);
    }
  }

  Future<void> _showTrackSelectionDialog(BuildContext context, GalleryVideoController controller) async {
    final tracks = controller.tracks;
    final currentSelectedTracks = await Future.wait(MediaTrackType.values.map(controller.getSelectedTrack));

    final userSelectedTracks = await showGalleryDialog<Map<MediaTrackType, MediaTrackSummary?>>(
      context: context,
      builder: (context) => VideoTrackSelectionDialog(
        tracks: Map.fromEntries(
          tracks.map((track) {
            final selectedTrack = currentSelectedTracks.nonNulls.firstWhereOrNull((v) => v.type == track.type);
            final selected = selectedTrack != null && selectedTrack.index == track.index;
            return MapEntry(track, selected);
          }),
        ),
      ),
      routeSettings: const RouteSettings(name: VideoTrackSelectionDialog.routeName),
    );
    if (userSelectedTracks == null || userSelectedTracks.isEmpty) return;

    await Future.forEach<MapEntry<MediaTrackType, MediaTrackSummary?>>(
      userSelectedTracks.entries,
      (kv) => controller.selectTrack(kv.key, kv.value),
    );
  }

  Future<void> _showSpeedDialog(BuildContext context, GalleryVideoController controller) async {
    final newSpeed = await showGalleryDialog<double>(
      context: context,
      builder: (context) => VideoSpeedDialog(
        current: controller.speed,
        min: controller.minSpeed,
        max: controller.maxSpeed,
      ),
      routeSettings: const RouteSettings(name: VideoSpeedDialog.routeName),
    );
    if (newSpeed == null) return;

    await controller.setSpeed(newSpeed);
  }

  Future<void> _showSettings(BuildContext context, GalleryVideoController controller) async {
    int? resumePosition;
    if (controller.isPlaying) {
      resumePosition = controller.currentPosition;
      await controller.pause();
    }
    await Navigator.maybeOf(context)?.push(
      MaterialPageRoute(
        settings: const RouteSettings(name: VideoSettingsPage.routeName),
        builder: (context) => const VideoSettingsPage(),
      ),
    );
    if (resumePosition != null) {
      if (!controller.isReady) {
        await controller.seekTo(resumePosition);
      }
      await controller.play();
    }
  }

  Future<void> _togglePlayPause(BuildContext context, GalleryVideoController controller) async {
    if (!context.mounted) return;

    if (controller.isPlaying) {
      await controller.pause();
    } else {
      final resumeTimeMillis = await controller.getResumeTime(context);
      if (resumeTimeMillis != null) {
        await controller.seekTo(resumeTimeMillis);
      } else {
        await controller.play();
      }
    }
  }
}
