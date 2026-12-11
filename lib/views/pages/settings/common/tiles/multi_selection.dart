import 'package:gallery/app/models/settings/settings.dart';
import 'package:gallery/config/theme/text.dart';
import 'package:gallery/views/components/common/basic/list_tiles/common.dart';
import 'package:gallery/views/components/common/identity/list_subtitle.dart';
import 'package:gallery/views/components/dialogs/selection_dialogs/common.dart';
import 'package:gallery/views/components/dialogs/selection_dialogs/multi_selection.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class const SettingsMultiSelectionListTile<T>({
  super.key,
  required final List<T> values,
  required final String Function(BuildContext, T) getName,
  required final Set<T> Function(BuildContext, Settings) selector,
  required final ValueChanged<Set<T>> onSelection,
  required final TitleBuilder tileTitle,
  final String? noneSubtitle,
  final String? dialogTitle,
  final IconBuilder<T>? optionLeadingBuilder,
  final TextBuilder<T>? optionSubtitleBuilder,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Selector<Settings, Set<T>>(
      selector: selector,
      builder: (context, current, child) {
        final String? subtitle;
        if (current.isEmpty) {
          subtitle = noneSubtitle;
        } else {
          subtitle = current.map((v) => getName(context, v)).join(AText.separator);
        }
        final GalleryListSubtitle? subtitleValue;
        if (subtitle != null) {
          subtitleValue = GalleryListSubtitle(subtitle);
        } else {
          subtitleValue = null;
        }
        return ListTile(
          title: Text(tileTitle(context) ?? AText.valueNotAvailable),
          subtitle: subtitleValue,
          onTap: () => showSelectionDialog<Set<T>>(
            context: context,
            builder: (context) => GalleryMultiSelectionDialog<T>(
              initialValue: current.toSet(),
              options: Map.fromEntries(values.map((v) => MapEntry(v, getName(context, v)))),
              optionLeadingBuilder: optionLeadingBuilder,
              optionSubtitleBuilder: optionSubtitleBuilder,
              title: dialogTitle,
            ),
            onSelection: onSelection,
          ),
        );
      },
    );
  }
}
