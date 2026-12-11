import 'package:gallery/app/models/entry/entry.dart';

class FilterSummary({
  required final int entryCount,
  required final int size,
  required final GalleryEntry? recentEntry,
}) {
  static FilterSummary empty = FilterSummary(entryCount: 0, size: 0, recentEntry: null);
}
