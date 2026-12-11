import 'package:gallery/app/models/entry/entry.dart';
import 'package:gallery/app/models/filters/rating.dart';
import 'package:gallery/app/models/settings/settings.dart';
import 'package:gallery/app/models/source/collection_lens.dart';
import 'package:gallery/app/models/source/collection_source.dart';
import 'package:gallery/app/utils/file_utils.dart';
import 'package:gallery/views/components/common/grid/draggable_thumb_label.dart';
import 'package:gallery/views/components/common/grid/sections/list_layout.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class const CollectionDraggableThumbLabel({
  super.key,
  required final CollectionLens collection,
  required final double offsetY,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return DraggableThumbLabel<GalleryEntry>(
      offsetY: offsetY,
      lineBuilder: (context, entry) {
        switch (collection.sortFactor) {
          case .date:
            final locale = settings.galleryLocale;
            final date = entry.bestDate;
            switch (collection.sectionFactor) {
              case .album:
                return [
                  DraggableThumbLabel.formatMonthThumbLabel(context, locale, date),
                  if (_showAlbumName(context, entry)) _getAlbumName(context, entry),
                ];
              case .month:
              case .none:
                return [
                  DraggableThumbLabel.formatMonthThumbLabel(context, locale, date),
                ];
              case .day:
                return [
                  DraggableThumbLabel.formatDayThumbLabel(context, locale, date),
                ];
              case .name:
              case .rating:
                throw UnimplementedError();
            }
          case .albumItemName:
            return [
              if (_showAlbumName(context, entry)) _getAlbumName(context, entry),
              ?entry.bestTitle,
            ];
          case .rating:
            final locale = settings.galleryLocale;
            final date = entry.bestDate;
            return [
              RatingFilter.formatRating(context, entry.rating),
              DraggableThumbLabel.formatMonthThumbLabel(context, locale, date),
            ];
          case .size:
            final locale = settings.galleryLocale;
            final sizeBytes = entry.sizeBytes;
            return [
              if (sizeBytes != null) formatFileSize(locale, sizeBytes, round: 0),
            ];
          case .duration:
            return [
              if (entry.durationMillis != null) entry.durationText,
            ];
          case .path:
            final entryFileName = entry.fileNameWithoutExtension;
            return [
              if (_showAlbumName(context, entry)) _getAlbumName(context, entry),
              ?entryFileName,
            ];
          case .random:
            return [];
          case .chipName:
          case .count:
            throw UnimplementedError();
        }
      },
    );
  }

  bool _hasMultipleSections(BuildContext context) => context.read<SectionedListLayout<GalleryEntry>>().sections.length > 1;

  bool _showAlbumName(BuildContext context, GalleryEntry entry) => _hasMultipleSections(context) && entry.directory != null;

  String _getAlbumName(BuildContext context, GalleryEntry entry) => context.read<CollectionSource>().getStoredAlbumDisplayName(context, entry.directory!);
}
