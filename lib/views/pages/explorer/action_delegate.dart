import 'package:gallery/config/app_mode.dart';
import 'package:gallery/app/models/device.dart';
import 'package:gallery/app/models/entry/entry.dart';
import 'package:gallery/app/models/filters/path.dart';
import 'package:gallery/app/models/settings/settings.dart';
import 'package:gallery/app/models/source/collection_lens.dart';
import 'package:gallery/app/models/source/collection_source.dart';
import 'package:gallery/app/services/common/services.dart';
import 'package:gallery/views/components/common/action_mixins/feedback.dart';
import 'package:gallery/views/components/common/extensions/build_context.dart';
import 'package:gallery/views/components/dialogs/add_shortcut_dialog.dart';
import 'package:gallery/views/components/dialogs/app_dialog.dart';
import 'package:gallery/views/pages/explorer/page.dart';
import 'package:gallery/views/pages/filter_grids/common/action_delegates/chip.dart';
import 'package:gallery/views/pages/about/about_page.dart';
import 'package:gallery/views/pages/debug/app_debug_page.dart';
import 'package:gallery/views/pages/settings/settings_page.dart';
import 'package:gallery/views/pages/stats/stats_page.dart';
import 'package:model/model.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class ExplorerActionDelegate({
  required final VolumeRelativeDirectory directory,
}) with FeedbackMixin {
  bool isVisible(
    ExplorerAction action, {
    required AppMode appMode,
  }) {
    final isMain = appMode == .main;
    final useTvLayout = settings.useTvLayout;
    switch (action) {
      case .addShortcut:
        return isMain && device.canPinShortcut;
      case .setHome:
        return isMain && !useTvLayout;
      case .hide:
      case .stats:
        return isMain;
      case .settings:
      case .about:
        return true;
      case .debug:
        return !kReleaseMode;
    }
  }

  bool canApply(ExplorerAction action) {
    switch (action) {
      case .addShortcut:
      case .setHome:
      case .hide:
      case .stats:
      case .settings:
      case .about:
      case .debug:
        return true;
    }
  }

  void onActionSelected(BuildContext context, ExplorerAction action) {
    reportService.log('$runtimeType handles $action');
    switch (action) {
      case .addShortcut:
        _addShortcut(context);
      case .setHome:
        _setHome(context);
      case .hide:
        _hide(context);
      case .stats:
        _goToStats(context);
      case .settings:
        _goToSettings(context);
      case .about:
        _goToAbout(context);
      case .debug:
        _goToDebug(context);
    }
  }

  PathFilter _getPathFilter() => PathFilter(directory.dirPath);

  Future<void> _addShortcut(BuildContext context) async {
    final filter = _getPathFilter();
    final defaultName = filter.getLabel(context);
    final collection = CollectionLens(
      source: context.read<CollectionSource>(),
      filters: {filter},
    );

    final result = await showGalleryDialog<(GalleryEntry?, String)>(
      context: context,
      builder: (context) => AddShortcutDialog(
        defaultName: defaultName,
        collection: collection,
      ),
      routeSettings: const RouteSettings(name: AddShortcutDialog.routeName),
    );
    if (result == null) return;

    final (coverEntry, name) = result;
    if (name.isEmpty) return;

    await appService.pinToHomeScreen(name, coverEntry, route: ExplorerPage.routeName, path: filter.path);
    if (!device.showPinShortcutFeedback) {
      showFeedback(context, FeedbackType.info, context.l10n.genericSuccessFeedback);
    }
  }

  void _setHome(BuildContext context) async {
    settings.setHome(HomePageSetting.explorer, customExplorerPath: directory.dirPath);
    showFeedback(context, FeedbackType.info, context.l10n.genericSuccessFeedback);
  }

  void _hide(BuildContext context) {
    final chipActionDelegate = ChipActionDelegate();
    const action = ChipAction.hide;
    final pathFilter = _getPathFilter();
    if (chipActionDelegate.isVisible(action, filter: pathFilter)) {
      chipActionDelegate.onActionSelected(context, pathFilter, action);
    }
  }

  void _goToStats(BuildContext context) {
    final collection = CollectionLens(
      source: context.read<CollectionSource>(),
      filters: {_getPathFilter()},
    );

    Navigator.maybeOf(context)?.push(
      MaterialPageRoute(
        settings: const RouteSettings(name: StatsPage.routeName),
        builder: (context) => StatsPage(
          entries: collection.sortedEntries.toSet(),
          source: collection.source,
        ),
      ),
    );
  }

  void _goToSettings(BuildContext context) {
    Navigator.maybeOf(context)?.push(
      MaterialPageRoute(
        settings: const RouteSettings(name: SettingsPage.routeName),
        builder: (context) => const SettingsPage(),
      ),
    );
  }

  void _goToAbout(BuildContext context) {
    Navigator.maybeOf(context)?.push(
      MaterialPageRoute(
        settings: const RouteSettings(name: AboutPage.routeName),
        builder: (context) => const AboutPage(),
      ),
    );
  }

  void _goToDebug(BuildContext context) {
    Navigator.maybeOf(context)?.push(
      MaterialPageRoute(
        settings: const RouteSettings(name: AppDebugPage.routeName),
        builder: (context) => const AppDebugPage(),
      ),
    );
  }
}
