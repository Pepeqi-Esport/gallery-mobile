import 'dart:async';

import 'package:gallery/app/models/entry/entry.dart';
import 'package:gallery/app/models/multipage.dart';
import 'package:gallery/config/ref/bursts.dart';
import 'package:gallery/app/services/common/services.dart';
import 'package:collection/collection.dart';

extension ExtraGalleryEntryMultipage on GalleryEntry {
  bool get isMultiPage => isStack || ((catalogMetadata?.isMultiPage ?? false) && (isMotionPhoto || !isHdr));

  bool get isStack => stackedEntries?.isNotEmpty == true;

  bool get isMotionPhoto => catalogMetadata?.isMotionPhoto ?? false;

  String? getBurstKey(Iterable<String> patterns) {
    final key = BurstPatterns.getKeyForName(fileNameWithoutExtension, patterns);
    if (key != null) {
      return '$directory/$key';
    } else {
      return null;
    }
  }

  Future<MultiPageInfo?> getMultiPageInfo() async {
    if (isStack) {
      return MultiPageInfo(
        mainEntry: this,
        pages: stackedEntries!
            .mapIndexed(
              (index, entry) => SinglePageInfo(
                index: index,
                pageId: entry.id,
                isDefault: index == 0,
                uri: entry.uri,
                mimeType: entry.mimeType,
                width: entry.width,
                height: entry.height,
                rotationDegrees: entry.rotationDegrees,
                durationMillis: entry.durationMillis,
              ),
            )
            .toList(),
      );
    } else {
      return await metadataFetchService.getMultiPageInfo(this);
    }
  }
}
