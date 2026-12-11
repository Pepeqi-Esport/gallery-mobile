import 'package:collection/collection.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';

@immutable
class const GalleryXmp({
  required final String? xmpString,
  final String? extendedXmpString,
}) extends Equatable {
  @override
  List<Object?> get props => [xmpString, extendedXmpString];

  static GalleryXmp fromList(List<String> xmpStrings) {
    switch (xmpStrings.length) {
      case 0:
        return const GalleryXmp(xmpString: null);
      case 1:
        return GalleryXmp(xmpString: xmpStrings.single);
      default:
        final byExtending = groupBy<String, bool>(xmpStrings, (v) => v.contains(':HasExtendedXMP='));
        final extending = byExtending[true] ?? [];
        final extension = byExtending[false] ?? [];
        if (extending.length == 1 && extension.length == 1) {
          return GalleryXmp(
            xmpString: extending.single,
            extendedXmpString: extension.single,
          );
        }

        // take the first XMP and ignore the rest when the file is weirdly constructed
        debugPrint('warning: entry has ${xmpStrings.length} XMP directories, xmpStrings=$xmpStrings');
        return GalleryXmp(xmpString: xmpStrings.firstOrNull);
    }
  }
}
