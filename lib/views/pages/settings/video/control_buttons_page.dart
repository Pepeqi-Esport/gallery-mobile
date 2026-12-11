import 'package:gallery/app/models/settings/settings.dart';
import 'package:gallery/app/helpers/view/view.dart';
import 'package:gallery/views/components/common/basic/scaffold.dart';
import 'package:gallery/views/components/common/extensions/build_context.dart';
import 'package:gallery/views/components/common/identity/buttons/overlay_button.dart';
import 'package:gallery/views/pages/settings/common/quick_actions/action_panel.dart';
import 'package:gallery/views/pages/viewer/overlay/bottom/video/controls.dart';
import 'package:model/model.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class const VideoControlButtonsPage({super.key}) extends StatelessWidget {
  static const routeName = '/settings/video/control_buttons';

  static const List<String> settingKeys = [SettingKeys.videoControlActionsKey];

  static const _availableActions = [...EntryActions.videoPlayback, EntryAction.openVideoPlayer];

  @override
  Widget build(BuildContext context) {
    return GalleryScaffold(
      appBar: AppBar(
        automaticallyImplyLeading: !settings.useTvLayout,
        title: Text(context.l10n.settingsVideoButtonsTile),
      ),
      body: SafeArea(
        child: Selector<Settings, List<EntryAction>>(
          selector: (context, s) => s.videoControlActions,
          builder: (context, selectedActionList, child) {
            final StatelessWidget childValue;
            if (selectedActionList.isNotEmpty) {
              childValue = VideoControlRow(onActionSelected: (_) {});
            } else {
              childValue = Text(context.l10n.settingsViewerQuickActionEmpty, style: Theme.of(context).textTheme.bodySmall);
            }
            return Column(
              crossAxisAlignment: .stretch,
              children: [
                ActionPanel(
                  child: Container(
                    alignment: .center,
                    height: OverlayButton.getSize(context) + 48,
                    child: childValue,
                  ),
                ),
                Expanded(
                  child: ListView(
                    children: _availableActions.map((action) {
                      return SwitchListTile(
                        value: selectedActionList.contains(action),
                        onChanged: (v) {
                          final selectedActionSet = settings.videoControlActions.toSet();
                          if (v) {
                            selectedActionSet.add(action);
                          } else {
                            selectedActionSet.remove(action);
                          }
                          settings.videoControlActions = _availableActions.where(selectedActionSet.contains).toList();
                        },
                        title: Text(action.getText(context)),
                      );
                    }).toList(),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
