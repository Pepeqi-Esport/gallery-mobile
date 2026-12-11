import 'package:gallery/app/helpers/view/view.dart';
import 'package:gallery/views/components/common/extensions/build_context.dart';
import 'package:gallery/views/components/dialogs/app_dialog.dart';
import 'package:gallery/views/components/dialogs/selection_dialogs/radio_list_tile.dart';
import 'package:model/model.dart';
import 'package:material_ui/material_ui.dart';

class WallpaperSettingsDialog extends StatefulWidget {
  static const routeName = '/dialog/wallpaper_settings';

  const new({super.key});

  @override
  State<WallpaperSettingsDialog> createState() => _WallpaperSettingsDialogState();
}

class _WallpaperSettingsDialogState extends State<WallpaperSettingsDialog> {
  WallpaperTarget _selectedTarget = WallpaperTarget.home;
  bool _useScrollEffect = true;

  @override
  Widget build(BuildContext context) {
    return GalleryDialog(
      scrollableContent: [
        RadioGroup<WallpaperTarget>(
          groupValue: _selectedTarget,
          onChanged: (volume) => setState(() => _selectedTarget = volume!),
          child: Column(
            crossAxisAlignment: .start,
            children: [
              ...WallpaperTarget.values.map((value) {
                return SelectionRadioListTile<WallpaperTarget>(
                  value: value,
                  title: value.getName(context),
                );
              }),
              SwitchListTile(
                value: _useScrollEffect,
                onChanged: (v) => setState(() => _useScrollEffect = v),
                title: Text(context.l10n.wallpaperUseScrollEffect),
              ),
            ],
          ),
        ),
      ],
      actions: [
        const CancelButton(),
        TextButton(
          onPressed: () => Navigator.maybeOf(context)?.pop<(WallpaperTarget, bool)>((_selectedTarget, _useScrollEffect)),
          child: Text(context.l10n.applyButtonLabel),
        ),
      ],
    );
  }
}
