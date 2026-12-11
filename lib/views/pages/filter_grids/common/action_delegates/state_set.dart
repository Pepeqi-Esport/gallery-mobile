import 'package:gallery/app/models/filters/covered/location.dart';
import 'package:gallery/app/models/filters/filters.dart';
import 'package:gallery/app/models/settings/settings.dart';
import 'package:gallery/views/pages/filter_grids/common/action_delegates/chip_set.dart';
import 'package:gallery/views/pages/filter_grids/states_page.dart';
import 'package:model/model.dart';

class StateChipSetActionDelegate extends ChipSetActionDelegate<LocationFilter> {
  final Iterable<FilterGridItem<LocationFilter>> _items;

  new(Iterable<FilterGridItem<LocationFilter>> items) : _items = items;

  @override
  Iterable<FilterGridItem<LocationFilter>> get allItems => _items;

  @override
  String get settingsRouteKey => StateListPage.routeName;

  @override
  SortFactor get sortFactor => settings.stateSortFactor;

  @override
  set sortFactor(SortFactor factor) => settings.stateSortFactor = factor;

  @override
  bool get sortReverse => settings.stateSortReverse;

  @override
  set sortReverse(bool value) => settings.stateSortReverse = value;
}
