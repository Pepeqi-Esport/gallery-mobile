import 'dart:math';
import 'dart:ui';

import 'package:map/src/geo_utils.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:latlong2/latlong.dart';

@immutable
class const ZoomedBounds({
  required final LatLng sw,
  required final LatLng ne,
  required final double zoom,
  required final double rotation,
}) extends Equatable {
  // returns [southwestLng, southwestLat, northeastLng, northeastLat]
  List<double> get boundingBox => [sw.longitude, sw.latitude, ne.longitude, ne.latitude];

  // The projected center appears visually in the middle of the bounds.
  LatLng get projectedCenter {
    return LatLng((sw.latitude + ne.latitude) / 2, (sw.longitude + ne.longitude) / 2);
  }

  @override
  List<Object?> get props => [sw, ne, zoom, rotation];

  static const _collocationMaxDeltaThreshold = 360 / (2 << 19);

  factory fromPoints({
    required Set<LatLng> points,
    double collocationZoom = 20,
  }) {
    var west = .0, south = .0, east = .0, north = .0;
    var zoom = collocationZoom;

    if (points.isNotEmpty) {
      final first = points.first;
      west = first.longitude;
      south = first.latitude;
      east = first.longitude;
      north = first.latitude;

      for (var point in points) {
        final lng = point.longitude;
        final lat = point.latitude;
        if (lng < west) west = lng;
        if (lat < south) south = lat;
        if (lng > east) east = lng;
        if (lat > north) north = lat;
      }

      final boundsDelta = max(north - south, east - west);
      if (boundsDelta > _collocationMaxDeltaThreshold) {
        zoom = max(1, log(360) / ln2 - log(boundsDelta) / ln2);
      }
    }
    return ZoomedBounds(
      sw: LatLng(south, west),
      ne: LatLng(north, east),
      zoom: zoom,
      rotation: 0,
    );
  }

  ZoomedBounds copyWith({
    LatLng? sw,
    LatLng? ne,
    double? zoom,
    double? rotation,
  }) {
    return ZoomedBounds(
      sw: sw ?? this.sw,
      ne: ne ?? this.ne,
      zoom: zoom ?? this.zoom,
      rotation: rotation ?? this.rotation,
    );
  }

  bool contains(LatLng location) => GeoUtils.contains(sw, ne, location);

  Size toDisplaySize() {
    return Size.zero;
  }

  Offset offset(LatLng location) {
    return Offset.zero;
  }
}
