import 'package:gallery/app/models/settings/settings.dart';
import 'package:gallery/config/theme/themes.dart';
import 'package:gallery/views/components/common/extensions/theme.dart';
import 'package:gallery/views/components/common/fx/blurred.dart';
import 'package:gallery/views/components/common/fx/borders.dart';
import 'package:material_ui/material_ui.dart';

class OverlayButton extends StatefulWidget {
  final Animation<double> scale;
  final BorderRadius? borderRadius;
  final FocusNode? focusNode;
  final Widget child;

  const new({
    super.key,
    this.scale = kAlwaysCompleteAnimation,
    this.borderRadius,
    this.focusNode,
    required this.child,
  });

  @override
  State<OverlayButton> createState() => _OverlayButtonState();

  // icon (24) + icon padding (8) + button padding (16)
  static double getSize(BuildContext context) => 48;
}

class _OverlayButtonState extends State<OverlayButton> {
  final ValueNotifier<bool> _focusedNotifier = ValueNotifier(false);

  @override
  void initState() {
    super.initState();
    _registerWidget(widget);
  }

  @override
  void didUpdateWidget(covariant OverlayButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    _unregisterWidget(oldWidget);
    _registerWidget(widget);
  }

  @override
  void dispose() {
    _unregisterWidget(widget);
    _focusedNotifier.dispose();
    super.dispose();
  }

  void _registerWidget(OverlayButton widget) {
    widget.focusNode?.addListener(_onFocusChanged);
  }

  void _unregisterWidget(OverlayButton widget) {
    widget.focusNode?.removeListener(_onFocusChanged);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final borderRadius = widget.borderRadius;

    final blurred = settings.enableBlurEffect;
    final overlayBackground = Themes.overlayBackgroundColor(
      brightness: colorScheme.brightness,
      blurred: blurred,
    );

    return Theme(
      data: theme.copyWith(
        colorScheme: colorScheme.copyWith(
          onSurfaceVariant: colorScheme.onSurface,
        ),
      ),
      child: ScaleTransition(
        scale: widget.scale,
        child: ValueListenableBuilder<bool>(
          valueListenable: _focusedNotifier,
          builder: (context, focused, child) {
            final int conditionalValue;
            if (focused) {
              conditionalValue = 3;
            } else {
              conditionalValue = 1;
            }
            final border = GalleryBorder.border(
              context,
              width: GalleryBorder.curvedBorderWidth(context) * (conditionalValue),
            );
            if (borderRadius != null) {
              return BlurredRRect(enabled: blurred, borderRadius: borderRadius, child: Material(type: MaterialType.button, borderRadius: borderRadius, color: overlayBackground, child: AnimatedContainer(foregroundDecoration: BoxDecoration(border: border, borderRadius: borderRadius), duration: const Duration(milliseconds: 200), child: widget.child)));
            } else {
              return BlurredOval(enabled: blurred, child: Material(type: MaterialType.circle, color: overlayBackground, child: AnimatedContainer(foregroundDecoration: BoxDecoration(border: border, shape: BoxShape.circle), duration: const Duration(milliseconds: 200), child: widget.child)));
            }
          },
        ),
      ),
    );
  }

  void _onFocusChanged() => _focusedNotifier.value = widget.focusNode?.hasFocus ?? false;
}

class ScalingOverlayTextButton extends StatelessWidget {
  final Animation<double> scale;
  final VoidCallback? onPressed;
  final Widget child;

  const new({
    super.key,
    required this.scale,
    this.onPressed,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return SizeTransition(
      sizeFactor: scale,
      child: OverlayTextButton(
        onPressed: onPressed,
        child: child,
      ),
    );
  }
}

class OverlayTextButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final Widget child;

  const new({
    super.key,
    this.onPressed,
    required this.child,
  });

  static const _borderRadius = 123.0;
  static final _minSize = WidgetStateProperty.all<Size>(const Size(kMinInteractiveDimension, kMinInteractiveDimension));

  @override
  Widget build(BuildContext context) {
    final blurred = settings.enableBlurEffect;
    final theme = Theme.of(context);
    final foreground = theme.colorScheme.onSurface;
    final WidgetStateProperty<Color>? overlayColorValue;
    if (theme.isDark) {
      overlayColorValue = WidgetStateProperty.all<Color>(Colors.white.withValues(alpha: .12));
    } else {
      overlayColorValue = null;
    }
    return BlurredRRect.all(
      enabled: blurred,
      borderRadius: _borderRadius,
      child: OutlinedButton(
        onPressed: onPressed,
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.all<Color>(Themes.overlayBackgroundColor(brightness: theme.brightness, blurred: blurred)),
          foregroundColor: WidgetStateProperty.all<Color>(foreground),
          overlayColor: overlayColorValue,
          minimumSize: _minSize,
          iconColor: WidgetStateProperty.all<Color>(foreground),
          side: WidgetStateProperty.all<BorderSide>(GalleryBorder.curvedSide(context)),
          shape: WidgetStateProperty.all<OutlinedBorder>(
            const RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(_borderRadius)),
            ),
          ),
        ),
        child: child,
      ),
    );
  }
}
