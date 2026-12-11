import 'package:map/map.dart';
import 'package:latlong2/latlong.dart' as ll;
import 'package:material_ui/material_ui.dart';

class const EntryGoogleMap<T>({
  super.key,
  required final GalleryMapController controller,
  required final Listenable clusterListenable,
  required final ValueNotifier<ZoomedBounds> boundsNotifier,
  final double? minZoom,
  final double? maxZoom,
  required final EntryMapStyle style,
  required final TransitionBuilder decoratorBuilder,
  required final WidgetBuilder buttonPanelBuilder,
  required final MarkerClusterBuilder<T> markerClusterBuilder,
  required final MarkerWidgetBuilder<T> markerWidgetBuilder,
  required final MarkerImageReadyChecker<T> markerImageReadyChecker,
  required final ValueNotifier<ll.LatLng?>? dotLocationNotifier,
  required final ValueNotifier<List<GeoTrack>> tracksNotifier,
  final ValueNotifier<double>? overlayOpacityNotifier,
  final MapOverlay? overlayEntry,
  final UserZoomChangeCallback? onUserZoomChange,
  final MapTapCallback? onMapTap,
  final MarkerTapCallback<T>? onMarkerTap,
  final MarkerLongPressCallback<T>? onMarkerLongPress,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return const SizedBox.shrink();
  }
}
