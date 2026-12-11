import 'package:flutter/foundation.dart';

class GeoEntry<T> {
  T? entry;
  final double? latitude;
  final double? longitude;
  final bool? isCluster;
  final int? clusterId;
  final int? pointsSize;
  final String? markerId;
  final String? childMarkerId;

  new({
    this.entry,
    this.latitude,
    this.longitude,
    this.isCluster = false,
    this.clusterId,
    this.pointsSize,
    this.markerId,
    this.childMarkerId,
  });

  @override
  String toString() => '$runtimeType#${shortHash(this)}{isCluster=$isCluster, lat=$latitude, lng=$longitude, clusterId=$clusterId, pointsSize=$pointsSize, markerId=$markerId, childMarkerId=$childMarkerId}';
}
