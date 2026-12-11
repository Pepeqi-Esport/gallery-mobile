import 'dart:async';

import 'package:gallery/app/models/filters/mime.dart';
import 'package:gallery/app/models/settings/settings.dart';
import 'package:gallery/config/theme/colors.dart';
import 'package:gallery/config/theme/durations.dart';
import 'package:gallery/config/theme/icons.dart';
import 'package:gallery/config/theme/text.dart';
import 'package:gallery/app/helpers/view/src/settings/enums.dart';
import 'package:gallery/views/components/common/extensions/build_context.dart';
import 'package:gallery/views/components/common/identity/list_subtitle.dart';
import 'package:gallery/views/components/dialogs/app_dialog.dart';
import 'package:gallery/views/components/dialogs/selection_dialogs/reorderable_list.dart';
import 'package:gallery/views/pages/settings/common/tile_leading.dart';
import 'package:gallery/views/pages/settings/common/tiles/sub_page.dart';
import 'package:gallery/views/pages/settings/common/tiles/switch_list.dart';
import 'package:gallery/views/pages/settings/settings_definition.dart';
import 'package:gallery/views/pages/settings/video/controls_page.dart';
import 'package:gallery/views/pages/settings/video/playback_page.dart';
import 'package:gallery/views/pages/settings/video/subtitle_theme_page.dart';
import 'package:model/model.dart';
import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class VideoSection({
  final bool standalonePage = false,
}) extends SettingsSection {
  @override
  String get key => 'video';

  @override
  Widget icon(BuildContext context) => SettingsTileLeading(
    icon: AIcons.video,
    color: context.select<GalleryColorsData, Color>((v) => v.video),
  );

  @override
  String title(BuildContext context) => context.l10n.settingsVideoSectionTitle;

  @override
  Future<List<SettingsTile>> tiles(BuildContext context) async {
    return [
      if (!standalonePage) SettingsTileVideoShowVideos(),
      SettingsTileVideoPlayback(),
      if (!settings.useTvLayout) SettingsTileVideoControls(),
      SettingsTileVideoSubtitleTheme(),
      if (!settings.useTvLayout) SettingsTileVideoThumbnailMethods(),
    ];
  }
}

class SettingsTileVideoShowVideos extends SettingsTile {
  @override
  List<String> get settingKeys => []; // prefer main hidden filter setting page

  @override
  String title(BuildContext context) => context.l10n.settingsVideoShowVideos;

  @override
  Widget build(BuildContext context) => SettingsSwitchListTile(
    selector: (context, s) => !s.hiddenFilters.contains(MimeFilter.video),
    onChanged: (v) => settings.changeFilterVisibility({MimeFilter.video}, v),
    title: title,
  );
}

class SettingsTileVideoPlayback extends SettingsTile {
  @override
  List<String> get settingKeys => VideoPlaybackPage.settingKeys;

  @override
  String title(BuildContext context) => context.l10n.settingsVideoPlaybackTile;

  @override
  Widget build(BuildContext context) => SettingsSubPageTile(
    title: title,
    routeName: VideoPlaybackPage.routeName,
    builder: (context) => const VideoPlaybackPage(),
  );
}

class SettingsTileVideoControls extends SettingsTile {
  @override
  List<String> get settingKeys => VideoControlsPage.settingKeys;

  @override
  String title(BuildContext context) => context.l10n.settingsVideoControlsTile;

  @override
  Widget build(BuildContext context) => SettingsSubPageTile(
    title: title,
    routeName: VideoControlsPage.routeName,
    builder: (context) => const VideoControlsPage(),
  );
}

class SettingsTileVideoSubtitleTheme extends SettingsTile {
  @override
  List<String> get settingKeys => SubtitleThemePage.settingKeys;

  @override
  String title(BuildContext context) => context.l10n.settingsSubtitleThemeTile;

  @override
  Widget build(BuildContext context) => SettingsSubPageTile(
    title: title,
    routeName: SubtitleThemePage.routeName,
    builder: (context) => const SubtitleThemePage(),
  );
}

class SettingsTileVideoThumbnailMethods extends SettingsTile {
  @override
  List<String> get settingKeys => [SettingKeys.videoThumbnailMethodsKey];

  @override
  String title(BuildContext context) => context.l10n.settingsVideoThumbnailMethods;

  @override
  Widget build(BuildContext context) {
    return Selector<Settings, List<VideoThumbnailMethod>>(
      selector: (context, s) => s.videoThumbnailMethods,
      builder: (context, current, child) {
        return ListTile(
          title: Text(title(context)),
          subtitle: GalleryListSubtitle(current.map((v) => v.getName(context)).join(AText.separator)),
          onTap: () async {
            final value = await showGalleryDialog<List<VideoThumbnailMethod>>(
              context: context,
              builder: (context) {
                return GalleryReorderableListDialog<VideoThumbnailMethod>(
                  initialValue: current,
                  options: Map.fromEntries(VideoThumbnailMethod.values.map((v) => MapEntry(v, v.getName(context)))),
                );
              },
              routeSettings: const RouteSettings(name: GalleryReorderableListDialog.routeName),
            );
            // wait for the dialog to hide
            await Future.pause(ADurations.dialogTransitionLoose * timeDilation);
            if (value != null) {
              settings.videoThumbnailMethods = value;
            }
          },
        );
      },
    );
  }
}
