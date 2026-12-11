import 'package:gallery/app/api/app_update_api.dart';
import 'package:gallery/app/models/app_update_model.dart';
import 'package:material_ui/material_ui.dart';

class AppUpdateDialog extends StatefulWidget {
  final String currentVersion;
  final AppUpdateModel update;

  const AppUpdateDialog({
    super.key,
    required this.currentVersion,
    required this.update,
  });

  @override
  State<AppUpdateDialog> createState() => _AppUpdateDialogState();
}

class _AppUpdateDialogState extends State<AppUpdateDialog> {
  final AppUpdateApi _api = AppUpdateApi();
  bool _isDownloading = false;
  double? _progress;
  String? _savedFilePath;
  String? _errorMessage;

  String _buildFileName(String urlString) {
    final uri = Uri.tryParse(urlString);
    if (uri != null && uri.pathSegments.isNotEmpty) {
      final lastSegment = uri.pathSegments.last.trim();
      if (lastSegment.isNotEmpty && lastSegment.contains('.')) {
        return lastSegment;
      }
    }
    return 'gallery-${widget.update.version}.apk';
  }

  Future<void> _downloadUpdate(String urlString) async {
    setState(() {
      _isDownloading = true;
      _progress = null;
      _savedFilePath = null;
      _errorMessage = null;
    });

    try {
      final fileName = _buildFileName(urlString);
      final savedFile = await _api.downloadUpdateFile(
        url: urlString,
        fileName: fileName,
        onProgress: (receivedBytes, totalBytes) {
          if (!mounted) {
            return;
          }
          setState(() {
            if (totalBytes > 0) {
              _progress = receivedBytes / totalBytes;
            } else {
              _progress = null;
            }
          });
        },
      );

      if (!mounted) {
        return;
      }
      setState(() {
        _isDownloading = false;
        _progress = 1.0;
        _savedFilePath = savedFile.path;
      });
    } catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _isDownloading = false;
        _errorMessage = 'Failed to download update: $error';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final downloadUrl = widget.update.androidFileUrl;

    final List<Widget> actions = [];
    if (_savedFilePath != null) {
      actions.add(
        FilledButton(
          onPressed: () {
            Navigator.maybeOf(context)?.pop();
          },
          child: const Text('Close'),
        ),
      );
    } else {
      if (!_isDownloading) {
        actions.add(
          TextButton(
            onPressed: () {
              Navigator.maybeOf(context)?.pop();
            },
            child: const Text('Later'),
          ),
        );
      }

      if (downloadUrl != null) {
        final VoidCallback? onDownloadPressed;
        if (_isDownloading) {
          onDownloadPressed = null;
        } else {
          onDownloadPressed = () {
            _downloadUpdate(downloadUrl);
          };
        }
        actions.add(
          FilledButton(
            onPressed: onDownloadPressed,
            child: const Text('Download'),
          ),
        );
      }
    }

    return AlertDialog(
      title: const Text('Update Available'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Current version: ${widget.currentVersion}'),
          Text('Latest version: ${widget.update.version}'),
          if (widget.update.publishedDate.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text('Published: ${widget.update.publishedDate}'),
          ],
          if (widget.update.description.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(widget.update.description),
          ],
          if (_isDownloading) ...[
            const SizedBox(height: 16),
            LinearProgressIndicator(value: _progress),
            const SizedBox(height: 6),
            Text(_buildProgressText()),
          ],
          if (_savedFilePath != null) ...[
            const SizedBox(height: 16),
            Text('Saved to: $_savedFilePath'),
          ],
          if (_errorMessage != null) ...[
            const SizedBox(height: 16),
            Text(_errorMessage!),
          ],
        ],
      ),
      actions: actions,
    );
  }

  String _buildProgressText() {
    final progress = _progress;
    if (progress != null) {
      final percent = (progress * 100).clamp(0, 100).toStringAsFixed(0);
      return 'Downloading... $percent%';
    } else {
      return 'Downloading...';
    }
  }
}
