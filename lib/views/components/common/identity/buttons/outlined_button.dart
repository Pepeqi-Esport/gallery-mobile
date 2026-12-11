import 'package:material_ui/material_ui.dart';

class const GalleryOutlinedButton({
  super.key,
  final Widget? icon,
  required final String label,
  required final VoidCallback? onPressed,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final foreground = WidgetStateProperty.resolveWith<Color>((states) {
      if (states.contains(WidgetState.disabled)) {
        return theme.disabledColor;
      } else {
        return theme.colorScheme.onSurface;
      }
    });
    final style = ButtonStyle(
      foregroundColor: foreground,
      iconColor: foreground,
      side: WidgetStateProperty.resolveWith<BorderSide>((states) {
        final Color colorValue;
        if (states.contains(WidgetState.disabled)) {
          colorValue = theme.disabledColor;
        } else {
          colorValue = theme.colorScheme.primary;
        }
        return BorderSide(
          color: colorValue,
        );
      }),
    );
    if (icon != null) {
      return OutlinedButton.icon(onPressed: onPressed, style: style, icon: icon!, label: Text(label));
    } else {
      return OutlinedButton(onPressed: onPressed, style: style, child: Text(label));
    }
  }
}
