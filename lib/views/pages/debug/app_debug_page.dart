import 'dart:async';

import 'package:gallery/app/models/favourites.dart';
import 'package:gallery/app/models/filters/covered/location.dart';
import 'package:gallery/app/models/filters/covered/tag.dart';
import 'package:gallery/app/models/filters/path.dart';
import 'package:gallery/app/models/settings/enums/accessibility_animations.dart';
import 'package:gallery/app/models/settings/settings.dart';
import 'package:gallery/app/models/source/collection_source.dart';
import 'package:gallery/views/components/common/basic/font_size_icon_theme.dart';
import 'package:gallery/views/components/common/basic/popup/menu_row.dart';
import 'package:gallery/views/components/common/basic/scaffold.dart';
import 'package:gallery/views/components/common/behaviour/pop/scope.dart';
import 'package:gallery/views/components/common/behaviour/pop/tv_navigation.dart';
import 'package:gallery/views/components/common/extensions/media_query.dart';
import 'package:gallery/views/pages/debug/app_debug_action.dart';
import 'package:gallery/views/pages/debug/cache.dart';
import 'package:gallery/views/pages/debug/capabilities.dart';
import 'package:gallery/views/pages/debug/colors.dart';
import 'package:gallery/views/pages/debug/database.dart';
import 'package:gallery/views/pages/debug/general.dart';
import 'package:gallery/views/pages/debug/groups.dart';
import 'package:gallery/views/pages/debug/hdr.dart';
import 'package:gallery/views/pages/debug/leaking.dart';
import 'package:gallery/views/pages/debug/media_store_scan_dialog.dart';
import 'package:gallery/views/pages/debug/os_apps.dart';
import 'package:gallery/views/pages/debug/os_codecs.dart';
import 'package:gallery/views/pages/debug/os_paths.dart';
import 'package:gallery/views/pages/debug/os_storage.dart';
import 'package:gallery/views/pages/debug/settings.dart';
import 'package:gallery/views/components/dialogs/app_dialog.dart';
import 'package:gallery/views/pages/filter_grids/countries_page.dart';
import 'package:model/model.dart';
import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class const AppDebugPage({super.key}) extends StatelessWidget {
  static const routeName = '/debug';

  @override
  Widget build(BuildContext context) {
    final animations = context.select<Settings, AccessibilityAnimations>((v) => v.accessibilityAnimations);
    return Directionality(
      textDirection: .ltr,
      child: GalleryScaffold(
        appBar: AppBar(
          title: const Text('Debug'),
          actions: [
            FontSizeIconTheme(
              child: PopupMenuButton<AppDebugAction>(
                // key is expected by test driver
                key: const Key('appbar-menu-button'),
                itemBuilder: (context) => AppDebugAction.values
                    .map(
                      (v) => PopupMenuItem(
                        // key is expected by test driver
                        key: Key('menu-${v.name}'),
                        value: v,
                        child: MenuRow(text: v.name),
                      ),
                    )
                    .toList(),
                onSelected: (action) async {
                  // wait for the popup menu to hide before proceeding with the action
                  await Future.pause(animations.popUpAnimationDelay * timeDilation);
                  unawaited(_onActionSelected(context, action));
                },
                popUpAnimationStyle: animations.popUpAnimationStyle,
              ),
            ),
          ],
        ),
        body: GalleryPopScope(
          handlers: [tvNavigationPopHandler],
          child: SafeArea(
            bottom: false,
            child: Selector<MediaQueryData, double>(
              selector: (context, mq) => mq.safeBottomPadding,
              builder: (context, safeBottomPadding, child) {
                return ListView(
                  padding: const EdgeInsets.all(8) + EdgeInsets.only(bottom: safeBottomPadding),
                  children: const [
                    DebugGeneralSection(),
                    DebugAppDatabaseSection(),
                    DebugCacheSection(),
                    DebugCapabilitiesSection(),
                    DebugColorSection(),
                    DebugHdrSection(),
                    DebugLeakingSection(),
                    DebugSettingsSection(),
                    DebugGroupsSection(),
                    DebugOSAppSection(),
                    DebugOSCodecSection(),
                    DebugOSPathSection(),
                    DebugOSStorageSection(),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _onActionSelected(BuildContext context, AppDebugAction action) async {
    switch (action) {
      case .prepScreenshotThumbnails:
        // get source beforehand, as widget may be unmounted during action handling
        final source = context.read<CollectionSource>();
        settings.changeFilterVisibility(settings.hiddenFilters, true);
        settings.changeFilterVisibility({
          TagFilter('aves-thumbnail', reversed: true),
        }, false);
        await favourites.clear();
        await favourites.add(source.visibleEntries);
      case .prepScreenshotStats:
        settings.changeFilterVisibility(settings.hiddenFilters, true);
        settings.changeFilterVisibility({
          PathFilter('/storage/emulated/0/Pictures/Dev'),
        }, false);
      case .prepScreenshotCountries:
        settings.changeFilterVisibility({
          LocationFilter(LocationLevel.country, 'Belgium;BE'),
          LocationFilter(LocationLevel.country, 'Croatia;HR'),
        }, false);
        await Navigator.maybeOf(context)?.pushAndRemoveUntil(
          MaterialPageRoute(
            settings: const RouteSettings(name: CountryListPage.routeName),
            builder: (context) => const CountryListPage(),
          ),
          (route) => false,
        );
      case .mediaStoreScanDir:
        // scan files copied from test assets
        // we do it via the app instead of broadcasting via ADB
        // because `MEDIA_SCANNER_SCAN_FILE` intent got deprecated in API 29
        await showGalleryDialog<String>(
          context: context,
          builder: (context) => const MediaStoreScanDirDialog(),
        );
      case .greenScreen:
        await Navigator.maybeOf(context)?.push(
          MaterialPageRoute(
            builder: (context) => const Scaffold(
              backgroundColor: Colors.green,
              body: SizedBox(),
            ),
          ),
        );
    }
  }
}
