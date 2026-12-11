import 'package:gallery/config/theme/durations.dart';
import 'package:gallery/views/components/common/extensions/build_context.dart';
import 'package:gallery/views/components/common/extensions/theme.dart';
import 'package:gallery/app/providers/media_query_data_provider.dart';
import 'package:model/model.dart';
import 'package:utils/utils.dart';
import 'package:material_ui/material_ui.dart';

class const FixedExtentScaleOverlay({
  super.key,
  required final TileLayout tileLayout,
  required final Offset tileCenter,
  required final Rect contentRect,
  required final ValueNotifier<Size> scaledSizeNotifier,
  required final Widget Function(Offset center, Size tileSize, Widget child) gridBuilder,
  required final Widget Function(Size scaledTileSize) builder,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final xMin = contentRect.left;
    final xMax = contentRect.right;
    final Offset gradientCenterValue;
    if (tileLayout == .grid) {
      gradientCenterValue = tileCenter;
    } else {
      final double conditionalValue;
      if (context.isRtl) {
        conditionalValue = xMax;
      } else {
        conditionalValue = xMin;
      }
      gradientCenterValue = Offset(conditionalValue, tileCenter.dy);
    }
    return MediaQueryDataProvider(
      child: IgnorePointer(
        child: _OverlayBackground(
          gradientCenter: gradientCenterValue,
          child: ValueListenableBuilder<Size>(
            valueListenable: scaledSizeNotifier,
            builder: (context, scaledSize, child) {
              final width = scaledSize.width;
              final height = scaledSize.height;
              // keep scaled thumbnail within the screen
              var dx = .0;
              if (tileCenter.dx - width / 2 < xMin) {
                dx = xMin - (tileCenter.dx - width / 2);
              } else if (tileCenter.dx + width / 2 > xMax) {
                dx = xMax - (tileCenter.dx + width / 2);
              }
              final clampedCenter = tileCenter.translate(dx, 0);

              var child = builder(scaledSize);
              child = Stack(
                children: [
                  Positioned(
                    left: clampedCenter.dx - width / 2,
                    top: clampedCenter.dy - height / 2,
                    child: DefaultTextStyle(
                      style: const TextStyle(),
                      child: child,
                    ),
                  ),
                ],
              );
              child = gridBuilder(clampedCenter, scaledSize, child);
              return child;
            },
          ),
        ),
      ),
    );
  }
}

class const _OverlayBackground({
  required final Offset gradientCenter,
  required final Widget child,
}) extends StatefulWidget {
  @override
  State<_OverlayBackground> createState() => _OverlayBackgroundState();
}

class _OverlayBackgroundState extends State<_OverlayBackground> {
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => setState(() => _initialized = true));
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      decoration: _buildBackgroundDecoration(context),
      duration: ADurations.scalingGridBackgroundAnimation,
      child: widget.child,
    );
  }

  BoxDecoration _buildBackgroundDecoration(BuildContext context) {
    final isDark = Theme.of(context).isDark;
    final gradientCenter = widget.gradientCenter;
    if (_initialized) {
      final List<Color> colorsValue;
      if (isDark) {
        colorsValue = const [Colors.black, Colors.black54];
      } else {
        colorsValue = const [Colors.white, Colors.white38];
      }
      return BoxDecoration(gradient: RadialGradient(center: FractionalOffset.fromOffsetAndSize(gradientCenter, MediaQuery.sizeOf(context)), radius: 1, colors: colorsValue));
    } else {
      final List<Color> colorsValue2;
      if (isDark) {
        colorsValue2 = const [ColorUtils.transparentBlack, ColorUtils.transparentBlack];
      } else {
        colorsValue2 = const [ColorUtils.transparentWhite, ColorUtils.transparentWhite];
      }
      return BoxDecoration(gradient: RadialGradient(colors: colorsValue2));
    }
  }
}
