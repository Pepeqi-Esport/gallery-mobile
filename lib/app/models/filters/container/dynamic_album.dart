import 'package:gallery/app/models/filters/container/album_group.dart';
import 'package:gallery/app/models/filters/container/container.dart';
import 'package:gallery/app/models/filters/covered/covered.dart';
import 'package:gallery/app/models/filters/filters.dart';
import 'package:gallery/config/theme/icons.dart';
import 'package:flutter/widgets.dart';

// a dynamic album can act as:
// - an alias, when inner filter is a simple filter,
// - a combination, when inner filter is a container.
class DynamicAlbumFilter extends CollectionFilter with ContainerFilter, CoveredFilter, AlbumBaseFilter {
  static const type = 'dynamic_album';

  final String name;
  final CollectionFilter filter;

  @override
  List<Object?> get props => [name, filter, reversed];

  new(this.name, this.filter, {super.reversed = false});

  static DynamicAlbumFilter? fromMap(Map<String, Object?> json) {
    final filter = CollectionFilter.fromJson(json['filter']);
    if (filter == null) return null;

    return DynamicAlbumFilter(
      json['name'] as String,
      filter,
      reversed: json['reversed'] as bool? ?? false,
    );
  }

  @override
  Map<String, Object?> toJsonMap() => {
    'type': type,
    'name': name,
    'filter': filter.toJsonMap(),
    if (reversed) 'reversed': reversed,
  };

  @override
  EntryPredicate get positiveTest => filter.test;

  @override
  bool get exclusiveProp => false;

  @override
  String get universalLabel => name;

  @override
  Widget? iconBuilder(BuildContext context, double size, {bool allowGenericIcon = true}) {
    if (allowGenericIcon) {
      return Icon(AIcons.dynamicAlbum, size: size);
    } else {
      return null;
    }
  }

  @override
  String get category => type;

  @override
  String get key => '$type-$reversed-$name';

  // container

  @override
  Set<CollectionFilter> get innerFilters => {filter};

  @override
  DynamicAlbumFilter? replaceFilters(CollectionFilter? Function(CollectionFilter oldFilter) toElement) {
    final newFilter = toElement(filter);
    if (newFilter != null) {
      return DynamicAlbumFilter(name, newFilter, reversed: reversed);
    } else {
      return null;
    }
  }
}
