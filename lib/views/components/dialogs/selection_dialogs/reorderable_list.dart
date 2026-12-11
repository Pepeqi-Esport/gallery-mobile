import 'package:gallery/config/theme/icons.dart';
import 'package:gallery/config/theme/text.dart';
import 'package:gallery/views/components/common/extensions/build_context.dart';
import 'package:gallery/views/components/dialogs/app_dialog.dart';
import 'package:collection/collection.dart';
import 'package:material_ui/material_ui.dart';

class const GalleryReorderableListDialog<T>({
  super.key,
  required final List<T> initialValue,
  required final Map<T, String> options,
  final String? title,
  final String? confirmationButtonLabel,
}) extends StatefulWidget {
  static const routeName = '/dialog/reorderable_list';

  @override
  State<GalleryReorderableListDialog<T>> createState() => _GalleryReorderableListDialogState<T>();
}

class _GalleryReorderableListDialogState<T> extends State<GalleryReorderableListDialog<T>> {
  late List<T> items;

  Map<T, String> get options => widget.options;

  @override
  void initState() {
    super.initState();
    final initialValue = widget.initialValue;
    items = [
      ...initialValue,
      ...options.keys.whereNot(initialValue.contains),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.title;
    final double verticalPadding;
    if (title == null) {
      verticalPadding = GalleryDialog.cornerRadius.y / 2;
    } else {
      verticalPadding = .0;
    }
    return GalleryDialog(
      title: title,
      scrollableContent: [
        ReorderableListView.builder(
          padding: EdgeInsets.symmetric(vertical: verticalPadding),
          itemBuilder: (context, index) {
            final item = items[index];
            return ListTile(
              key: ValueKey(item),
              leading: const Icon(AIcons.dragHandle),
              title: Text(options[item] ?? AText.valueNotAvailable),
            );
          },
          itemCount: options.length,
          onReorderItem: (oldIndex, newIndex) => setState(
            () => items.insert(newIndex, items.removeAt(oldIndex)),
          ),
          shrinkWrap: true,
        ),
      ],
      actions: [
        const CancelButton(),
        TextButton(
          onPressed: () => Navigator.maybeOf(context)?.pop<List<T>>(items),
          child: Text(widget.confirmationButtonLabel ?? context.l10n.applyButtonLabel),
        ),
      ],
    );
  }
}
