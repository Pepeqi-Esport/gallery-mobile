import 'package:gallery/config/app_flavor.dart';
import 'package:gallery/app/models/device.dart';
import 'package:gallery/app/models/settings/settings.dart';
import 'package:gallery/config/theme/icons.dart';
import 'package:gallery/views/components/common/basic/scaffold.dart';
import 'package:gallery/views/components/common/extensions/build_context.dart';
import 'package:gallery/views/pages/settings/common/tiles/switch_list.dart';
import 'package:gallery/views/pages/settings/privacy/permissions/manage_media.dart';
import 'package:gallery/views/pages/settings/privacy/permissions/notification.dart';
import 'package:model/model.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class const PermissionsPage({super.key}) extends StatelessWidget {
  static const routeName = '/settings/privacy/permissions';

  static const List<String> settingKeys = [
    SettingKeys.isInstalledAppAccessAllowedKey,
    SettingKeys.isErrorReportingAllowedKey,
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final canEnableErrorReporting = context.select<AppFlavor, bool>((v) => v.canEnableErrorReporting);
    return GalleryScaffold(
      appBar: AppBar(
        title: Text(l10n.settingsPermissionsPageTitle),
      ),
      body: SafeArea(
        child: ListView(
          children: [
            SettingsSwitchListTile(
              selector: (context, s) => s.isInstalledAppAccessAllowed,
              onChanged: (v) => settings.isInstalledAppAccessAllowed = v,
              leading: const Icon(AIcons.app),
              title: (context) => context.l10n.settingsAllowInstalledAppAccess,
              subtitle: (context) => context.l10n.settingsAllowInstalledAppAccessSubtitle,
            ),
            if (canEnableErrorReporting)
              SettingsSwitchListTile(
                selector: (context, s) => s.isErrorReportingAllowed,
                onChanged: (v) => settings.isErrorReportingAllowed = v,
                leading: const Icon(AIcons.bugReport),
                title: (context) => context.l10n.settingsAllowErrorReporting,
              ),
            const NotificationPermissionTile(),
            if (!settings.useTvLayout && device.canRequestMediaManagementPermission) const ManageMediaTile(),
          ],
        ),
      ),
    );
  }
}
