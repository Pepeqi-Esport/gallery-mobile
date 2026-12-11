import 'package:gallery/app/models/app_update_model.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart' as ul;

class AppUpdateDialog extends StatelessWidget {
  final String currentVersion;
  final AppUpdateModel update;

  const AppUpdateDialog({
    super.key,
    required this.currentVersion,
    required this.update,
  });

  Future<void> _openDownloadUrl(BuildContext context, String urlString) async {
    final uri = Uri.tryParse(urlString);
    if (uri == null) {
      return;
    }
    if (await ul.canLaunchUrl(uri)) {
      await ul.launchUrl(uri, mode: ul.LaunchMode.externalApplication);
    }
    if (context.mounted) {
      Navigator.maybeOf(context)?.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final downloadUrl = update.androidFileUrl;

    final List<Widget> actions = [
      TextButton(
        onPressed: () {
          Navigator.maybeOf(context)?.pop();
        },
        child: const Text('Later'),
      ),
    ];

    if (downloadUrl != null) {
      actions.add(
        FilledButton(
          onPressed: () {
            _openDownloadUrl(context, downloadUrl);
          },
          child: const Text('Download'),
        ),
      );
    }

    return AlertDialog(
      title: const Text('Update Available'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Current version: $currentVersion'),
          Text('Latest version: ${update.version}'),
          if (update.publishedDate.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text('Published: ${update.publishedDate}'),
          ],
          if (update.description.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(update.description),
          ],
        ],
      ),
      actions: actions,
    );
  }
}
