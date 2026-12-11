import 'package:gallery/app/models/entry/entry.dart';
import 'package:gallery/app/services/common/channel.dart';
import 'package:gallery/app/services/common/services.dart';
import 'package:gallery/config/theme/text.dart';
import 'package:flutter/services.dart';

abstract class EmbeddedDataService {
  Future<Map> extractC2paResource(GalleryEntry entry, String dataUri);

  Future<Map> extractExifThumbnail(GalleryEntry entry);

  Future<Map> extractGoogleDeviceItem(GalleryEntry entry, String dataUri);

  Future<Map> extractMotionPhotoImage(GalleryEntry entry);

  Future<Map> extractMotionPhotoVideo(GalleryEntry entry);

  Future<Map> extractJpegMpfItem(GalleryEntry entry, int index);

  Future<Map> extractVideoEmbeddedPicture(GalleryEntry entry);

  Future<Map> extractXmpDataProp(GalleryEntry entry, List<Object?>? propPath, String? propMimeType);
}

class PlatformEmbeddedDataService implements EmbeddedDataService {
  static const _platform = GalleryMethodChannel('codenameryuu.gallery/embedded');

  @override
  Future<Map> extractC2paResource(GalleryEntry entry, String dataUri) async {
    try {
      final result = await _platform.invokeMethod('extractC2paResource', <String, Object?>{
        ...entry.toPlatformContentAddress(),
        'displayName': ['${entry.bestTitle}', dataUri].join(AText.separator),
        'dataUri': dataUri,
      });
      if (result != null) return result as Map;
    } on PlatformException catch (e, stack) {
      await reportService.recordError(e, stack);
    }
    return {};
  }

  @override
  Future<Map> extractExifThumbnail(GalleryEntry entry) async {
    try {
      final result = await _platform.invokeMethod('extractExifThumbnail', <String, Object?>{
        ...entry.toPlatformContentAddress(),
        'displayName': ['${entry.bestTitle}', 'Exif thumbnail'].join(AText.separator),
      });
      if (result != null) return result as Map;
    } on PlatformException catch (e, stack) {
      await reportService.recordError(e, stack);
    }
    return {};
  }

  @override
  Future<Map> extractGoogleDeviceItem(GalleryEntry entry, String dataUri) async {
    try {
      final result = await _platform.invokeMethod('extractGoogleDeviceItem', <String, Object?>{
        ...entry.toPlatformContentAddress(),
        'displayName': ['${entry.bestTitle}', dataUri].join(AText.separator),
        'dataUri': dataUri,
      });
      if (result != null) return result as Map;
    } on PlatformException catch (e, stack) {
      await reportService.recordError(e, stack);
    }
    return {};
  }

  @override
  Future<Map> extractMotionPhotoImage(GalleryEntry entry) async {
    try {
      final result = await _platform.invokeMethod('extractMotionPhotoImage', <String, Object?>{
        ...entry.toPlatformContentAddress(),
        'displayName': ['${entry.bestTitle}', 'Image'].join(AText.separator),
      });
      if (result != null) return result as Map;
    } on PlatformException catch (e, stack) {
      await reportService.recordError(e, stack);
    }
    return {};
  }

  @override
  Future<Map> extractMotionPhotoVideo(GalleryEntry entry) async {
    try {
      final result = await _platform.invokeMethod('extractMotionPhotoVideo', <String, Object?>{
        ...entry.toPlatformContentAddress(),
        'displayName': ['${entry.bestTitle}', 'Video'].join(AText.separator),
      });
      if (result != null) return result as Map;
    } on PlatformException catch (e, stack) {
      await reportService.recordError(e, stack);
    }
    return {};
  }

  @override
  Future<Map> extractJpegMpfItem(GalleryEntry entry, int id) async {
    try {
      final result = await _platform.invokeMethod('extractJpegMpfItem', <String, Object?>{
        ...entry.toPlatformContentAddress(),
        'displayName': ['${entry.bestTitle}', 'MPF #$id'].join(AText.separator),
        'id': id,
      });
      if (result != null) return result as Map;
    } on PlatformException catch (e, stack) {
      await reportService.recordError(e, stack);
    }
    return {};
  }

  @override
  Future<Map> extractVideoEmbeddedPicture(GalleryEntry entry) async {
    try {
      final result = await _platform.invokeMethod('extractVideoEmbeddedPicture', <String, Object?>{
        ...entry.toPlatformContentAddress(),
        'displayName': ['${entry.bestTitle}', 'Cover'].join(AText.separator),
      });
      if (result != null) return result as Map;
    } on PlatformException catch (e, stack) {
      await reportService.recordError(e, stack);
    }
    return {};
  }

  // `propPath` is a list of path segments, each segment can be:
  // - a pair of strings: for a namespace and property name
  // - an integer: for an array index
  @override
  Future<Map> extractXmpDataProp(GalleryEntry entry, List<Object?>? propPath, String? propMimeType) async {
    try {
      final result = await _platform.invokeMethod('extractXmpDataProp', <String, Object?>{
        ...entry.toPlatformContentAddress(),
        'displayName': ['${entry.bestTitle}', '$propPath'].join(AText.separator),
        'propPath': propPath,
        'propMimeType': propMimeType,
      });
      if (result != null) return result as Map;
    } on PlatformException catch (e, stack) {
      await reportService.recordError(e, stack);
    }
    return {};
  }
}
