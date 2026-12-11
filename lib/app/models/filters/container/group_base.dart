import 'package:gallery/app/models/filters/container/container.dart';
import 'package:gallery/app/models/filters/container/set_or.dart';
import 'package:gallery/app/models/filters/covered/covered.dart';
import 'package:gallery/app/models/filters/filters.dart';
import 'package:gallery/app/models/grouping/common.dart';
import 'package:gallery/config/theme/icons.dart';
import 'package:flutter/widgets.dart';

abstract class GroupBaseFilter extends CollectionFilter with ContainerFilter, CoveredFilter {
  final Uri uri;
  final SetOrFilter filter;
  late final String _name;

  // do not include contextual `filter` to `props`
  // stringify URI because its runtime type is undetermined and different types falsify equality checks
  @override
  List<Object?> get props => [uri.toString(), reversed];

  new(this.uri, this.filter, {super.reversed = false}) {
    _name = FilterGrouping.getGroupName(uri) ?? '';
  }

  @override
  EntryPredicate get positiveTest => filter.test;

  @override
  bool get exclusiveProp => false;

  @override
  String get universalLabel => _name;

  @override
  Widget? iconBuilder(BuildContext context, double size, {bool allowGenericIcon = true}) {
    if (allowGenericIcon) {
      return Icon(AIcons.group, size: size);
    } else {
      return null;
    }
  }

  @override
  String get key => '$category-$reversed-$uri';

  // container

  @override
  Set<CollectionFilter> get innerFilters => {filter};

  // serialization

  static (Uri, SetOrFilter, bool)? fromMap(Map<String, Object?> json) {
    final filter = CollectionFilter.fromJson(json['filter']);
    if (filter == null || filter is! SetOrFilter) return null;

    final uriString = json['uri'];
    final Uri? uri;
    if (uriString is String) {
      uri = Uri.tryParse(uriString);
    } else {
      uri = null;
    }
    if (uri == null) return null;

    final reversed = json['reversed'] as bool? ?? false;
    return (uri, filter, reversed);
  }

  @override
  Map<String, Object?> toJsonMap() => {
    'type': category,
    'uri': uri.toString(),
    'filter': filter.toJsonMap(),
    if (reversed) 'reversed': reversed,
  };
}
