import 'package:gallery/app/models/settings/settings.dart';
import 'package:gallery/app/services/accessibility_service.dart';
import 'package:gallery/app/helpers/view/view.dart';
import 'package:gallery/views/components/common/extensions/build_context.dart';
import 'package:gallery/views/pages/settings/common/tiles/single_selection.dart';
import 'package:model/model.dart';
import 'package:material_ui/material_ui.dart';

class TimeToTakeActionTile extends StatefulWidget {
  const new({super.key});

  static const List<String> settingKeys = [SettingKeys.timeToTakeActionKey];

  @override
  State<TimeToTakeActionTile> createState() => _TimeToTakeActionTileState();
}

class _TimeToTakeActionTileState extends State<TimeToTakeActionTile> {
  late Future<bool> _hasSystemOptionLoader;

  @override
  void initState() {
    super.initState();
    _hasSystemOptionLoader = AccessibilityService.hasRecommendedTimeouts();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: _hasSystemOptionLoader,
      builder: (context, snapshot) {
        if (snapshot.hasError || !snapshot.hasData) return const SizedBox();
        const values = AccessibilityTimeout.values;
        final hasSystemOption = snapshot.data!;
        final List<AccessibilityTimeout> optionValues;
        if (hasSystemOption) {
          optionValues = values;
        } else {
          optionValues = values.where((v) => v != AccessibilityTimeout.system).toList();
        }

        return SettingsSelectionListTile<AccessibilityTimeout>(
          values: optionValues,
          getName: (context, v) => v.getName(context),
          selector: (context, s) => s.timeToTakeAction,
          onSelection: (v) => settings.timeToTakeAction = v,
          tileTitle: (context) => context.l10n.settingsTimeToTakeActionTile,
        );
      },
    );
  }
}
