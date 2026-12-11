import 'package:gallery/app/models/device.dart';
import 'package:gallery/app/models/settings/settings.dart';
import 'package:gallery/config/theme/icons.dart';
import 'package:gallery/app/helpers/view/view.dart';
import 'package:gallery/views/pages/about/app_ref.dart';
import 'package:gallery/views/layouts/main_layout.dart';
import 'package:gallery/views/components/common/basic/scaffold.dart';
import 'package:gallery/views/components/common/extensions/build_context.dart';
import 'package:gallery/views/pages/settings/common/tiles/single_selection.dart';
import 'package:model/model.dart';
import 'package:material_ui/material_ui.dart';

class const VideoPlaybackPage({super.key}) extends StatelessWidget {
  static const routeName = '/settings/video/playback';

  static const List<String> settingKeys = [
    SettingKeys.videoAutoPlayModeKey,
    SettingKeys.videoLoopModeKey,
    SettingKeys.videoResumptionModeKey,
    SettingKeys.videoBackgroundModeKey,
    SettingKeys.videoHardwareAccelerationKey,
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return GalleryScaffold(
      appBar: AppBar(
        title: Text(l10n.settingsVideoPlaybackPageTitle),
      ),
      body: SafeArea(
        child: ListView(
          children: [
            SettingsSelectionListTile<VideoAutoPlayMode>(
              values: VideoAutoPlayMode.values,
              getName: (context, v) => v.getName(context),
              selector: (context, s) => s.videoAutoPlayMode,
              onSelection: (v) => settings.videoAutoPlayMode = v,
              tileTitle: (_) => l10n.settingsVideoAutoPlay,
            ),
            SettingsSelectionListTile<VideoLoopMode>(
              values: VideoLoopMode.values,
              getName: (context, v) => v.getName(context),
              selector: (context, s) => s.videoLoopMode,
              onSelection: (v) => settings.videoLoopMode = v,
              tileTitle: (_) => l10n.settingsVideoLoopModeTile,
              dialogTitle: l10n.settingsVideoLoopModeDialogTitle,
            ),
            SettingsSelectionListTile<VideoResumptionMode>(
              values: VideoResumptionMode.values,
              getName: (context, v) => v.getName(context),
              selector: (context, s) => s.videoResumptionMode,
              onSelection: (v) => settings.videoResumptionMode = v,
              tileTitle: (_) => l10n.settingsVideoResumptionModeTile,
              dialogTitle: l10n.settingsVideoResumptionModeDialogTitle,
            ),
            if (!settings.useTvLayout && device.supportPictureInPicture)
              SettingsSelectionListTile<VideoBackgroundMode>(
                values: VideoBackgroundMode.values,
                getName: (context, v) => v.getName(context),
                selector: (context, s) => s.videoBackgroundMode,
                onSelection: (v) => settings.videoBackgroundMode = v,
                tileTitle: (_) => l10n.settingsVideoBackgroundMode,
                dialogTitle: l10n.settingsVideoBackgroundModeDialogTitle,
              ),
            SettingsSelectionListTile<VideoHardwareAcceleration>(
              values: VideoHardwareAcceleration.values,
              getName: (context, v) => v.getName(context),
              selector: (context, s) => s.videoHardwareAcceleration,
              onSelection: (v) => settings.videoHardwareAcceleration = v,
              tileTitle: (_) => l10n.settingsVideoEnableHardwareAcceleration,
              trailingBuilder: (context) => IconButton(
                icon: const Icon(AIcons.help),
                onPressed: () => GalleryApp.launchUrl('${AppReference.faq}#should-i-enable-hardware-acceleration-to-play-videos'),
                tooltip: 'FAQ',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
