import 'package:gallery/app/models/entry/entry.dart';
import 'package:gallery/app/utils/time_utils.dart';
import 'package:collection/collection.dart';

class GalleryEntrySort {
  // compare by:
  // 1) title ascending
  // 2) extension ascending
  static int compareByName(GalleryEntry a, GalleryEntry b) {
    final c = compareAsciiUpperCaseNatural(a.bestTitle ?? '', b.bestTitle ?? '');
    if (c != 0) {
      return c;
    } else {
      return compareAsciiUpperCase(a.extension ?? '', b.extension ?? '');
    }
  }

  // compare by:
  // 1) date descending
  // 2) name descending
  static int compareByDate(GalleryEntry a, GalleryEntry b) {
    var c = (b.bestDate ?? epoch).compareTo(a.bestDate ?? epoch);
    if (c != 0) return c;
    return compareByName(b, a);
  }

  // compare by:
  // 1) rating descending
  // 2) date descending
  static int compareByRating(GalleryEntry a, GalleryEntry b) {
    final c = b.rating.compareTo(a.rating);
    if (c != 0) {
      return c;
    } else {
      return compareByDate(a, b);
    }
  }

  // compare by:
  // 1) size descending
  // 2) date descending
  static int compareBySize(GalleryEntry a, GalleryEntry b) {
    final c = (b.sizeBytes ?? 0).compareTo(a.sizeBytes ?? 0);
    if (c != 0) {
      return c;
    } else {
      return compareByDate(a, b);
    }
  }

  // compare by:
  // 1) duration descending
  // 2) date descending
  static int compareByDuration(GalleryEntry a, GalleryEntry b) {
    final c = (b.durationMillis ?? 0).compareTo(a.durationMillis ?? 0);
    if (c != 0) {
      return c;
    } else {
      return compareByDate(a, b);
    }
  }

  // compare by:
  // 1) path ascending
  static int compareByPath(GalleryEntry a, GalleryEntry b) {
    return compareAsciiUpperCase(a.path ?? '', b.path ?? '');
  }
}
