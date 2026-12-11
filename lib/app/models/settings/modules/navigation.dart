import 'package:gallery/app/models/filters/container/album_group.dart';
import 'package:gallery/app/models/filters/container/dynamic_album.dart';
import 'package:gallery/app/models/filters/filters.dart';
import 'package:gallery/app/models/grouping/common.dart';
import 'package:gallery/app/models/settings/defaults.dart';
import 'package:gallery/views/pages/collection/collection_page.dart';
import 'package:gallery/views/pages/explorer/page.dart';
import 'package:gallery/views/pages/filter_grids/albums_page.dart';
import 'package:gallery/views/pages/filter_grids/tags_page.dart';
import 'package:gallery/views/components/navigation/nav_item.dart';
import 'package:model/model.dart';
import 'package:utils/utils.dart';
import 'package:synchronized/synchronized.dart';

mixin NavigationSettings on SettingsAccess {
  bool get mustBackTwiceToExit => getBool(SettingKeys.mustBackTwiceToExitKey) ?? SettingsDefaults.mustBackTwiceToExit;

  set mustBackTwiceToExit(bool newValue) => set(SettingKeys.mustBackTwiceToExitKey, newValue);

  KeepScreenOn get keepScreenOn => getEnumOrDefault(SettingKeys.keepScreenOnKey, SettingsDefaults.keepScreenOn, KeepScreenOn.values);

  set keepScreenOn(KeepScreenOn newValue) => set(SettingKeys.keepScreenOnKey, newValue.name);

  HomePageSetting get homePage => getEnumOrDefault(SettingKeys.homePageKey, SettingsDefaults.homePage, HomePageSetting.values);

  Set<CollectionFilter> get homeCustomCollection => (getStringList(SettingKeys.homeCustomCollectionKey) ?? []).map(CollectionFilter.fromJson).nonNulls.toSet();

  String? get homeCustomExplorerPath => getString(SettingKeys.homeCustomExplorerPathKey);

  GalleryNavItem get homeNavItem {
    switch (homePage) {
      case .collection:
        return GalleryNavItem(route: CollectionPage.routeName, filters: homeCustomCollection);
      case .albums:
        return const GalleryNavItem(route: AlbumListPage.routeName);
      case .tags:
        return const GalleryNavItem(route: TagListPage.routeName);
      case .explorer:
        return GalleryNavItem(route: ExplorerPage.routeName, path: homeCustomExplorerPath);
    }
  }

  void setHome(
    HomePageSetting homePage, {
    Set<CollectionFilter> customCollection = const {},
    String? customExplorerPath,
  }) {
    set(SettingKeys.homePageKey, homePage.name);
    set(SettingKeys.homeCustomCollectionKey, customCollection.map((filter) => filter.toJsonString()).toList());
    set(SettingKeys.homeCustomExplorerPathKey, customExplorerPath);
  }

  bool get confirmCreateVault => getBool(SettingKeys.confirmCreateVaultKey) ?? SettingsDefaults.confirm;

  set confirmCreateVault(bool newValue) => set(SettingKeys.confirmCreateVaultKey, newValue);

  bool get confirmDeleteForever => getBool(SettingKeys.confirmDeleteForeverKey) ?? SettingsDefaults.confirm;

  set confirmDeleteForever(bool newValue) => set(SettingKeys.confirmDeleteForeverKey, newValue);

  bool get confirmMoveToBin => getBool(SettingKeys.confirmMoveToBinKey) ?? SettingsDefaults.confirm;

  set confirmMoveToBin(bool newValue) => set(SettingKeys.confirmMoveToBinKey, newValue);

  bool get confirmAfterMoveToBin => getBool(SettingKeys.confirmAfterMoveToBinKey) ?? SettingsDefaults.confirm;

  set confirmAfterMoveToBin(bool newValue) => set(SettingKeys.confirmAfterMoveToBinKey, newValue);

  static const _noFilterPlaceholder = '';

  List<CollectionFilter?> get drawerTypeBookmarks => getStringList(SettingKeys.drawerTypeBookmarksKey)?.map((v) {
    if (v == _noFilterPlaceholder) {
      return null;
    } else {
      return CollectionFilter.fromJson(v);
    }
  }).toList() ?? SettingsDefaults.drawerTypeBookmarks;

  set drawerTypeBookmarks(List<CollectionFilter?> newValue) => set(SettingKeys.drawerTypeBookmarksKey, newValue.map((filter) => filter?.toJsonString() ?? _noFilterPlaceholder).toList());

  List<AlbumBaseFilter>? get drawerAlbumBookmarks => getStringList(SettingKeys.drawerAlbumBookmarksKey)?.map(CollectionFilter.fromJson).whereType<AlbumBaseFilter>().toList();

  set drawerAlbumBookmarks(List<AlbumBaseFilter>? newValue) => set(SettingKeys.drawerAlbumBookmarksKey, newValue?.map((filter) => filter.toJsonString()).toList());

  List<String> get drawerPageBookmarks => getStringList(SettingKeys.drawerPageBookmarksKey) ?? SettingsDefaults.drawerPageBookmarks;

  set drawerPageBookmarks(List<String> newValue) => set(SettingKeys.drawerPageBookmarksKey, newValue);

  List<GalleryNavItem> get bottomNavigationActions => getStringList(SettingKeys.bottomNavigationActionsKey)?.map(GalleryNavItem.fromJson).nonNulls.toList() ?? SettingsDefaults.bottomNavigationActions;

  set bottomNavigationActions(List<GalleryNavItem>? newValue) => set(SettingKeys.bottomNavigationActionsKey, newValue?.map((v) => v.toJson()).toList());

  bool get enableBottomNavigationBar => bottomNavigationActions.length >= 2;

  // listening

  final _lockForBookmarks = Lock();

  Future<void> updateBookmarkedDynamicAlbums(Map<DynamicAlbumFilter, DynamicAlbumFilter?> changes) async {
    await _lockForBookmarks.synchronized(() async {
      final _bookmarks = drawerAlbumBookmarks;
      bool changed = false;
      if (_bookmarks != null) {
        changes.forEach((oldFilter, newFilter) {
          if (newFilter != null) {
            changed |= _bookmarks.replace(oldFilter, newFilter);
          } else {
            changed |= _bookmarks.remove(oldFilter);
          }
        });
      }
      if (changed) {
        drawerAlbumBookmarks = _bookmarks;
      }
    });
  }

  Future<void> updateBookmarkedGroup(Uri oldGroupUri, Uri newGroupUri) async {
    await _lockForBookmarks.synchronized(() async {
      final _bookmarks = drawerAlbumBookmarks;
      bool changed = false;
      if (_bookmarks != null) {
        final grouping = FilterGrouping.forUri(oldGroupUri);
        if (grouping != null) {
          final oldFilter = grouping.uriToFilter(oldGroupUri);
          final newFilter = grouping.uriToFilter(newGroupUri);
          if (oldFilter is AlbumBaseFilter && newFilter is AlbumBaseFilter) {
            changed |= _bookmarks.replace(oldFilter, newFilter);
          }
        }
      }
      if (changed) {
        drawerAlbumBookmarks = _bookmarks;
      }
    });
  }
}
