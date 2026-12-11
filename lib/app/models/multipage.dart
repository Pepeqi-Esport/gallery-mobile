import 'package:gallery/app/models/entry/entry.dart';
import 'package:gallery/app/models/metadata/trash.dart';
import 'package:gallery/app/models/entry/extensions/keys.dart';
import 'package:gallery/app/models/entry/extensions/multipage.dart';
import 'package:gallery/config/ref/mime_types.dart';
import 'package:gallery/app/services/common/services.dart';
import 'package:collection/collection.dart';
import 'package:flutter/foundation.dart';
import 'package:leak_tracker/leak_tracker.dart';

class MultiPageInfo {
  final GalleryEntry mainEntry;
  final List<SinglePageInfo> _pages;
  final Map<SinglePageInfo, GalleryEntry> _pageEntries = {};
  final Set<GalleryEntry> _transientEntries = <GalleryEntry>{};

  int get pageCount => _pages.length;

  new({
    required this.mainEntry,
    required List<SinglePageInfo> pages,
  }) : _pages = pages {
    if (kFlutterMemoryAllocationsEnabled) {
      LeakTracking.dispatchObjectCreated(
        library: 'gallery',
        className: '$MultiPageInfo',
        object: this,
      );
    }
    if (_pages.isNotEmpty) {
      _pages.sort();
      // make sure there is a page marked as default
      if (defaultPage == null) {
        final firstPage = _pages.removeAt(0);
        _pages.insert(0, firstPage.copyWith(isDefault: true));
      }

      final stackedEntries = mainEntry.stackedEntries;
      if (stackedEntries != null) {
        _pageEntries.addEntries(
          pages.map((pageInfo) {
            final pageEntry = stackedEntries.firstWhere((entry) => entry.uri == pageInfo.uri);
            return MapEntry(pageInfo, pageEntry);
          }),
        );
      }
    }
  }

  void dispose() {
    if (kFlutterMemoryAllocationsEnabled) {
      LeakTracking.dispatchObjectDisposed(object: this);
    }
    _transientEntries.forEach((entry) => entry.dispose());
  }

  factory fromPageMaps(GalleryEntry mainEntry, List<Map> pageMaps) {
    return MultiPageInfo(
      mainEntry: mainEntry,
      pages: pageMaps.map(SinglePageInfo.fromMap).toList(),
    );
  }

  SinglePageInfo? get defaultPage => _pages.firstWhereOrNull((page) => page.isDefault);

  SinglePageInfo? getById(int? pageId) => _pages.firstWhereOrNull((page) => page.pageId == pageId);

  SinglePageInfo? getByIndex(int? pageIndex) => _pages.firstWhereOrNull((page) => page.index == pageIndex);

  GalleryEntry getPageEntryByIndex(int? pageIndex) => _getPageEntry(getByIndex(pageIndex));

  GalleryEntry _getPageEntry(SinglePageInfo? pageInfo) {
    if (pageInfo != null) {
      return _pageEntries.putIfAbsent(pageInfo, () => _createPageEntry(pageInfo));
    } else {
      return mainEntry;
    }
  }

  Set<GalleryEntry> get videoPageEntries => _pages.where((page) => page.isVideo).map(_getPageEntry).toSet();

  List<GalleryEntry> get exportEntries => _pages.map((pageInfo) => _createPageEntry(pageInfo, eraseDefaultPageId: false)).toList();

  Future<void> extractMotionPhotoVideo() async {
    final videoPage = _pages.firstWhereOrNull((page) => page.isVideo);
    if (videoPage != null && videoPage.uri == null) {
      final fields = await embeddedDataService.extractMotionPhotoVideo(mainEntry);
      if (fields.containsKey(EntryFields.uri)) {
        final pageIndex = _pages.indexOf(videoPage);
        _pages.removeAt(pageIndex);
        _pages.insert(
          pageIndex,
          videoPage.copyWith(
            uri: fields[EntryFields.uri] as String?,
            // the initial fake page may contain inaccurate values for the following fields
            // so we override them with values from the extracted standalone video
            rotationDegrees: fields[EntryFields.rotationDegrees] as int?,
            durationMillis: fields[EntryFields.durationMillis] as int?,
          ),
        );
        _pageEntries.remove(videoPage);
      }
    }
  }

  GalleryEntry _createPageEntry(SinglePageInfo pageInfo, {bool eraseDefaultPageId = true}) {
    // do not provide the page ID for the default page,
    // so that we can treat this page like the main entry
    // and retrieve cached images for it
    final int? pageId;
    if (eraseDefaultPageId && pageInfo.isDefault) {
      pageId = null;
    } else {
      pageId = pageInfo.pageId;
    }

    // dynamically extracted video is not in the trash like the original motion photo
    final bool trashed;
    if ((mainEntry.isMotionPhoto && pageInfo.isVideo)) {
      trashed = false;
    } else {
      trashed = mainEntry.trashed;
    }

    final TrashDetails? conditionalValue;
    if (trashed) {
      conditionalValue = mainEntry.trashDetails;
    } else {
      conditionalValue = null;
    }
    final pageEntry =
        mainEntry.copyWith(
            uri: pageInfo.uri,
            pageId: pageId,
            mimeType: pageInfo.mimeType,
            width: pageInfo.width,
            height: pageInfo.height,
            rotationDegrees: pageInfo.rotationDegrees,
            durationMillis: pageInfo.durationMillis,
            trashed: trashed,
          )
          ..catalogMetadata = mainEntry.catalogMetadata?.copyWith(
            isMultiPage: false,
          )
          ..addressDetails = mainEntry.addressDetails?.copyWith()
          ..trashDetails = conditionalValue;
    _transientEntries.add(pageEntry);
    return pageEntry;
  }

  @override
  String toString() => '$runtimeType#${shortHash(this)}{mainEntry=$mainEntry, pages=$_pages}';
}

class const SinglePageInfo({
  required final int index,
  required final int pageId,
  required final bool isDefault,
  final String? uri,
  required final String mimeType,
  required final int width,
  required final int height,
  final int? rotationDegrees,
  final int? durationMillis,
}) implements Comparable<SinglePageInfo> {
  SinglePageInfo copyWith({
    bool? isDefault,
    String? uri,
    int? rotationDegrees,
    int? durationMillis,
  }) {
    return SinglePageInfo(
      index: index,
      pageId: pageId,
      isDefault: isDefault ?? this.isDefault,
      uri: uri ?? this.uri,
      mimeType: mimeType,
      width: width,
      height: height,
      rotationDegrees: rotationDegrees ?? this.rotationDegrees,
      durationMillis: durationMillis ?? this.durationMillis,
    );
  }

  factory fromMap(Map map) {
    final index = map['page'] as int;
    return SinglePageInfo(
      index: index,
      pageId: index,
      isDefault: map['isDefault'] as bool? ?? false,
      mimeType: map['mimeType'] as String,
      width: map['width'] as int? ?? 0,
      height: map['height'] as int? ?? 0,
      rotationDegrees: map['rotationDegrees'] as int?,
      durationMillis: map['durationMillis'] as int?,
    );
  }

  bool get isVideo => MimeTypes.isVideo(mimeType);

  @override
  String toString() => '$runtimeType#${shortHash(this)}{index=$index, pageId=$pageId, isDefault=$isDefault, uri=$uri, mimeType=$mimeType, width=$width, height=$height, rotationDegrees=$rotationDegrees, durationMillis=$durationMillis}';

  @override
  int compareTo(SinglePageInfo other) => index.compareTo(other.index);
}
