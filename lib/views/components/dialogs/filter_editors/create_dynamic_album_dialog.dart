import 'package:gallery/app/models/dynamic_albums.dart';
import 'package:gallery/views/components/common/extensions/build_context.dart';
import 'package:gallery/views/components/dialogs/app_dialog.dart';
import 'package:material_ui/material_ui.dart';

class const CreateDynamicAlbumDialog({super.key}) extends StatefulWidget {
  static const routeName = '/dialog/create_dynamic_album';

  @override
  State<CreateDynamicAlbumDialog> createState() => _CreateDynamicAlbumDialogState();
}

class _CreateDynamicAlbumDialogState extends State<CreateDynamicAlbumDialog> {
  final TextEditingController _nameController = TextEditingController();
  final ValueNotifier<bool> _existsNotifier = ValueNotifier(false);
  final ValueNotifier<bool> _isValidNotifier = ValueNotifier(false);

  @override
  void initState() {
    super.initState();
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
    final l10n = context.l10n;

    return GalleryDialog(
      title: l10n.newDynamicAlbumDialogTitle,
      content: ValueListenableBuilder<bool>(
        valueListenable: _existsNotifier,
        builder: (context, exists, child) {
          final String helperTextValue;
          if (exists) {
            helperTextValue = l10n.dynamicAlbumAlreadyExists;
          } else {
            helperTextValue = '';
          }
          return TextField(
            controller: _nameController,
            decoration: InputDecoration(
              labelText: l10n.newAlbumDialogNameLabel,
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
          valueListenable: _existsNotifier,
          builder: (context, exists, child) {
            return ValueListenableBuilder<bool>(
              valueListenable: _isValidNotifier,
              builder: (context, isValid, child) {
                final String conditionalValue;
                if (exists) {
                  conditionalValue = l10n.showButtonLabel;
                } else {
                  conditionalValue = l10n.createAlbumButtonLabel;
                }
                return TextButton(
                  onPressed: isValid ? () => _submit(context) : null,
                  child: Text(conditionalValue),
                );
              },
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

  void _validate() {
    final name = _formatAlbumName();
    _isValidNotifier.value = name != null;
    _existsNotifier.value = dynamicAlbums.contains(name);
  }

  void _submit(BuildContext context) {
    if (_isValidNotifier.value) {
      Navigator.maybeOf(context)?.pop<String>(_formatAlbumName());
    }
  }
}
