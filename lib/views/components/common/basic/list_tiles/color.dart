import 'package:gallery/app/models/settings/settings.dart';
import 'package:gallery/config/theme/text.dart';
import 'package:gallery/views/components/common/basic/color_indicator.dart';
import 'package:gallery/views/components/common/basic/list_tiles/common.dart';
import 'package:gallery/views/components/common/extensions/build_context.dart';
import 'package:gallery/views/components/dialogs/app_dialog.dart';
import 'package:flex_color_picker/flex_color_picker.dart' show ColorPicker, ColorPickerType, ColorPickerCopyPasteBehavior;
import 'package:material_ui/material_ui.dart';

class const ColorListTile({
  super.key,
  required final TitleBuilder title,
  required final Color value,
  required final ValueSetter<Color> onChanged,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(title(context) ?? AText.valueNotAvailable),
      trailing: ColorIndicator(
        value: value,
      ),
      contentPadding: const EdgeInsetsDirectional.only(start: 16, end: 36 - ColorIndicator.radius),
      onTap: () async {
        final color = await showGalleryDialog<Color>(
          context: context,
          builder: (context) => ColorPickerDialog(
            initialValue: value,
          ),
          routeSettings: const RouteSettings(name: ColorPickerDialog.routeName),
        );
        if (color != null) {
          onChanged(color);
        }
      },
    );
  }
}

class const ColorPickerDialog({
  super.key,
  required final Color initialValue,
}) extends StatefulWidget {
  static const routeName = '/dialog/pick_color';

  @override
  State<ColorPickerDialog> createState() => _ColorPickerDialogState();
}

class _ColorPickerDialogState extends State<ColorPickerDialog> {
  late Color color;

  @override
  void initState() {
    super.initState();
    color = widget.initialValue;
  }

  @override
  Widget build(BuildContext context) {
    final useTvLayout = settings.useTvLayout;
    final Map<ColorPickerType, bool> pickersEnabledValue;
    if (useTvLayout) {
      pickersEnabledValue = const {ColorPickerType.primary : true, ColorPickerType.accent : false};
    } else {
      pickersEnabledValue = const {ColorPickerType.primary : false, ColorPickerType.accent : false, ColorPickerType.wheel : true};
    }
    final SizedBox? subheadingValue;
    if (useTvLayout) {
      subheadingValue = const SizedBox(height: 16);
    } else {
      subheadingValue = null;
    }
    return GalleryDialog(
      scrollableContent: [
        ColorPicker(
          color: color,
          onColorChanged: (v) => color = v,
          // Color picker types shown and used by the color picker.
          pickersEnabled: pickersEnabledValue,
          // Picker action buttons and copy paste behavior.
          copyPasteBehavior: const ColorPickerCopyPasteBehavior(copyFormat: .hexRRGGBB),
          // Picker item and wheel picker properties.
          hasBorder: true,
          borderRadius: 20,
          // Title, headings and sub headings used by the color picker.
          subheading: subheadingValue,
          // Toggles to show color names and codes and their text styles.
          showColorCode: true,
        ),
      ],
      actions: [
        const CancelButton(),
        TextButton(
          onPressed: () => Navigator.maybeOf(context)?.pop<Color>(color),
          child: Text(context.l10n.applyButtonLabel),
        ),
      ],
    );
  }
}
