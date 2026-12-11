import 'dart:async';

import 'package:gallery/app/api/app_update_api.dart';
import 'package:gallery/views/components/dialogs/app_update_dialog.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';

class AppUpdateService {
  static final AppUpdateApi _api = AppUpdateApi();
  static bool _hasCheckedOnStartup = false;
  static bool _isChecking = false;

  static Future<void> checkForUpdateOnStartup(GlobalKey<NavigatorState> navigatorKey) async {
    if (_hasCheckedOnStartup) {
      return;
    }
    _hasCheckedOnStartup = true;

    // Wait briefly so the initial route and navigator context are ready.
    await Future<void>.delayed(const Duration(seconds: 2));

    final context = navigatorKey.currentContext;
    if (context == null || !context.mounted) {
      return;
    }

    await checkForUpdate(context, silent: true);
  }

  static Future<void> checkForUpdate(
    BuildContext context, {
    required bool silent,
  }) async {
    if (_isChecking) {
      return;
    }
    _isChecking = true;

    try {
      final packageInfo = await PackageInfo.fromPlatform();
      final currentVersion = packageInfo.version;
      final latest = await _api.fetchLatestApplication();

      if (!context.mounted) {
        return;
      }

      if (latest == null) {
        if (!silent) {
          await _showInfoDialog(
            context,
            title: 'Check for Update',
            message: 'Failed to check for updates. Please try again later.',
          );
        }
        return;
      }

      final hasNewVersion = isNewerVersion(latest.version, currentVersion);
      if (hasNewVersion) {
        await showDialog<void>(
          context: context,
          builder: (dialogContext) {
            return AppUpdateDialog(
              currentVersion: currentVersion,
              update: latest,
            );
          },
        );
      } else {
        if (!silent) {
          await _showInfoDialog(
            context,
            title: 'Up to Date',
            message: 'You are using the latest version ($currentVersion).',
          );
        }
      }
    } catch (_) {
      if (!silent && context.mounted) {
        await _showInfoDialog(
          context,
          title: 'Check for Update',
          message: 'Unable to connect to the update server.',
        );
      }
    } finally {
      _isChecking = false;
    }
  }

  static Future<void> _showInfoDialog(
    BuildContext context, {
    required String title,
    required String message,
  }) async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(title),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.maybeOf(dialogContext)?.pop();
              },
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }

  /// Returns true if [latestVersion] is greater than [currentVersion].
  static bool isNewerVersion(String latestVersion, String currentVersion) {
    final latestParts = _parseVersionParts(latestVersion);
    final currentParts = _parseVersionParts(currentVersion);

    final int maxLength;
    if (latestParts.length > currentParts.length) {
      maxLength = latestParts.length;
    } else {
      maxLength = currentParts.length;
    }

    for (var i = 0; i < maxLength; i++) {
      final int latestNumber;
      if (i < latestParts.length) {
        latestNumber = latestParts[i];
      } else {
        latestNumber = 0;
      }

      final int currentNumber;
      if (i < currentParts.length) {
        currentNumber = currentParts[i];
      } else {
        currentNumber = 0;
      }

      if (latestNumber > currentNumber) {
        return true;
      }
      if (latestNumber < currentNumber) {
        return false;
      }
    }

    return false;
  }

  static List<int> _parseVersionParts(String version) {
    final clean = version.split('+').first.split('-').first.trim();
    final rawParts = clean.split('.');
    final result = <int>[];
    for (final part in rawParts) {
      final parsed = int.tryParse(part);
      if (parsed != null) {
        result.add(parsed);
      } else {
        result.add(0);
      }
    }
    return result;
  }
}
