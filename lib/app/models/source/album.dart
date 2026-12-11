import 'package:gallery/app/models/entry/entry.dart';
import 'package:gallery/app/models/entry/sort.dart';
import 'package:gallery/app/models/filters/container/album_group.dart';
import 'package:gallery/app/models/filters/container/dynamic_album.dart';
import 'package:gallery/app/models/filters/covered/stored_album.dart';
import 'package:gallery/app/models/settings/settings.dart';
import 'package:gallery/app/models/source/collection_source.dart';
import 'package:gallery/app/models/source/filter_summary.dart';
import 'package:gallery/app/models/vaults/vaults.dart';
import 'package:gallery/app/services/common/services.dart';
import 'package:gallery/app/utils/android_file_utils.dart';
import 'package:gallery/app/helpers/view/view.dart';
import 'package:model/model.dart';
import 'package:collection/collection.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

mixin AlbumMixin on SourceBase {
  final Set<String> _directories = {};
  final Set<String> _newAlbums = {};

  List<String> get rawAlbums => List.unmodifiable(_directories);

  Set<StoredAlbumFilter> getNewAlbumFilters(BuildContext context) => Set.unmodifiable(_newAlbums.map((v) => StoredAlbumFilter(v, getStoredAlbumDisplayName(context, v))));

  int compareAlbumsByPath(String? a, String? b) => compareAsciiUpperCase(a ??= '', b ??= '');

  int compareAlbumsByName(String? a, String? b) {
    a ??= '';
    b ??= '';
    final ua = getStoredAlbumDisplayName(null, a);
    final ub = getStoredAlbumDisplayName(null, b);
    final c = compareAsciiUpperCaseNatural(ua, ub);
    if (c != 0) return c;
    final va = androidFileUtils.getStorageVolume(a)?.path ?? '';
    final vb = androidFileUtils.getStorageVolume(b)?.path ?? '';
    return compareAsciiUpperCaseNatural(va, vb);
  }

  void notifyAlbumsChanged() {
    eventBus.fire(AlbumsChangedEvent());
  }

  void _onAlbumChanged({bool notify = true}) {
    invalidateStoredAlbumDisplayNames();
    if (notify) {
      notifyAlbumsChanged();
    }
  }

  Map<String, GalleryEntry?> getAlbumEntries() {
    final recentByAlbum = <String, GalleryEntry>{};
    for (final entry in visibleEntries) {
      final album = entry.directory;
      if (album == null) continue;
      final current = recentByAlbum[album];
      if (current == null || GalleryEntrySort.compareByDate(entry, current) < 0) {
        recentByAlbum[album] = entry;
      }
    }

    final regularAlbums = <String>[], appAlbums = <String>[], specialAlbums = <String>[];
    for (final album in rawAlbums) {
      switch (androidFileUtils.getAlbumType(album)) {
        case .regular:
          regularAlbums.add(album);
        case .app:
          appAlbums.add(album);
        default:
          specialAlbums.add(album);
      }
    }
    return Map.fromEntries(
      [...specialAlbums, ...appAlbums, ...regularAlbums].map(
        (album) => MapEntry(album, recentByAlbum[album]),
      ),
    );
  }

  void updateDirectories() {
    final filledAlbums = visibleEntries.map((entry) => entry.directory).toSet();
    addDirectories(
      albums: {
        ...filledAlbums,
        ...vaults.all.map((v) => v.path),
      },
    );
    _cleanEmptyAlbums(filledAlbums: filledAlbums);
  }

  void addDirectories({required Set<String?> albums, bool notify = true}) {
    if (!_directories.containsAll(albums)) {
      _directories.addAll(albums.nonNulls);
      _onAlbumChanged(notify: notify);
    }
  }

  void cleanEmptyAlbums([Set<String>? targetAlbums]) {
    _cleanEmptyAlbums(
      filledAlbums: visibleEntries.map((entry) => entry.directory).toSet(),
      targetAlbums: targetAlbums,
    );
  }

  void _cleanEmptyAlbums({
    required Set<String?> filledAlbums,
    Set<String>? targetAlbums,
  }) {
    final pinnedAlbums = settings.pinnedFilters.whereType<StoredAlbumFilter>().map((v) => v.album);
    final removableAlbums = (targetAlbums ?? _directories).where((album) {
      if (filledAlbums.contains(album)) return false;
      if (_newAlbums.contains(album)) return false;
      if (vaults.isVault(album)) return false;
      if (pinnedAlbums.contains(album)) return false;
      return true;
    }).toSet();
    if (removableAlbums.isNotEmpty) {
      _directories.removeAll(removableAlbums);
      _onAlbumChanged();
      invalidateAlbumFilterSummary(directories: removableAlbums);
    }
  }

  // filter summary

  // by filter key
  final Map<String, FilterSummary> _filterSummary = {};

  // Positive stored-album summaries are rebuilt as one batch; absence then means empty.
  bool _storedAlbumSummariesReady = false;

  void invalidateAlbumFilterSummary({
    Set<GalleryEntry>? entries,
    Set<String?>? directories,
    bool notify = true,
  }) {
    if (_filterSummary.isEmpty && !_storedAlbumSummariesReady) return;

    if (entries == null && directories == null) {
      _filterSummary.clear();
      _storedAlbumSummariesReady = false;
    } else {
      // clear entries only for modified album directories
      directories ??= {};
      if (entries != null) {
        directories.addAll(entries.map((entry) => entry.directory).nonNulls);
      }
      directories.nonNulls.map((v) => StoredAlbumFilter(v, null).key).forEach(_filterSummary.remove);
      _storedAlbumSummariesReady = false;

      // clear entries for all dynamic albums and groups
      invalidateDynamicAlbumFilterSummary(notify: false);
      invalidateAlbumGroupFilterSummary(notify: false);
    }
    if (notify) {
      eventBus.fire(StoredAlbumSummaryInvalidatedEvent(directories));
      eventBus.fire(const DynamicAlbumSummaryInvalidatedEvent());
      eventBus.fire(const AlbumGroupSummaryInvalidatedEvent());
    }
  }

  void invalidateDynamicAlbumFilterSummary({bool notify = true}) {
    _filterSummary.removeWhere(_isDynamicAlbumKey);

    if (notify) {
      eventBus.fire(const DynamicAlbumSummaryInvalidatedEvent());
    }
  }

  void invalidateAlbumGroupFilterSummary({bool notify = true}) {
    _filterSummary.removeWhere(_isAlbumGroupKey);

    if (notify) {
      eventBus.fire(const AlbumGroupSummaryInvalidatedEvent());
    }
  }

  bool _isDynamicAlbumKey(String key, _) => key.startsWith('${DynamicAlbumFilter.type}-');

  bool _isAlbumGroupKey(String key, _) => key.startsWith('${AlbumGroupFilter.type}-');

  void _computeStoredAlbumSummaries() {
    final entryCounts = <String, int>{};
    final sizes = <String, int>{};
    final recentEntries = <String, GalleryEntry>{};

    // One pass over visible entries — no global date sort required for stored albums.
    for (final entry in visibleEntries) {
      final album = entry.directory;
      if (album == null) continue;
      entryCounts[album] = (entryCounts[album] ?? 0) + 1;
      sizes[album] = (sizes[album] ?? 0) + (entry.sizeBytes ?? 0);
      final current = recentEntries[album];
      if (current == null || GalleryEntrySort.compareByDate(entry, current) < 0) {
        recentEntries[album] = entry;
      }
    }

    // Cache every known album (including empty) so misses don't re-scan forever.
    for (final album in {...rawAlbums, ...entryCounts.keys}) {
      final key = StoredAlbumFilter(album, null).key;
      _filterSummary[key] = FilterSummary(
        entryCount: entryCounts[album] ?? 0,
        size: sizes[album] ?? 0,
        recentEntry: recentEntries[album],
      );
    }
    _storedAlbumSummariesReady = true;
  }

  FilterSummary _getSummary(AlbumBaseFilter filter) {
    final cached = _filterSummary[filter.key];
    if (cached != null) return cached;

    // Reversed stored albums mean "everything except this album" — keep the generic path.
    if (filter is StoredAlbumFilter && !filter.reversed) {
      if (!_storedAlbumSummariesReady) {
        _computeStoredAlbumSummaries();
      }
      return _filterSummary[filter.key] ?? FilterSummary.empty;
    }

    return _filterSummary.putIfAbsent(filter.key, () => computeFilterSummary(filter));
  }

  /// Prefill album summaries + display names so opening Albums is not a jank spike.
  void warmAlbumFilterSummaries() {
    _computeStoredAlbumSummaries();
    for (final album in rawAlbums) {
      getStoredAlbumDisplayName(null, album);
    }
  }

  void scheduleWarmAlbumFilterSummaries() {
    // Idle priority: avoid competing with the current frame / route transition.
    SchedulerBinding.instance.scheduleTask(() {
      warmAlbumFilterSummaries();
      return null;
    }, Priority.idle);
  }

  int albumEntryCount(AlbumBaseFilter filter) => _getSummary(filter).entryCount;

  int albumSize(AlbumBaseFilter filter) => _getSummary(filter).size;

  GalleryEntry? albumRecentEntry(AlbumBaseFilter filter) => _getSummary(filter).recentEntry;

  // new albums

  void createStoredAlbum(String directory) {
    if (!_directories.contains(directory)) {
      _newAlbums.add(directory);
      addDirectories(albums: {directory});
    }
  }

  void renameNewAlbum(String source, String destination) {
    if (_newAlbums.remove(source)) {
      cleanEmptyAlbums({source});
      createStoredAlbum(destination);
    }
  }

  void forgetNewAlbums(Set<String> directories) {
    _newAlbums.removeAll(directories);
  }

  // display names

  final Map<String, String> _albumDisplayNamesWithContext = {}, _albumDisplayNamesWithoutContext = {};

  void invalidateStoredAlbumDisplayNames() {
    _albumDisplayNamesWithContext.clear();
    _albumDisplayNamesWithoutContext.clear();
  }

  String _computeStoredAlbumDisplayName(BuildContext? context, String dirPath) {
    final separator = pContext.separator;
    assert(!dirPath.endsWith(separator));

    final type = androidFileUtils.getAlbumType(dirPath);
    if (context != null) {
      final name = type.getName(context);
      if (name != null) return name;
    }

    if (type == AlbumType.vault) return pContext.basename(dirPath);

    final dir = androidFileUtils.relativeDirectoryFromPath(dirPath);
    if (dir == null) return dirPath;

    final relativeDir = dir.relativeDir;
    if (relativeDir.isEmpty) {
      final volume = androidFileUtils.getStorageVolume(dirPath)!;
      return volume.getDescription(context);
    }

    String unique(String dirPath, Set<String> others) {
      final parts = pContext.split(dirPath);
      for (var i = parts.length - 1; i > 0; i--) {
        final name = pContext.joinAll(['', ...parts.skip(i)]);
        final testName = '$separator${name.toLowerCase()}';
        if (others.every((item) => !item.endsWith(testName))) return name;
      }
      return dirPath;
    }

    final otherAlbumsOnDevice = _directories.nonNulls.where((item) => item != dirPath).map((v) => v.toLowerCase()).toSet();
    final uniqueNameInDevice = unique(dirPath, otherAlbumsOnDevice);
    if (uniqueNameInDevice.length <= relativeDir.length) {
      return uniqueNameInDevice;
    }

    final volumePath = dir.volumePath.toLowerCase();
    String trimVolumePath(String? path) => path!.substring(dir.volumePath.length);
    final otherAlbumsOnVolume = otherAlbumsOnDevice.where((path) => path.startsWith(volumePath)).map(trimVolumePath).toSet();
    final uniqueNameInVolume = unique(trimVolumePath(dirPath), otherAlbumsOnVolume);
    final volume = androidFileUtils.getStorageVolume(dirPath)!;
    if (volume.isPrimary) {
      return uniqueNameInVolume;
    } else {
      return '$uniqueNameInVolume (${volume.getDescription(context)})';
    }
  }

  String getStoredAlbumDisplayName(BuildContext? context, String dirPath) {
    final Map<String, String> conditionalValue;
    if (context != null) {
      conditionalValue = _albumDisplayNamesWithContext;
    } else {
      conditionalValue = _albumDisplayNamesWithoutContext;
    }
    final names = (conditionalValue);
    return names.putIfAbsent(dirPath, () => _computeStoredAlbumDisplayName(context, dirPath));
  }
}

class AlbumsChangedEvent;

class const DynamicAlbumSummaryInvalidatedEvent();

class const AlbumGroupSummaryInvalidatedEvent();

class const StoredAlbumSummaryInvalidatedEvent(final Set<String?>? directories);
