import 'package:gallery/views/components/common/basic/text/fading_line.dart';
import 'package:gallery/views/components/common/extensions/build_context.dart';
import 'package:gallery/views/components/dialogs/app_dialog.dart';
import 'package:gallery/views/components/dialogs/selection_dialogs/common.dart';
import 'package:material_ui/material_ui.dart';

class const GalleryMultiSelectionDialog<T>({
  super.key,
  required final Set<T> initialValue,
  required final Map<T, String> options,
  final IconBuilder<T>? optionLeadingBuilder,
  final TextBuilder<T>? optionSubtitleBuilder,
  final String? title,
  final String? message,
  final bool? dense,
}) extends StatefulWidget {
  static const routeName = '/dialog/multi_selection';

  @override
  State<GalleryMultiSelectionDialog<T>> createState() => _GalleryMultiSelectionDialogState<T>();
}

class _GalleryMultiSelectionDialogState<T> extends State<GalleryMultiSelectionDialog<T>> {
  late Set<T> _selectedValues;

  @override
  void initState() {
    super.initState();
    _selectedValues = widget.initialValue;
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.title;
    final message = widget.message;
    final double verticalPadding;
    if ((title == null && message == null)) {
      verticalPadding = GalleryDialog.cornerRadius.y / 2;
    } else {
      verticalPadding = .0;
    }
    return GalleryDialog(
      title: title,
      scrollableContent: [
        if (verticalPadding != 0) SizedBox(height: verticalPadding),
        if (message != null)
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(message),
          ),
        ...widget.options.entries.map((kv) {
          final value = kv.key;
          final titleText = kv.value;
          final leading = widget.optionLeadingBuilder?.call(value);
          final subtitle = widget.optionSubtitleBuilder?.call(value);

          Widget title = Text(titleText);
          if (leading != null) {
            title = Row(
              children: [
                Icon(leading),
                const SizedBox(width: 16),
                Expanded(child: title),
              ],
            );
          }

          final FadingLine? subtitleValue;
          if (subtitle != null) {
            subtitleValue = FadingLine(subtitle);
          } else {
            subtitleValue = null;
          }
          return SwitchListTile(
            value: _selectedValues.contains(value),
            onChanged: (v) {
              if (v) {
                _selectedValues.add(value);
              } else {
                _selectedValues.remove(value);
              }
              setState(() {});
            },
            title: Align(
              alignment: .centerStart,
              child: title,
            ),
            subtitle: subtitleValue,
            dense: widget.dense,
          );
        }),
        if (verticalPadding != 0) SizedBox(height: verticalPadding),
      ],
      actions: [
        const CancelButton(),
        TextButton(
          onPressed: () {
            final result = widget.options.keys.where(_selectedValues.contains).toSet();
            return Navigator.maybeOf(context)?.pop<Set<T>>(result);
          },
          child: Text(context.l10n.applyButtonLabel),
        ),
      ],
    );
  }
}
