import 'package:map/src/theme.dart';
import 'package:ui/ui.dart';
import 'package:material_ui/material_ui.dart';

class DotMarker extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return const GalleryDot(
      diameter: MapThemeData.markerDotDiameter,
      outerBorderWidth: MapThemeData.markerOuterBorderWidth,
      innerBorderWidth: MapThemeData.markerInnerBorderWidth,
      getOuterBorderColor: MapThemeData.markerThemedOuterBorderColor,
      getInnerBorderColor: MapThemeData.markerThemedInnerBorderColor,
    );
  }
}
