import 'package:gallery/app/models/dynamic_albums.dart';
import 'package:gallery/views/components/common/extensions/build_context.dart';
import 'package:gallery/views/components/dialogs/app_dialog.dart';
import 'package:material_ui/material_ui.dart';

class const RenameDynamicAlbumDialog({
  super.key,
  required final String name,
}) extends StatefulWidget {
  static const routeName = '/dialog/rename_dynamic_album';

  @override
  State<RenameDynamicAlbumDialog> createState() => _RenameDynamicAlbumDialogState();
}

class _RenameDynamicAlbumDialogState extends State<RenameDynamicAlbumDialog> {
  final TextEditingController _nameController = TextEditingController();
  final ValueNotifier<bool> _existsNotifier = ValueNotifier(false);
  final ValueNotifier<bool> _isValidNotifier = ValueNotifier(false);

  String get initialValue => widget.name;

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
            helperTextValue = context.l10n.dynamicAlbumAlreadyExists;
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

  String? _formatAlbumName() {
    final name = _nameController.text.trim();
    if (name.isEmpty) return null;

    return name;
  }

  Future<void> _validate() async {
    final newName = _formatAlbumName();
    final exists = dynamicAlbums.contains(newName);
    _isValidNotifier.value = newName != null && !exists;
    _existsNotifier.value = exists && newName != initialValue;
  }

  void _submit(BuildContext context) {
    if (_isValidNotifier.value) {
      Navigator.maybeOf(context)?.pop<String>(_formatAlbumName());
    }
  }
}
