import 'dart:math';

import 'package:gallery/app/providers/image/full_image_provider.dart';
import 'package:gallery/app/providers/image/region_provider.dart';
import 'package:gallery/app/providers/image/thumbnail_provider.dart';
import 'package:gallery/app/models/entry/cache.dart';
import 'package:gallery/app/models/entry/entry.dart';
import 'package:gallery/app/models/entry/extensions/props.dart';
import 'package:gallery/app/models/settings/settings.dart';
import 'package:model/model.dart';
import 'package:utils/utils.dart';
import 'package:collection/collection.dart';
import 'package:flutter/painting.dart';

extension ExtraGalleryEntryImages on GalleryEntry {
  bool isThumbnailReady({double extent = 0}) => _isReady(_getThumbnailProviderKey(extent));

  ThumbnailProvider getThumbnail({double extent = 0}) {
    return ThumbnailProvider(_getThumbnailProviderKey(extent));
  }

  ThumbnailProviderKey _getThumbnailProviderKey(double extent) {
    final List<VideoThumbnailMethod>? videoThumbnailMethodsValue;
    if (isVideo) {
      videoThumbnailMethodsValue = settings.videoThumbnailMethods;
    } else {
      videoThumbnailMethodsValue = null;
    }
    final key = ThumbnailProviderKey(
      uri: uri,
      mimeType: mimeType,
      pageId: pageId,
      rotationDegrees: rotationDegrees,
      isFlipped: isFlipped,
      dateModifiedMillis: dateModifiedMillis ?? -1,
      extent: extent.roundToDouble(),
      videoThumbnailMethods: videoThumbnailMethodsValue,
    );
    EntryCache.registerKey(key);
    return key;
  }

  RegionProvider getRegion({int sampleSize = 1, double scale = 1, required Rectangle<num> region}) {
    final key = RegionProviderKey(
      uri: uri,
      mimeType: mimeType,
      pageId: pageId,
      sizeBytes: sizeBytes,
      rotationDegrees: rotationDegrees,
      isFlipped: isFlipped,
      sampleSize: sampleSize,
      regionRect: Rectangle(
        (region.left * scale).round(),
        (region.top * scale).round(),
        (region.width * scale).round(),
        (region.height * scale).round(),
      ),
      imageSize: Size((width * scale).toDouble(), (height * scale).toDouble()),
    );
    EntryCache.registerKey(key);
    return RegionProvider(key);
  }

  Rectangle<double> get fullImageRegion => Rectangle<double>(.0, .0, width.toDouble(), height.toDouble());

  FullImage getFullImage() {
    final List<VideoThumbnailMethod>? videoThumbnailMethodsValue2;
    if (isVideo) {
      videoThumbnailMethodsValue2 = settings.videoThumbnailMethods;
    } else {
      videoThumbnailMethodsValue2 = null;
    }
    var key = FullImage(
      uri: uri,
      mimeType: mimeType,
      pageId: pageId,
      rotationDegrees: rotationDegrees,
      isFlipped: isFlipped,
      isAnimated: isAnimated,
      sizeBytes: sizeBytes,
      videoThumbnailMethods: videoThumbnailMethodsValue2,
    );
    EntryCache.registerKey(key);
    return key;
  }

  bool _isReady(Object providerKey) => imageCache.statusForKey(providerKey).keepAlive;

  List<ThumbnailProvider> get cachedThumbnails => EntryCache.getThumbnailProviderKeys(uri).where(_isReady).map(ThumbnailProvider.new).toList();

  ThumbnailProvider get bestCachedThumbnail => cachedThumbnails.firstOrNull ?? getThumbnail();

  static int sampleSizeForScale({
    required double magnifierScale,
    required double devicePixelRatio,
  }) {
    var sample = 0;
    if (0 < magnifierScale && magnifierScale < 1) {
      sample = highestPowerOf2(1 / (magnifierScale * devicePixelRatio));
    }
    return max<int>(1, sample);
  }
}
