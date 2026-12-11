import 'dart:async';

import 'package:gallery/app/helpers/convert/convert.dart';
import 'package:gallery/app/models/entry/entry.dart';
import 'package:gallery/app/models/entry/extensions/keys.dart';
import 'package:gallery/app/models/entry/extensions/multipage.dart';
import 'package:gallery/app/models/entry/extensions/props.dart';
import 'package:gallery/app/models/media/geotiff.dart';
import 'package:gallery/app/models/media/panorama.dart';
import 'package:gallery/app/models/metadata/overlay.dart';
import 'package:gallery/app/models/multipage.dart';
import 'package:gallery/app/services/common/channel.dart';
import 'package:gallery/app/services/common/service_policy.dart';
import 'package:gallery/app/services/common/services.dart';
import 'package:gallery/app/services/metadata/xmp.dart';
import 'package:gallery/app/utils/time_utils.dart';
import 'package:model/model.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

abstract class MetadataFetchService {
  Future<Map> getContentCredentials(GalleryEntry entry);

  // returns Map<Map<Key, Value>> (map of directories, each directory being a map of metadata label and value description)
  Future<Map> getAllMetadata(GalleryEntry entry);

  Future<Map?> getCatalogMetadata(GalleryEntry entry, {bool background = false});

  Future<OverlayMetadata> getOverlayMetadata(GalleryEntry entry, Set<MetadataSyntheticField> fields);

  Future<GeoTiffInfo?> getGeoTiffInfo(GalleryEntry entry);

  Future<MultiPageInfo?> getMultiPageInfo(GalleryEntry entry);

  Future<PanoramaInfo?> getPanoramaInfo(GalleryEntry entry);

  Future<List<Map<String, dynamic>>?> getIptc(GalleryEntry entry);

  Future<GalleryXmp?> getXmp(GalleryEntry entry);

  Future<bool> hasContentResolverProp(String prop);

  Future<String?> getContentResolverProp(GalleryEntry entry, String prop);

  Future<(DateTime?, int?)> getDate(GalleryEntry entry, MetadataField field);

  Future<Map<String, Object?>> getFields(GalleryEntry entry, Set<MetadataField> fields);
}

class PlatformMetadataFetchService implements MetadataFetchService {
  static const _channel = GalleryMethodChannel(GalleryChannels.metadataFetch);

  @override
  Future<Map> getContentCredentials(GalleryEntry entry) async {
    try {
      final result = await _channel.invokeMethod('getContentCredentials', <String, Object?>{
        ...entry.toPlatformContentAddress(),
      });
      if (result != null) return result as Map;
    } on PlatformException catch (e, stack) {
      await _processPlatformException(entry, e, stack);
    }
    return {};
  }

  @override
  Future<Map> getAllMetadata(GalleryEntry entry) async {
    if (entry.isSvg) return {};

    try {
      final result = await _channel.invokeMethod('getAllMetadata', <String, Object?>{
        ...entry.toPlatformContentAddress(),
      });
      if (result != null) return result as Map;
    } on PlatformException catch (e, stack) {
      await _processPlatformException(entry, e, stack);
    }
    return {};
  }

  @override
  Future<Map?> getCatalogMetadata(GalleryEntry entry, {bool background = false}) async {
    if (entry.isSvg) return null;

    if (!kReleaseMode) {
      // useful to track a specific file triggering a crash
      await localMediaDb.addDebugLog('${DateTime.now().toIso8601String()} getCatalogMetadata mimeType=${entry.mimeType} size=${entry.sizeBytes} path=${entry.storagePath ?? entry.uri}');
    }

    Future<Map?> call() async {
      try {
        // returns map with:
        // 'mimeType': MIME type as reported by metadata extractors, not Media Store (string)
        // 'dateMillis': date taken in milliseconds since Epoch (long)
        // 'timeZoneOffsetMinutes': offset in minutes of the time zone used for the date returned in `dateMillis` (int)
        // 'flags':
        // \ 'isAnimated': animated avif/gif/png/webp
        // \ 'isFlipped': flipped according to EXIF orientation
        // \ 'isGeotiff': TIFF with GeoTIFF metadata
        // \ 'is360': image/video
        // \ 'isMultiPage': contains multiple images/videos
        // \ 'isMotionPhoto': jpeg/heic with trailing video
        // \ 'isHdr': image/video
        // \ 'isSlowMotion': video with different capture/playback rates
        // \ 'c2paValidity': present/valid/trusted states of embedded C2PA credentials
        // 'latitude': latitude (double)
        // 'longitude': longitude (double)
        // 'rating': rating in [-1,5] (int)
        // 'rotationDegrees': rotation degrees according to EXIF orientation or other metadata (int)
        // 'xmpSubjects': ';' separated XMP subjects (string)
        // 'xmpTitle': XMP title (string)
        final result = await _channel.invokeMethod('getCatalogMetadata', <String, Object?>{
          ...entry.toPlatformContentAddress(),
        }).timeout(
          const Duration(seconds: 20),
          onTimeout: () {
            debugPrint('getCatalogMetadata timed out for mime=${entry.mimeType} path=${entry.path} uri=${entry.uri}');
            throw TimeoutException('getCatalogMetadata');
          },
        ) as Map;
        result[EntryFields.id] = entry.id;
        GalleryEntry.normalizeMimeTypeFields(result);
        return result;
      } on TimeoutException {
        return null;
      } on PlatformException catch (e, stack) {
        await _processPlatformException(entry, e, stack);
      }
      return null;
    }

    if (background) {
      return platformServicePolicy.call(call, priority: ServiceCallPriority.getMetadata);
    } else {
      return call();
    }
  }

  @override
  Future<OverlayMetadata> getOverlayMetadata(GalleryEntry entry, Set<MetadataSyntheticField> fields) async {
    if (fields.isNotEmpty && !entry.isSvg) {
      try {
        // returns fields on demand, with various value types:
        // 'aperture' (double),
        // 'description' (string)
        // 'exposureTime' (string),
        // 'focalLength' (double),
        // 'iso' (int),
        final result = await _channel.invokeMethod('getOverlayMetadata', <String, Object?>{
          ...entry.toPlatformContentAddress(),
          'fields': fields.map((v) => v.toPlatform).toList(),
        }) as Map;
        return OverlayMetadata.fromMap(result);
      } on PlatformException catch (e, stack) {
        await _processPlatformException(entry, e, stack);
      }
    }
    return const OverlayMetadata();
  }

  @override
  Future<GeoTiffInfo?> getGeoTiffInfo(GalleryEntry entry) async {
    try {
      final result = await _channel.invokeMethod('getGeoTiffInfo', <String, Object?>{
        ...entry.toPlatformContentAddress(),
      }) as Map;
      return GeoTiffInfo.fromMap(result);
    } on PlatformException catch (e, stack) {
      await _processPlatformException(entry, e, stack);
    }
    return null;
  }

  @override
  Future<MultiPageInfo?> getMultiPageInfo(GalleryEntry entry) async {
    try {
      final result = await _channel.invokeMethod('getMultiPageInfo', <String, Object?>{
        ...entry.toPlatformContentAddress(),
        'isMotionPhoto': entry.isMotionPhoto,
      });
      final pageMaps = ((result as List?) ?? []).cast<Map>();
      if (entry.isMotionPhoto && pageMaps.isNotEmpty) {
        final imagePage = pageMaps[0];
        imagePage[EntryFields.width] = entry.width;
        imagePage[EntryFields.height] = entry.height;
        imagePage[EntryFields.rotationDegrees] = entry.rotationDegrees;
      }
      pageMaps.forEach(GalleryEntry.normalizeMimeTypeFields);
      return MultiPageInfo.fromPageMaps(entry, pageMaps);
    } on PlatformException catch (e, stack) {
      if (e.code != 'getMultiPageInfo-empty') {
        await _processPlatformException(entry, e, stack);
      }
    }
    return null;
  }

  @override
  Future<PanoramaInfo?> getPanoramaInfo(GalleryEntry entry) async {
    try {
      // returns map with values for:
      // 'croppedAreaLeft' (int), 'croppedAreaTop' (int), 'croppedAreaWidth' (int), 'croppedAreaHeight' (int),
      // 'fullPanoWidth' (int), 'fullPanoHeight' (int)
      final result = await _channel.invokeMethod('getPanoramaInfo', <String, Object?>{
        ...entry.toPlatformContentAddress(),
      }) as Map;
      return PanoramaInfo.fromMap(result);
    } on PlatformException catch (e, stack) {
      await _processPlatformException(entry, e, stack);
    }
    return null;
  }

  @override
  Future<List<Map<String, dynamic>>?> getIptc(GalleryEntry entry) async {
    try {
      final result = await _channel.invokeMethod('getIptc', <String, Object?>{
        ...entry.toPlatformContentAddress(),
      });
      if (result != null) return (result as List).cast<Map>().map((fields) => fields.cast<String, dynamic>()).toList();
    } on PlatformException catch (e) {
      // do not report
      debugPrint('$runtimeType failed to get IPTC for entry=$entry with error=$e');
    }
    return null;
  }

  @override
  Future<GalleryXmp?> getXmp(GalleryEntry entry) async {
    try {
      final result = await _channel.invokeMethod('getXmp', <String, Object?>{
        ...entry.toPlatformContentAddress(),
      });
      if (result != null) return GalleryXmp.fromList((result as List).cast<String>());
    } on PlatformException catch (e, stack) {
      await _processPlatformException(entry, e, stack);
    }
    return null;
  }

  final Map<String, bool> _contentResolverProps = {};

  @override
  Future<bool> hasContentResolverProp(String prop) async {
    var exists = _contentResolverProps[prop];
    if (exists != null) return SynchronousFuture(exists);

    try {
      exists = await _channel.invokeMethod('hasContentResolverProp', <String, Object?>{
        'prop': prop,
      });
    } on PlatformException catch (e, stack) {
      await reportService.recordError(e, stack);
    }
    exists ??= false;
    _contentResolverProps[prop] = exists;
    return exists;
  }

  @override
  Future<String?> getContentResolverProp(GalleryEntry entry, String prop) async {
    try {
      final result = await _channel.invokeMethod('getContentResolverProp', <String, Object?>{
        ...entry.toPlatformContentAddress(),
        'prop': prop,
      });
      if (result != null) return result as String;
    } on PlatformException catch (e, stack) {
      await _processPlatformException(entry, e, stack);
    }
    return null;
  }

  @override
  Future<(DateTime?, int?)> getDate(GalleryEntry entry, MetadataField field) async {
    try {
      final result = await _channel.invokeMethod('getDate', <String, Object?>{
        ...entry.toPlatformContentAddress(),
        'field': field.toPlatform,
      });
      if (result is Map) {
        final fields = result.cast<String, Object?>();
        final dateMillis = fields[EntryFields.dateMillis] as int?;
        final offsetMinutes = fields[EntryFields.timeZoneOffsetMinutes] as int?;
        if (dateMillis != null) {
          return (dateTimeFromMillis(dateMillis, isUtc: false), offsetMinutes);
        }
      }
    } on PlatformException catch (e, stack) {
      await _processPlatformException(entry, e, stack);
    }
    return (null, null);
  }

  @override
  Future<Map<String, Object?>> getFields(GalleryEntry entry, Set<MetadataField> fields) async {
    if (fields.isNotEmpty && !entry.isSvg) {
      try {
        final result = await _channel.invokeMethod('getFields', <String, Object?>{
          ...entry.toPlatformContentAddress(),
          'fields': fields.map((v) => v.toPlatform).toList(),
        });
        if (result is Map) return result.cast<String, Object?>();
      } on PlatformException catch (e, stack) {
        await _processPlatformException(entry, e, stack);
      }
    }
    return {};
  }

  Future<void> _processPlatformException(GalleryEntry entry, PlatformException e, StackTrace stack) async {
    if (entry.isValid) {
      final code = e.code;
      if (code.endsWith('filenotfound')) {
        debugPrint('Unreported `fileNotFound` error with exception=$e');
      } else {
        await reportService.recordError(e, stack);
      }
    }
  }
}
