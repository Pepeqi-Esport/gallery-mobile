import 'package:gallery/app/models/filters/container/album_group.dart';
import 'package:gallery/app/models/filters/filters.dart';
import 'package:gallery/app/models/filters/mime.dart';
import 'package:gallery/app/models/filters/recent.dart';
import 'package:gallery/app/models/filters/trash.dart';
import 'package:gallery/app/models/settings/settings.dart';
import 'package:gallery/config/ref/mime_types.dart';
import 'package:gallery/views/components/common/basic/scaffold.dart';
import 'package:gallery/views/components/common/extensions/build_context.dart';
import 'package:gallery/views/components/common/search/page.dart';
import 'package:gallery/views/pages/explorer/page.dart';
import 'package:gallery/views/pages/filter_grids/albums_page.dart';
import 'package:gallery/views/pages/filter_grids/countries_page.dart';
import 'package:gallery/views/pages/filter_grids/places_page.dart';
import 'package:gallery/views/pages/filter_grids/tags_page.dart';
import 'package:gallery/views/components/navigation/drawer/app_drawer.dart';
import 'package:gallery/views/components/navigation/drawer/tile.dart';
import 'package:gallery/views/pages/search/collection_search_delegate.dart';
import 'package:gallery/views/pages/settings/navigation/drawer_tab_albums.dart';
import 'package:gallery/views/pages/settings/navigation/drawer_tab_fixed.dart';
import 'package:model/model.dart';
import 'package:material_ui/material_ui.dart';

class NavigationDrawerEditorPage extends StatefulWidget {
  static const routeName = '/settings/navigation/drawer';

  static const List<String> settingKeys = [
    SettingKeys.drawerTypeBookmarksKey,
    SettingKeys.drawerAlbumBookmarksKey,
    SettingKeys.drawerPageBookmarksKey,
  ];

  static final List<CollectionFilter?> collectionFilterOptions = [
    null,
    RecentlyAddedFilter.instance,
    TrashFilter.instance,
    ...CollectionSearchDelegate.typeFilters,
    MimeFilter(MimeTypes.svg),
  ];
  static const List<String> pageOptions = [
    AlbumListPage.routeName,
    CountryListPage.routeName,
    PlaceListPage.routeName,
    TagListPage.routeName,
    ExplorerPage.routeName,
    SearchPage.routeName,
  ];

  const new({super.key});

  @override
  State<NavigationDrawerEditorPage> createState() => _NavigationDrawerEditorPageState();
}

class _NavigationDrawerEditorPageState extends State<NavigationDrawerEditorPage> {
  final List<CollectionFilter?> _typeItems = [];
  final Set<CollectionFilter?> _visibleTypes = {};
  final List<AlbumBaseFilter> _albumItems = [];
  final List<String> _pageItems = [];
  final Set<String> _visiblePages = {};

  @override
  void initState() {
    super.initState();
    final userTypeLinks = settings.drawerTypeBookmarks;
    _visibleTypes.addAll(userTypeLinks);
    _typeItems.addAll(userTypeLinks);
    _typeItems.addAll(NavigationDrawerEditorPage.collectionFilterOptions.where((v) => !userTypeLinks.contains(v) && v != TrashFilter.instance));

    final userPageLinks = settings.drawerPageBookmarks;
    _visiblePages.addAll(userPageLinks);
    _pageItems.addAll(userPageLinks);
    _pageItems.addAll(NavigationDrawerEditorPage.pageOptions.where((v) => !userPageLinks.contains(v)));

    WidgetsBinding.instance.addPostFrameCallback((_) {
      // delayed as `context` should not be used within `initState`
      _albumItems.addAll(AppDrawer.effectiveAlbumBookmarks(context));
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tabs = <(Tab, Widget)>[
      (
        Tab(text: l10n.settingsNavigationDrawerTabTypes),
        DrawerFixedListTab<CollectionFilter?>(
          items: _typeItems,
          visibleItems: _visibleTypes,
          leading: (item) => DrawerFilterIcon(filter: item),
          title: (item) => DrawerFilterTitle(filter: item),
        ),
      ),
      (
        Tab(text: l10n.settingsNavigationDrawerTabAlbums),
        DrawerAlbumTab(
          items: _albumItems,
        ),
      ),
      (
        Tab(text: l10n.settingsNavigationDrawerTabPages),
        DrawerFixedListTab<String>(
          items: _pageItems,
          visibleItems: _visiblePages,
          leading: (item) => DrawerPageIcon(route: item),
          title: (item) => DrawerPageTitle(route: item),
        ),
      ),
    ];

    return DefaultTabController(
      length: tabs.length,
      child: GalleryScaffold(
        appBar: AppBar(
          automaticallyImplyLeading: !settings.useTvLayout,
          title: Text(l10n.settingsNavigationDrawerEditorPageTitle),
          bottom: TabBar(
            tabs: tabs.map((t) => t.$1).toList(),
          ),
        ),
        body: PopScope(
          onPopInvokedWithResult: (didPop, result) {
            settings.drawerTypeBookmarks = _typeItems.where(_visibleTypes.contains).toList();
            settings.drawerAlbumBookmarks = _albumItems;
            settings.drawerPageBookmarks = _pageItems.where(_visiblePages.contains).toList();
          },
          child: SafeArea(
            bottom: false,
            child: TabBarView(
              children: tabs.map((t) => t.$2).toList(),
            ),
          ),
        ),
      ),
    );
  }
}
