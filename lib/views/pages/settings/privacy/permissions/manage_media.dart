import 'package:gallery/app/services/common/services.dart';
import 'package:gallery/config/theme/durations.dart';
import 'package:gallery/config/theme/icons.dart';
import 'package:gallery/views/components/common/extensions/build_context.dart';
import 'package:gallery/views/pages/settings/common/tiles/switch_list.dart';
import 'package:material_ui/material_ui.dart';

class const ManageMediaTile({super.key}) extends StatefulWidget {
  @override
  State<ManageMediaTile> createState() => _ManageMediaTileState();
}

class _ManageMediaTileState extends State<ManageMediaTile> with WidgetsBindingObserver {
  late Future<bool> _loader;

  @override
  void initState() {
    super.initState();
    _initLoader();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  void _initLoader() => _loader = deviceService.isMediaManagementGranted();

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == .resumed) {
      _initLoader();
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: _loader,
      builder: (context, snapshot) {
        final loading = snapshot.connectionState != ConnectionState.done;
        final current = snapshot.data ?? false;

        final onChanged = loading ? null : (v) => deviceService.requestMediaManagementPermission();
        final double opacityValue;
        if (current && onChanged != null) {
          opacityValue = 1;
        } else {
          opacityValue = SettingsSwitchListTile.disabledOpacity;
        }
        final leading = AnimatedOpacity(
          opacity: opacityValue,
          duration: ADurations.toggleableTransitionLoose,
          child: const Icon(AIcons.allCollection),
        );

        return SwitchListTile(
          value: current,
          onChanged: onChanged,
          title: Text(context.l10n.settingsAllowMediaManagement),
          secondary: leading,
        );
      },
    );
  }
}
