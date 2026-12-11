import 'dart:async';

import 'package:gallery/app/models/app/permissions.dart';
import 'package:gallery/app/models/device.dart';
import 'package:gallery/app/services/common/services.dart';
import 'package:gallery/config/theme/colors.dart';
import 'package:gallery/config/theme/icons.dart';
import 'package:gallery/views/components/common/extensions/build_context.dart';
import 'package:gallery/views/pages/settings/common/tile_leading.dart';
import 'package:gallery/views/pages/settings/settings_definition.dart';
import 'package:material_ui/material_ui.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';

class AppPermissionsSection extends SettingsSection {
  @override
  String get key => 'app_permissions';

  @override
  Widget icon(BuildContext context) {
    return SettingsTileLeading(
      icon: AIcons.privacy,
      color: context.select<GalleryColorsData, Color>((v) => v.privacy),
    );
  }

  @override
  String title(BuildContext context) {
    return context.l10n.settingsAppPermissionsSectionTitle;
  }

  @override
  Future<List<SettingsTile>> tiles(BuildContext context) {
    return Future.value([
      SettingsTileAppPermissionManageFiles(),
      if (device.canRequestMediaManagementPermission) SettingsTileAppPermissionManageMedia(),
      SettingsTileAppPermissionMediaAccess(),
      SettingsTileAppPermissionMediaLocation(),
      SettingsTileAppPermissionNotifications(),
    ]);
  }
}

class SettingsTileAppPermissionManageFiles extends SettingsTile {
  @override
  List<String> get settingKeys => const [];

  @override
  String title(BuildContext context) {
    return context.l10n.settingsPermissionManageFilesTitle;
  }

  @override
  Widget build(BuildContext context) {
    return _AppPermissionTile(
      icon: AIcons.storageCard,
      title: title(context),
      subtitle: context.l10n.settingsPermissionManageFilesSubtitle,
      checkGranted: () async {
        final status = await Permissions.fileManagement.status;
        return status.isGranted;
      },
      requestPermission: () async {
        final status = await Permissions.fileManagement.status;
        if (status.isGranted) {
          await openAppSettings();
        } else {
          await Permissions.fileManagement.request();
        }
      },
    );
  }
}

class SettingsTileAppPermissionManageMedia extends SettingsTile {
  @override
  List<String> get settingKeys => const [];

  @override
  String title(BuildContext context) {
    return context.l10n.settingsPermissionManageMediaTitle;
  }

  @override
  Widget build(BuildContext context) {
    return _AppPermissionTile(
      icon: AIcons.image,
      title: title(context),
      subtitle: context.l10n.settingsPermissionManageMediaSubtitle,
      checkGranted: deviceService.isMediaManagementGranted,
      requestPermission: deviceService.requestMediaManagementPermission,
    );
  }
}

class SettingsTileAppPermissionMediaAccess extends SettingsTile {
  @override
  List<String> get settingKeys => const [];

  @override
  String title(BuildContext context) {
    return context.l10n.settingsPermissionMediaAccessTitle;
  }

  @override
  Widget build(BuildContext context) {
    return _AppPermissionTile(
      icon: AIcons.allCollection,
      title: title(context),
      subtitle: context.l10n.settingsPermissionMediaAccessSubtitle,
      checkGranted: () async {
        for (final permission in Permissions.storage) {
          final status = await permission.status;
          if (status.isGranted) {
            return true;
          }
        }
        return false;
      },
      requestPermission: openAppSettings,
    );
  }
}

class SettingsTileAppPermissionMediaLocation extends SettingsTile {
  @override
  List<String> get settingKeys => const [];

  @override
  String title(BuildContext context) {
    return context.l10n.settingsPermissionMediaLocationTitle;
  }

  @override
  Widget build(BuildContext context) {
    return _AppPermissionTile(
      icon: AIcons.location,
      title: title(context),
      subtitle: context.l10n.settingsPermissionMediaLocationSubtitle,
      checkGranted: () async {
        final status = await Permission.accessMediaLocation.status;
        return status.isGranted;
      },
      requestPermission: openAppSettings,
    );
  }
}

class SettingsTileAppPermissionNotifications extends SettingsTile {
  @override
  List<String> get settingKeys => const [];

  @override
  String title(BuildContext context) {
    return context.l10n.settingsPermissionNotificationsTitle;
  }

  @override
  Widget build(BuildContext context) {
    return _AppPermissionTile(
      icon: AIcons.info,
      title: title(context),
      subtitle: context.l10n.settingsPermissionNotificationsSubtitle,
      checkGranted: () async {
        final status = await Permission.notification.status;
        return status.isGranted;
      },
      requestPermission: openAppSettings,
    );
  }
}

class _AppPermissionTile extends StatefulWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Future<bool> Function() checkGranted;
  final Future<void> Function() requestPermission;

  const new({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.checkGranted,
    required this.requestPermission,
  });

  @override
  State<_AppPermissionTile> createState() => _AppPermissionTileState();
}

class _AppPermissionTileState extends State<_AppPermissionTile> with WidgetsBindingObserver {
  bool? _isGranted;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _refreshStatus();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _refreshStatus();
    }
  }

  Future<void> _refreshStatus() async {
    final granted = await widget.checkGranted();
    if (!mounted) {
      return;
    }
    setState(() {
      _isGranted = granted;
    });
  }

  Future<void> _onTap() async {
    await widget.requestPermission();
    await _refreshStatus();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colorScheme = Theme.of(context).colorScheme;

    final String statusText;
    final Color statusColor;
    if (_isGranted == true) {
      statusText = l10n.settingsPermissionGranted;
      statusColor = colorScheme.primary;
    } else if (_isGranted == false) {
      statusText = l10n.settingsPermissionDenied;
      statusColor = colorScheme.error;
    } else {
      statusText = '...';
      statusColor = colorScheme.onSurfaceVariant;
    }

    return ListTile(
      leading: Icon(widget.icon),
      title: Text(widget.title),
      subtitle: Text(widget.subtitle),
      trailing: Text(
        statusText,
        style: TextStyle(
          color: statusColor,
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
      ),
      onTap: _onTap,
    );
  }
}
