import 'package:gallery/app/models/entry/entry.dart';
import 'package:gallery/app/services/common/services.dart';
import 'package:gallery/views/components/common/thumbnail/decorated.dart';
import 'package:gallery/views/pages/viewer/info/embedded/notifications.dart';
import 'package:gallery/views/pages/viewer/info/info_page.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

class const ManifestThumbnail({
  super.key,
  required final GalleryEntry entry,
  required final String? thumbnailUri,
}) extends StatefulWidget {
  @override
  State<ManifestThumbnail> createState() => _ManifestThumbnailState();
}

class _ManifestThumbnailState extends State<ManifestThumbnail> {
  late final Future<GalleryEntry?> _loader;

  @override
  void initState() {
    super.initState();
    final thumbnailUri = widget.thumbnailUri;
    if (thumbnailUri != null) {
      _loader = embeddedDataService.extractC2paResource(widget.entry, thumbnailUri).then(GalleryEntry.maybeFromFields);
    } else {
      _loader = SynchronousFuture(null);
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<GalleryEntry?>(
      future: _loader,
      builder: (context, snapshot) {
        final thumbnailEntry = snapshot.data;
        if (thumbnailEntry == null) return const SizedBox();

        final thumbnailUri = widget.thumbnailUri;
        return GestureDetector(
          onTap: thumbnailUri != null ? () => OpenEmbeddedDataNotification.c2paResource(dataUri: thumbnailUri).dispatch(context) : null,
          child: DecoratedThumbnail(
            entry: thumbnailEntry,
            tileExtent: InfoPage.inlineThumbnailExtent,
            isMosaic: true,
            selectable: false,
            highlightable: false,
          ),
        );
      },
    );
  }
}
