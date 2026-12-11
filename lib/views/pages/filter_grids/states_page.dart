import 'package:gallery/app/helpers/geo/states.dart';
import 'package:gallery/app/models/filters/covered/location.dart';
import 'package:gallery/app/models/filters/filters.dart';
import 'package:gallery/app/models/settings/settings.dart';
import 'package:gallery/app/models/source/collection_source.dart';
import 'package:gallery/app/models/source/location/place.dart';
import 'package:gallery/config/theme/icons.dart';
import 'package:gallery/views/components/common/behaviour/deferred_body.dart';
import 'package:gallery/views/components/common/extensions/build_context.dart';
import 'package:gallery/views/components/common/identity/empty.dart';
import 'package:gallery/views/pages/filter_grids/common/action_delegates/state_set.dart';
import 'package:gallery/views/pages/filter_grids/common/filter_nav_page.dart';
import 'package:gallery/views/pages/filter_grids/common/filter_page_loading.dart';
import 'package:gallery/views/pages/filter_grids/common/section_keys.dart';
import 'package:model/model.dart';
import 'package:collection/collection.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class StateListPage extends StatelessWidget {
  static const routeName = '/states';

  final Set<String> countryCodes;

  const new({
    super.key,
    required this.countryCodes,
  });

  @override
  Widget build(BuildContext context) {
    final source = context.read<CollectionSource>();
    final title = context.l10n.statePageTitle;
    return DeferredBody<List<FilterGridItem<LocationFilter>>>(
      loadingBuilder: (context) => FilterPageLoadingShell(title: title),
      prepare: (context) => _getGridItems(source),
      contentBuilder: (context, _) {
        return Selector<Settings, (SortFactor, bool, Set<CollectionFilter>)>(
          selector: (context, s) => (s.stateSortFactor, s.stateSortReverse, s.pinnedFilters),
          shouldRebuild: (t1, t2) {
            // `Selector` by default uses `DeepCollectionEquality`, which does not go deep in collections within records
            const eq = DeepCollectionEquality();
            return !(eq.equals(t1.$1, t2.$1) && eq.equals(t1.$2, t2.$2) && eq.equals(t1.$3, t2.$3));
          },
          builder: (context, _, child) {
            return StreamBuilder<PlacesChangedEvent>(
              stream: source.eventBus.on<PlacesChangedEvent>(),
              builder: (context, _) {
                final gridItems = _getGridItems(source);
                return FilterNavigationPage<LocationFilter, StateChipSetActionDelegate>(
                  source: source,
                  title: title,
                  sortFactor: settings.stateSortFactor,
                  actionDelegate: StateChipSetActionDelegate(gridItems),
                  filterSections: _groupToSections(gridItems),
                  emptyBuilder: () => EmptyContent(
                    icon: AIcons.state,
                    text: context.l10n.stateEmpty,
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  List<FilterGridItem<LocationFilter>> _getGridItems(CollectionSource source) {
    final selectedStateCodes = countryCodes.expand((v) => GeoStates.stateCodesByCountryCode[v] ?? <String>{}).toSet();
    final filters = source.sortedStates.where((v) => selectedStateCodes.any(v.endsWith)).map((location) => LocationFilter(LocationLevel.state, location)).toSet();

    return FilterNavigationPage.sort(settings.stateSortFactor, settings.stateSortReverse, source, filters);
  }

  static Map<ChipSectionKey, List<FilterGridItem<LocationFilter>>> _groupToSections(Iterable<FilterGridItem<LocationFilter>> sortedMapEntries) {
    final pinned = settings.pinnedFilters.whereType<LocationFilter>();
    final byPin = groupBy<FilterGridItem<LocationFilter>, bool>(sortedMapEntries, (v) => pinned.contains(v.filter));
    final pinnedMapEntries = (byPin[true] ?? []);
    final unpinnedMapEntries = (byPin[false] ?? []);

    return {
      if (pinnedMapEntries.isNotEmpty || unpinnedMapEntries.isNotEmpty)
        const ChipSectionKey(): [
          ...pinnedMapEntries,
          ...unpinnedMapEntries,
        ],
    };
  }
}
