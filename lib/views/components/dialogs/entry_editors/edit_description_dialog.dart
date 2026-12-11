import 'package:gallery/app/models/entry/extensions/metadata_edition.dart';
import 'package:gallery/views/components/common/basic/labeled_checkbox.dart';
import 'package:gallery/views/components/common/extensions/build_context.dart';
import 'package:gallery/app/providers/media_query_data_provider.dart';
import 'package:gallery/views/components/dialogs/app_dialog.dart';
import 'package:material_ui/material_ui.dart';

class const EditEntryTitleDescriptionDialog({
  super.key,
  required final String initialTitle,
  required final String initialDescription,
}) extends StatefulWidget {
  static const routeName = '/dialog/edit_entry_title_description';

  @override
  State<EditEntryTitleDescriptionDialog> createState() => _EditEntryTitleDescriptionDialogState();
}

class _EditEntryTitleDescriptionDialogState extends State<EditEntryTitleDescriptionDialog> {
  final Set<DescriptionField> fields = {
    DescriptionField.title,
    DescriptionField.description,
  };
  late final TextEditingController _titleTextController, _descriptionTextController;

  @override
  void initState() {
    super.initState();
    _titleTextController = TextEditingController(text: widget.initialTitle);
    _descriptionTextController = TextEditingController(text: widget.initialDescription);
  }

  @override
  void dispose() {
    _titleTextController.dispose();
    _descriptionTextController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MediaQueryDataProvider(
      child: Builder(
        builder: (context) {
          return GalleryDialog(
            scrollableContent: [
              const SizedBox(height: 8),
              ..._buildFieldEditor(DescriptionField.title),
              ..._buildFieldEditor(DescriptionField.description),
              const SizedBox(height: 8),
            ],
            actions: [
              const CancelButton(),
              TextButton(
                onPressed: fields.isEmpty ? null : () => _submit(context),
                child: Text(context.l10n.applyButtonLabel),
              ),
            ],
          );
        },
      ),
    );
  }

  List<Widget> _buildFieldEditor(DescriptionField field) {
    final editing = fields.contains(field);
    return [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: LabeledCheckbox(
          value: editing,
          onChanged: (v) => setState(() {
            if (editing) {
              fields.remove(field);
            } else {
              fields.add(field);
            }
          }),
          text: _fieldName(field),
        ),
      ),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: TextField(
          controller: _fieldController(field),
          decoration: const InputDecoration(
            border: OutlineInputBorder(),
          ),
          maxLines: null,
          enabled: editing,
        ),
      ),
    ];
  }

  TextEditingController _fieldController(DescriptionField field) {
    switch (field) {
      case .title:
        return _titleTextController;
      case .description:
        return _descriptionTextController;
    }
  }

  String _fieldName(DescriptionField field) {
    final l10n = context.l10n;
    return switch (field) {
      DescriptionField.title => l10n.viewerInfoLabelTitle,
      DescriptionField.description => l10n.viewerInfoLabelDescription,
    };
  }

  void _submit(BuildContext context) {
    final modifier = Map.fromEntries(
      fields.map((field) {
        final text = _fieldController(field).text;
        final String? conditionalValue;
        if (text.isEmpty) {
          conditionalValue = null;
        } else {
          conditionalValue = text;
        }
        return MapEntry(field, conditionalValue);
      }),
    );
    return Navigator.maybeOf(context)?.pop<Map<DescriptionField, String?>>(modifier);
  }
}
