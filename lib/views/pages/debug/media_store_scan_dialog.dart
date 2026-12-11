import 'dart:io';

import 'package:gallery/config/ref/mime_types.dart';
import 'package:gallery/app/services/common/services.dart';
import 'package:gallery/views/components/dialogs/app_dialog.dart';
import 'package:material_ui/material_ui.dart';

class const MediaStoreScanDirDialog({super.key}) extends StatefulWidget {
  @override
  State<MediaStoreScanDirDialog> createState() => _MediaStoreScanDirDialogState();
}

class _MediaStoreScanDirDialogState extends State<MediaStoreScanDirDialog> {
  final TextEditingController _pathController = TextEditingController();
  bool _processing = false;

  @override
  void dispose() {
    _pathController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final StatefulWidget contentValue;
    if (_processing) {
      contentValue = const CircularProgressIndicator();
    } else {
      contentValue = TextField(controller: _pathController);
    }
    return GalleryDialog(
      content: contentValue,
      actions: [
        TextButton(
          onPressed: _processing
              ? null
              : () async {
                  final dir = _pathController.text;
                  if (dir.isNotEmpty) {
                    setState(() => _processing = true);
                    await Future.forEach<FileSystemEntity>(Directory(dir).listSync(recursive: true), (file) async {
                      if (file is File) {
                        final mimeType = MimeTypes.forExtension(pContext.extension(file.path));
                        await mediaStoreService.scanFile(file.path, mimeType!);
                      }
                    });
                  }
                  Navigator.maybeOf(context)?.pop();
                },
          child: const Text('Scan'),
        ),
      ],
    );
  }
}
