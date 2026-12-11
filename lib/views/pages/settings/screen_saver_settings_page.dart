import 'package:gallery/app/models/filters/filters.dart';
import 'package:gallery/app/models/settings/settings.dart';
import 'package:gallery/app/helpers/view/view.dart';
import 'package:gallery/views/components/common/basic/scaffold.dart';
import 'package:gallery/views/components/common/extensions/build_context.dart';
import 'package:gallery/views/pages/settings/common/collection_tile.dart';
import 'package:gallery/views/pages/settings/common/tiles/duration_list.dart';
import 'package:gallery/views/pages/settings/common/tiles/single_selection.dart';
import 'package:gallery/views/pages/settings/common/tiles/switch_list.dart';
import 'package:model/model.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class ScreenSaverSettingsPage extends StatelessWidget {
  static const routeName = '/settings/screen_saver';

  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return GalleryScaffold(
      appBar: AppBar(
        title: Text(l10n.settingsScreenSaverPageTitle),
      ),
      body: SafeArea(
        child: ListView(
          children: [
            SettingsSwitchListTile(
              selector: (context, s) => s.screenSaverFillScreen,
              onChanged: (v) => settings.screenSaverFillScreen = v,
              title: (_) => l10n.settingsSlideshowFillScreen,
            ),
            SettingsSwitchListTile(
              selector: (context, s) => s.screenSaverAnimatedZoomEffect,
              onChanged: (v) => settings.screenSaverAnimatedZoomEffect = v,
              title: (_) => l10n.settingsSlideshowAnimatedZoomEffect,
            ),
            SettingsSelectionListTile<ViewerTransition>(
              values: ViewerTransition.values,
              getName: (context, v) => v.getName(context),
              selector: (context, s) => s.screenSaverTransition,
              onSelection: (v) => settings.screenSaverTransition = v,
              tileTitle: (_) => l10n.settingsSlideshowTransitionTile,
            ),
            SettingsDurationListTile(
              selector: (context, s) => s.screenSaverInterval,
              onChanged: (v) => settings.screenSaverInterval = v,
              title: (_) => l10n.settingsSlideshowIntervalTile,
            ),
            SettingsSelectionListTile<SlideshowVideoPlayback>(
              values: SlideshowVideoPlayback.values,
              getName: (context, v) => v.getName(context),
              selector: (context, s) => s.screenSaverVideoPlayback,
              onSelection: (v) => settings.screenSaverVideoPlayback = v,
              tileTitle: (_) => l10n.settingsSlideshowVideoPlaybackTile,
              dialogTitle: l10n.settingsSlideshowVideoPlaybackDialogTitle,
            ),
            Selector<Settings, Set<CollectionFilter>>(
              selector: (context, s) => s.screenSaverCollectionFilters,
              builder: (context, filters, child) {
                return SettingsCollectionTile(
                  filters: filters,
                  onSelection: (v) => settings.screenSaverCollectionFilters = v,
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
