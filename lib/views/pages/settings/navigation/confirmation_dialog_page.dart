import 'package:gallery/app/models/settings/settings.dart';
import 'package:gallery/views/components/common/basic/scaffold.dart';
import 'package:gallery/views/components/common/extensions/build_context.dart';
import 'package:gallery/views/pages/settings/common/tiles/switch_list.dart';
import 'package:model/model.dart';
import 'package:material_ui/material_ui.dart';

class ConfirmationDialogPage extends StatelessWidget {
  static const routeName = '/settings/navigation_confirmation';

  static const List<String> settingKeys = [
    SettingKeys.confirmMoveToBinKey,
    SettingKeys.confirmDeleteForeverKey,
    SettingKeys.confirmAfterMoveToBinKey,
    SettingKeys.confirmCreateVaultKey,
  ];

  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return GalleryScaffold(
      appBar: AppBar(
        title: Text(l10n.settingsConfirmationDialogTitle),
      ),
      body: SafeArea(
        child: ListView(
          children: [
            SettingsSwitchListTile(
              selector: (context, s) => s.confirmMoveToBin,
              onChanged: (v) => settings.confirmMoveToBin = v,
              title: (_) => l10n.settingsConfirmationBeforeMoveToBinItems,
            ),
            SettingsSwitchListTile(
              selector: (context, s) => s.confirmDeleteForever,
              onChanged: (v) => settings.confirmDeleteForever = v,
              title: (_) => l10n.settingsConfirmationBeforeDeleteItems,
            ),
            const Divider(height: 32),
            SettingsSwitchListTile(
              selector: (context, s) => s.confirmAfterMoveToBin,
              onChanged: (v) => settings.confirmAfterMoveToBin = v,
              title: (_) => l10n.settingsConfirmationAfterMoveToBinItems,
            ),
            const Divider(height: 32),
            SettingsSwitchListTile(
              selector: (context, s) => s.confirmCreateVault,
              onChanged: (v) => settings.confirmCreateVault = v,
              title: (_) => l10n.settingsConfirmationVaultDataLoss,
            ),
          ],
        ),
      ),
    );
  }
}
