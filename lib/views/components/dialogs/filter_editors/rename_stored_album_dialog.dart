import 'dart:io';

import 'package:gallery/app/services/common/services.dart';
import 'package:gallery/views/components/common/extensions/build_context.dart';
import 'package:gallery/views/components/dialogs/app_dialog.dart';
import 'package:material_ui/material_ui.dart';

class const RenameStoredAlbumDialog({
  super.key,
  required final String album,
}) extends StatefulWidget {
  static const routeName = '/dialog/rename_stored_album';

  @override
  State<RenameStoredAlbumDialog> createState() => _RenameStoredAlbumDialogState();
}

class _RenameStoredAlbumDialogState extends State<RenameStoredAlbumDialog> {
  final TextEditingController _nameController = TextEditingController();
  final ValueNotifier<bool> _existsNotifier = ValueNotifier(false);
  final ValueNotifier<bool> _isValidNotifier = ValueNotifier(false);

  String get album => widget.album;

  String get initialValue => pContext.basename(album);

  @override
  void initState() {
    super.initState();
    _nameController.text = initialValue;
    _validate();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _existsNotifier.dispose();
    _isValidNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GalleryDialog(
      content: ValueListenableBuilder<bool>(
        valueListenable: _existsNotifier,
        builder: (context, exists, child) {
          final String helperTextValue;
          if (exists) {
            helperTextValue = context.l10n.renameAlbumDialogLabelAlreadyExistsHelper;
          } else {
            helperTextValue = '';
          }
          return TextField(
            controller: _nameController,
            decoration: InputDecoration(
              labelText: context.l10n.renameAlbumDialogLabel,
              helperText: helperTextValue,
            ),
            autofocus: true,
            onChanged: (_) => _validate(),
            onSubmitted: (_) => _submit(context),
          );
        },
      ),
      actions: [
        const CancelButton(),
        ValueListenableBuilder<bool>(
          valueListenable: _isValidNotifier,
          builder: (context, isValid, child) {
            return TextButton(
              onPressed: isValid ? () => _submit(context) : null,
              child: Text(context.l10n.applyButtonLabel),
            );
          },
        ),
      ],
    );
  }

  String _buildAlbumPath(String name) {
    if (name.isEmpty) return '';
    return pContext.join(pContext.dirname(album), name);
  }

  Future<void> _validate() async {
    final newName = _nameController.text.trim();
    final path = _buildAlbumPath(newName);
    final exists = newName.isNotEmpty && await FileSystemEntity.type(path) != FileSystemEntityType.notFound;
    _existsNotifier.value = exists && newName != initialValue;
    // allow existing target
    _isValidNotifier.value = newName.isNotEmpty;
  }

  void _submit(BuildContext context) {
    if (_isValidNotifier.value) {
      Navigator.maybeOf(context)?.pop<String>(_nameController.text);
    }
  }
}
