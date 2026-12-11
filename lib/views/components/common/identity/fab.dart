import 'package:material_ui/material_ui.dart';

class GalleryFab extends StatelessWidget {
  final String tooltip;
  final Widget icon;
  final VoidCallback? onPressed;

  const new({
    super.key,
    required this.tooltip,
    required this.icon,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final Color? backgroundColorValue;
    if (onPressed != null) {
      backgroundColorValue = null;
    } else {
      backgroundColorValue = Theme.of(context).disabledColor;
    }
    return TooltipTheme(
      data: TooltipTheme.of(context).copyWith(
        preferBelow: false,
      ),
      child: FloatingActionButton(
        tooltip: tooltip,
        backgroundColor: backgroundColorValue,
        onPressed: onPressed,
        child: icon,
      ),
    );
  }
}
