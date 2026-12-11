import 'package:gallery/app/models/entry/entry.dart';
import 'package:gallery/app/models/source/collection_lens.dart';
import 'package:map/map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

class const GeoMap({
  super.key,
  required final GalleryMapController controller,
  final CollectionLens? collection,
  final List<GalleryEntry>? entries,
  required final Size availableSize,
  final LatLng? initialCenter,
  final double? initialZoom,
  required final ValueNotifier<bool> isAnimatingNotifier,
  final ValueNotifier<LatLng?>? dotLocationNotifier,
  final ValueNotifier<double>? overlayOpacityNotifier,
  final MapOverlay? overlayEntry,
  final List<GeoTrack>? tracks,
  final UserZoomChangeCallback? onUserZoomChange,
  final MapTapCallback? onMapTap,
  final void Function(
    LatLng markerLocation,
    GalleryEntry markerEntry,
  )?
  onMarkerTap,
  final void Function(
    LatLng markerLocation,
    GalleryEntry markerEntry,
    Set<GalleryEntry> clusterEntries,
    Offset tapLocalPosition,
    WidgetBuilder markerBuilder,
  )?
  onMarkerLongPress,
  final void Function(BuildContext context)? openMapPage,
}) extends StatelessWidget {
  static const markerArrowSize = MapThemeData.markerArrowSize;
  static const markerImageExtent = MapThemeData.markerImageExtent;

  @override
  Widget build(BuildContext context) {
    return const SizedBox.shrink();
  }
}
