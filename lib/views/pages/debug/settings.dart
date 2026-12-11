import 'package:gallery/app/models/settings/settings.dart';
import 'package:gallery/views/pages/collection/collection_page.dart';
import 'package:gallery/views/components/common/identity/expansion_tile.dart';
import 'package:gallery/views/components/common/identity/highlight_title.dart';
import 'package:gallery/views/pages/filter_grids/albums_page.dart';
import 'package:gallery/views/pages/filter_grids/countries_page.dart';
import 'package:gallery/views/pages/filter_grids/places_page.dart';
import 'package:gallery/views/pages/filter_grids/tags_page.dart';
import 'package:gallery/views/pages/settings/language/locales.dart';
import 'package:gallery/views/pages/viewer/info/common.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class const DebugSettingsSection({super.key}) extends StatefulWidget {
  @override
  State<DebugSettingsSection> createState() => _DebugSettingsSectionState();
}

class _DebugSettingsSectionState extends State<DebugSettingsSection> with AutomaticKeepAliveClientMixin {
  @override
  Widget build(BuildContext context) {
    super.build(context);

    return Consumer<Settings>(
      builder: (context, settings, child) {
        String toMultiline(Iterable? l) {
          if (l != null && l.isNotEmpty) {
            return '\n${l.join('\n')}';
          } else {
            return '$l';
          }
        }
        return GalleryExpansionTile(
          title: 'Settings',
          locale: KnownLocale.english,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: ElevatedButton(
                onPressed: () => settings.reset(includeInternalKeys: true),
                child: const Text('Reset (all store)'),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: ElevatedButton(
                onPressed: () => settings.reset(includeInternalKeys: false),
                child: const Text('Reset (user preferences)'),
              ),
            ),
            SwitchListTile(
              value: settings.hasAcceptedTerms,
              onChanged: (v) => settings.hasAcceptedTerms = v,
              title: const Text('hasAcceptedTerms'),
            ),
            SwitchListTile(
              value: settings.canUseAnalysisService,
              onChanged: (v) => settings.canUseAnalysisService = v,
              title: const Text('canUseAnalysisService'),
            ),
            Padding(
              padding: const EdgeInsets.all(8),
              child: InfoRowGroup(
                info: {
                  'catalogTimeZoneRawOffsetMillis': '${settings.catalogTimeZoneOffsetMillis}',
                  'collectionSelectionQuickActions': '${settings.collectionSelectionQuickActions}',
                  'viewerQuickActions': '${settings.viewerQuickActions}',
                  'pinnedFilters': toMultiline(settings.pinnedFilters),
                  'hiddenFilters': toMultiline(settings.hiddenFilters),
                  'deactivatedHiddenFilters': toMultiline(settings.deactivatedHiddenFilters),
                  'topEntryIds': '${settings.topEntryIds}',
                  'longPressTimeout': '${settings.longPressTimeout}',
                },
              ),
            ),
            const Padding(
              padding: EdgeInsets.all(8),
              child: HighlightTitle(
                title: 'Drawer',
                locale: KnownLocale.english,
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8),
              child: InfoRowGroup(
                info: {
                  'drawerTypeBookmarks': toMultiline(settings.drawerTypeBookmarks),
                  'drawerAlbumBookmarks': toMultiline(settings.drawerAlbumBookmarks),
                  'drawerPageBookmarks': toMultiline(settings.drawerPageBookmarks),
                },
              ),
            ),
            const Padding(
              padding: EdgeInsets.all(8),
              child: HighlightTitle(
                title: 'Groups',
                locale: KnownLocale.english,
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8),
              child: InfoRowGroup(
                info: {
                  'albumGroups': toMultiline(settings.albumGroups.entries),
                  'tagGroups': toMultiline(settings.tagGroups.entries),
                },
              ),
            ),
            const Padding(
              padding: EdgeInsets.all(8),
              child: HighlightTitle(
                title: 'History',
                locale: KnownLocale.english,
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8),
              child: InfoRowGroup(
                info: {
                  'recentSettingKeys': toMultiline(settings.recentSettingKeys),
                  'searchHistory': toMultiline(settings.searchHistory),
                  'recentDestinationAlbums': toMultiline(settings.recentDestinationAlbums),
                  'recentTags': toMultiline(settings.recentTags),
                },
              ),
            ),
            const Padding(
              padding: EdgeInsets.all(8),
              child: HighlightTitle(
                title: 'Locale',
                locale: KnownLocale.english,
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8),
              child: InfoRowGroup(
                info: {
                  'basic': '${settings.basicLocale}',
                  'resolved': '${settings.resolvedLocale}',
                  'aves': '${settings.galleryLocale}',
                  'system': '${WidgetsBinding.instance.platformDispatcher.locales}',
                },
              ),
            ),
            const Padding(
              padding: EdgeInsets.all(8),
              child: HighlightTitle(
                title: 'Map',
                locale: KnownLocale.english,
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8),
              child: InfoRowGroup(
                info: {
                  'mapStyle': '${settings.mapStyle}',
                  'infoMapZoom': '${settings.infoMapZoom}',
                  'customMapStyles': toMultiline(settings.customMapStyles),
                },
              ),
            ),
            const Padding(
              padding: EdgeInsets.all(8),
              child: HighlightTitle(
                title: 'Tile Extent',
                locale: KnownLocale.english,
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8),
              child: InfoRowGroup(
                info: {
                  'collection': '${settings.getTileExtent(CollectionPage.routeName)}',
                  'albums': '${settings.getTileExtent(AlbumListPage.routeName)}',
                  'countries': '${settings.getTileExtent(CountryListPage.routeName)}',
                  'places': '${settings.getTileExtent(PlaceListPage.routeName)}',
                  'tags': '${settings.getTileExtent(TagListPage.routeName)}',
                },
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  bool get wantKeepAlive => true;
}
