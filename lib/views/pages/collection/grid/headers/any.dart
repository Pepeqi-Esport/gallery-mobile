import 'package:gallery/app/utils/locale/calendar/calendar_utils.dart';
import 'package:gallery/app/models/entry/entry.dart';
import 'package:gallery/app/models/source/collection_lens.dart';
import 'package:gallery/app/models/source/section_keys.dart';
import 'package:gallery/views/pages/collection/grid/headers/album.dart';
import 'package:gallery/views/pages/collection/grid/headers/date.dart';
import 'package:gallery/views/pages/collection/grid/headers/rating.dart';
import 'package:material_ui/material_ui.dart';

class const CollectionSectionHeader({
  super.key,
  required final CollectionLens collection,
  required final SectionKey sectionKey,
  required final double height,
  required final bool selectable,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final header = _buildHeader(context);
    if (header != null) {
      return SizedBox(height: height, child: header);
    } else {
      return const SizedBox();
    }
  }

  Widget? _buildHeader(BuildContext context) {
    switch (collection.sortFactor) {
      case .date:
        switch (collection.sectionFactor) {
          case .album:
            return _buildAlbumHeader(context);
          case .month:
            var k = sectionKey as EntryDateSectionKey;
            final date = collection.calendar.ops.fromYearMonthDay(k.year, k.month, k.day);
            return MonthSectionHeader<GalleryEntry>(
              key: ValueKey(sectionKey),
              sectionKey: sectionKey,
              date: date,
              selectable: selectable,
            );
          case .day:
            var k = sectionKey as EntryDateSectionKey;
            final date = collection.calendar.ops.fromYearMonthDay(k.year, k.month, k.day);
            return DaySectionHeader<GalleryEntry>(
              key: ValueKey(sectionKey),
              sectionKey: sectionKey,
              date: date,
              selectable: selectable,
            );
          case .none:
            break;
          case .name:
          case .rating:
            throw UnimplementedError();
        }
      case .albumItemName:
      case .path:
        return _buildAlbumHeader(context);
      case .rating:
        return RatingSectionHeader<GalleryEntry>(
          key: ValueKey(sectionKey),
          rating: (sectionKey as EntryRatingSectionKey).rating,
          selectable: selectable,
        );
      case .size:
      case .duration:
      case .random:
        break;
      case .chipName:
      case .count:
        throw UnimplementedError();
    }
    return null;
  }

  Widget _buildAlbumHeader(BuildContext context) {
    final source = collection.source;
    final directory = (sectionKey as EntryAlbumSectionKey).directory;
    final String? albumNameValue;
    if (directory != null) {
      albumNameValue = source.getStoredAlbumDisplayName(context, directory);
    } else {
      albumNameValue = null;
    }
    return AlbumSectionHeader(
      key: ValueKey(sectionKey),
      directory: directory,
      albumName: albumNameValue,
      selectable: selectable,
    );
  }
}
