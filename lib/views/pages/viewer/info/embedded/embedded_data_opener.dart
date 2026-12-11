import 'dart:async';

import 'package:gallery/app/models/entry/entry.dart';
import 'package:gallery/app/models/entry/extensions/keys.dart';
import 'package:gallery/config/ref/mime_types.dart';
import 'package:gallery/app/services/common/services.dart';
import 'package:gallery/views/components/common/action_mixins/feedback.dart';
import 'package:gallery/views/components/common/extensions/build_context.dart';
import 'package:gallery/views/components/dialogs/app_dialog.dart';
import 'package:gallery/views/pages/viewer/entry_viewer_page.dart';
import 'package:gallery/views/pages/viewer/info/embedded/notifications.dart';
import 'package:material_ui/material_ui.dart';

class const EmbeddedDataOpener({
  super.key,
  required final bool enabled,
  required final GalleryEntry entry,
  required final Widget child,
}) extends StatelessWidget with FeedbackMixin {
  @override
  Widget build(BuildContext context) {
    return NotificationListener<OpenEmbeddedDataNotification>(
      onNotification: (notification) {
        if (enabled) {
          _openEmbeddedData(context, notification);
          return true;
        }
        return false;
      },
      child: child,
    );
  }

  Future<void> _openEmbeddedData(BuildContext context, OpenEmbeddedDataNotification notification) async {
    late Map fields;
    switch (notification.source) {
      case .c2paResource:
        fields = await embeddedDataService.extractC2paResource(entry, notification.dataUri!);
      case .exifThumbnail:
        fields = await embeddedDataService.extractExifThumbnail(entry);
      case .googleDevice:
        fields = await embeddedDataService.extractGoogleDeviceItem(entry, notification.dataUri!);
      case .motionPhotoVideo:
        fields = await embeddedDataService.extractMotionPhotoVideo(entry);
      case .mpf:
        fields = await embeddedDataService.extractJpegMpfItem(entry, notification.mpfId!);
      case .videoCover:
        fields = await embeddedDataService.extractVideoEmbeddedPicture(entry);
      case .xmp:
        fields = await embeddedDataService.extractXmpDataProp(entry, notification.propPath, notification.mimeType);
    }

    GalleryEntry.normalizeMimeTypeFields(fields);
    final embeddedMimeType = fields[EntryFields.mimeType] as String?;
    final embeddedUri = fields[EntryFields.uri] as String?;
    if (embeddedMimeType == null || embeddedUri == null) {
      showFeedback(context, FeedbackType.warn, context.l10n.viewerInfoOpenEmbeddedFailureFeedback);
      return;
    }

    if (!MimeTypes.isImage(embeddedMimeType) && !MimeTypes.isVideo(embeddedMimeType)) {
      // open with another app
      unawaited(
        appService.open(embeddedUri, embeddedMimeType, forceChooser: true).then((success) {
          if (!success) {
            // fallback to sharing, so that the file can be saved somewhere
            appService.shareSingle(embeddedUri, embeddedMimeType).then((success) {
              if (!success) showNoMatchingAppDialog(context);
            });
          }
        }),
      );
      return;
    }

    final embeddedEntry = GalleryEntry.maybeFromFields(fields);
    if (embeddedEntry != null) {
      _openTempEntry(context, embeddedEntry);
    }
  }

  void _openTempEntry(BuildContext context, GalleryEntry tempEntry) {
    Navigator.maybeOf(context)?.push(
      // When `PredictiveBackPageTransitionsBuilder` is the transition used for page N-1,
      // N-1 slides away and page N-2 (if any) briefly flashes, while the new page is fading in.
      // So we prefer an opaque route over a transparent one, to hide pages below.
      MaterialPageRoute(
        settings: const RouteSettings(name: EntryViewerPage.routeName),
        builder: (context) => EntryViewerPage(initialEntry: tempEntry),
      ),
    );
  }
}
