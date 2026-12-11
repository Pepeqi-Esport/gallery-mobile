import 'package:gallery/app/models/filters/favourite.dart';
import 'package:gallery/app/models/filters/filters.dart';
import 'package:gallery/app/models/filters/mime.dart';
import 'package:gallery/app/models/filters/type.dart';
import 'package:gallery/config/theme/icons.dart';
import 'package:gallery/views/pages/about/about_page.dart';
import 'package:gallery/views/components/common/extensions/build_context.dart';
import 'package:gallery/views/components/common/search/page.dart';
import 'package:gallery/views/pages/debug/app_debug_page.dart';
import 'package:gallery/views/pages/explorer/page.dart';
import 'package:gallery/views/pages/filter_grids/albums_page.dart';
import 'package:gallery/views/pages/filter_grids/countries_page.dart';
import 'package:gallery/views/pages/filter_grids/places_page.dart';
import 'package:gallery/views/pages/filter_grids/tags_page.dart';
import 'package:gallery/views/pages/home/home_page.dart';
import 'package:gallery/views/pages/settings/settings_page.dart';
import 'package:material_ui/material_ui.dart';

class NavigationDisplay {
  static String getFilterTitle(BuildContext context, CollectionFilter? filter) {
    final l10n = context.l10n;
    if (filter == null) return l10n.drawerCollectionAll;
    if (filter == FavouriteFilter.instance) return l10n.drawerCollectionFavourites;
    if (filter == MimeFilter.image) return l10n.drawerCollectionImages;
    if (filter == MimeFilter.video) return l10n.drawerCollectionVideos;
    if (filter == TypeFilter.animated) return l10n.drawerCollectionAnimated;
    if (filter == TypeFilter.motionPhoto) return l10n.drawerCollectionMotionPhotos;
    if (filter == TypeFilter.panorama) return l10n.drawerCollectionPanoramas;
    if (filter == TypeFilter.raw) return l10n.drawerCollectionRaws;
    if (filter == TypeFilter.slowMotion) return l10n.drawerCollectionSlowMotionVideos;
    if (filter == TypeFilter.sphericalVideo) return l10n.drawerCollectionSphericalVideos;
    return filter.getLabel(context);
  }

  static String getPageTitle(BuildContext context, route) {
    final l10n = context.l10n;
    switch (route) {
      case HomePage.routeName:
        return l10n.settingsHomeTile;
      case AlbumListPage.routeName:
        return l10n.drawerAlbumPage;
      case CountryListPage.routeName:
        return l10n.drawerCountryPage;
      case PlaceListPage.routeName:
        return l10n.drawerPlacePage;
      case TagListPage.routeName:
        return l10n.drawerTagPage;
      case AboutPage.routeName:
        return l10n.aboutPageTitle;
      case AppDebugPage.routeName:
        return 'Debug';
      case ExplorerPage.routeName:
        return l10n.explorerPageTitle;
      case SearchPage.routeName:
        return MaterialLocalizations.of(context).searchFieldLabel;
      case SettingsPage.routeName:
        return l10n.settingsPageTitle;
      default:
        return route;
    }
  }

  static IconData? getPageIcon(String route) {
    switch (route) {
      case HomePage.routeName:
        return AIcons.home;
      case AlbumListPage.routeName:
        return AIcons.album;
      case CountryListPage.routeName:
        return AIcons.country;
      case PlaceListPage.routeName:
        return AIcons.place;
      case TagListPage.routeName:
        return AIcons.tag;
      case AboutPage.routeName:
        return AIcons.info;
      case AppDebugPage.routeName:
        return AIcons.debug;
      case ExplorerPage.routeName:
        return AIcons.explorer;
      case SearchPage.routeName:
        return AIcons.search;
      case SettingsPage.routeName:
        return AIcons.settings;
      default:
        return null;
    }
  }
}
