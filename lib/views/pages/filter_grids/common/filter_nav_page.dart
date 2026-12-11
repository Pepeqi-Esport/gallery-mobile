import 'package:gallery/app/models/filters/container/album_group.dart';
import 'package:gallery/app/models/filters/container/group_base.dart';
import 'package:gallery/app/models/filters/covered/stored_album.dart';
import 'package:gallery/app/models/filters/filters.dart';
import 'package:gallery/app/models/selection.dart';
import 'package:gallery/app/models/settings/settings.dart';
import 'package:gallery/app/models/source/collection_source.dart';
import 'package:gallery/app/utils/time_utils.dart';
import 'package:gallery/views/pages/collection/collection_page.dart';
import 'package:gallery/views/components/common/action_mixins/feedback.dart';
import 'package:gallery/views/components/common/action_mixins/vault_aware.dart';
import 'package:gallery/views/components/common/extensions/build_context.dart';
import 'package:gallery/views/components/common/identity/filter_chip.dart';
import 'package:gallery/app/providers/filter_group_provider.dart';
import 'package:gallery/app/providers/query_provider.dart';
import 'package:gallery/app/providers/selection_provider.dart';
import 'package:gallery/views/pages/filter_grids/common/action_delegates/chip_set.dart';
import 'package:gallery/views/pages/filter_grids/common/app_bar.dart';
import 'package:gallery/views/pages/filter_grids/common/filter_grid_page.dart';
import 'package:gallery/views/pages/filter_grids/common/section_keys.dart';
import 'package:model/model.dart';
import 'package:collection/collection.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class FilterNavigationPage<T extends CollectionFilter, CSAD extends ChipSetActionDelegate<T>> extends StatefulWidget {
  final CollectionSource source;
  final String title;
  final SortFactor sortFactor;
  final bool showHeaders;
  final CSAD actionDelegate;
  final Map<ChipSectionKey, List<FilterGridItem<T>>> filterSections;
  final Set<T>? newFilters;
  final Widget Function() emptyBuilder;

  const new({
    super.key,
    required this.source,
    required this.title,
    required this.sortFactor,
    this.showHeaders = false,
    required this.actionDelegate,
    required this.filterSections,
    this.newFilters,
    required this.emptyBuilder,
  });

  @override
  State<FilterNavigationPage<T, CSAD>> createState() => _FilterNavigationPageState<T, CSAD>();

  static int compareFiltersByDate(FilterGridItem<CollectionFilter> a, FilterGridItem<CollectionFilter> b) {
    final c = (b.entry?.bestDate ?? epoch).compareTo(a.entry?.bestDate ?? epoch);
    if (c != 0) {
      return c;
    } else {
      return a.filter.compareTo(b.filter);
    }
  }

  static int compareFiltersByEntryCount(MapEntry<CollectionFilter, num> a, MapEntry<CollectionFilter, num> b) {
    final c = b.value.compareTo(a.value);
    if (c != 0) {
      return c;
    } else {
      return a.key.compareTo(b.key);
    }
  }

  static int compareFiltersBySize(MapEntry<CollectionFilter, num> a, MapEntry<CollectionFilter, num> b) {
    final c = b.value.compareTo(a.value);
    if (c != 0) {
      return c;
    } else {
      return a.key.compareTo(b.key);
    }
  }

  static int compareFiltersByName(FilterGridItem<CollectionFilter> a, FilterGridItem<CollectionFilter> b) {
    // assume we compare context-independent labels
    return compareAsciiUpperCaseNatural(a.filter.universalLabel, b.filter.universalLabel);
  }

  static int compareFiltersByPath<T extends CollectionFilter>(FilterGridItem<T> a, FilterGridItem<T> b) {
    if (T == AlbumBaseFilter) {
      final filterA = a.filter;
      final filterB = b.filter;
      final String pathA;
      if (filterA is StoredAlbumFilter) {
        pathA = filterA.album;
      } else {
        pathA = '';
      }
      final String pathB;
      if (filterB is StoredAlbumFilter) {
        pathB = filterB.album;
      } else {
        pathB = '';
      }
      final c = pathA.compareTo(pathB);
      if (c != 0) {
        return c;
      } else {
        return a.filter.compareTo(b.filter);
      }
    }
    return 0;
  }

  static List<FilterGridItem<T>> sort<T extends CollectionFilter, CSAD extends ChipSetActionDelegate<T>>(
    SortFactor sortFactor,
    bool reverse,
    CollectionSource source,
    Set<T> filters,
  ) {
    List<FilterGridItem<T>> toGridItem(CollectionSource source, Set<T> filters, {required bool resolveRecent}) {
      return filters
          .map(
            (filter) => FilterGridItem(
              filter,
              // Name/path sorts don't need recent entries up front; covers resolve lazily per tile.
              resolveRecent ? source.recentEntry(filter) : null,
            ),
          )
          .toList();
    }

    List<FilterGridItem<T>> allMapEntries = [];
    switch (sortFactor) {
      case .chipName:
        allMapEntries = toGridItem(source, filters, resolveRecent: false)..sort(compareFiltersByName);
      case .date:
        allMapEntries = toGridItem(source, filters, resolveRecent: true)..sort(compareFiltersByDate);
      case .count:
        final filtersWithCount = List.of(filters.map((filter) => MapEntry(filter, source.count(filter))));
        filtersWithCount.sort(compareFiltersByEntryCount);
        filters = filtersWithCount.map((kv) => kv.key).toSet();
        allMapEntries = toGridItem(source, filters, resolveRecent: true);
      case .size:
        final filtersWithSize = List.of(filters.map((filter) => MapEntry(filter, source.size(filter))));
        filtersWithSize.sort(compareFiltersBySize);
        filters = filtersWithSize.map((kv) => kv.key).toSet();
        allMapEntries = toGridItem(source, filters, resolveRecent: true);
      case .path:
        allMapEntries = toGridItem(source, filters, resolveRecent: false)..sort(compareFiltersByPath);
      case .albumItemName:
      case .rating:
      case .duration:
      case .random:
        throw UnimplementedError();
    }
    if (reverse) {
      allMapEntries = allMapEntries.reversed.toList();
    }
    return allMapEntries;
  }
}

class _FilterNavigationPageState<T extends CollectionFilter, CSAD extends ChipSetActionDelegate<T>> extends State<FilterNavigationPage<T, CSAD>> with FeedbackMixin, VaultAwareMixin {
  final ValueNotifier<double> _appBarHeightNotifier = ValueNotifier(0);

  @override
  void dispose() {
    _appBarHeightNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SelectionProvider<FilterGridItem<T>>(
      child: Builder(
        builder: (context) {
          final animate = context.select<Settings, bool>((v) => v.animate);
          final scrollController = PrimaryScrollController.of(context);
          final HeroType heroTypeValue;
          if (animate) {
            heroTypeValue = HeroType.onTap;
          } else {
            heroTypeValue = HeroType.never;
          }
          return QueryProvider(
            startEnabled: settings.getShowTitleQuery(context.currentRouteName!),
            child: FilterGridPage<T>(
              appBar: FilterGridAppBar<T, CSAD>(
                source: widget.source,
                title: widget.title,
                actionDelegate: widget.actionDelegate,
                appBarHeightNotifier: _appBarHeightNotifier,
                scrollController: scrollController,
                onGroupCrumbTap: (context, filter) {
                  final selection = context.read<Selection<FilterGridItem<T>>?>();
                  if (selection == null || !selection.isSelecting) {
                    Navigator.maybeOf(context)?.push(_buildCollectionPageRoute(filter));
                  }
                },
              ),
              appBarHeightNotifier: _appBarHeightNotifier,
              scrollController: scrollController,
              sections: widget.filterSections,
              newFilters: widget.newFilters ?? {},
              sortFactor: widget.sortFactor,
              showHeaders: widget.showHeaders,
              selectable: true,
              emptyBuilder: () => ValueListenableBuilder<SourceState>(
                valueListenable: widget.source.stateNotifier,
                builder: (context, sourceState, child) {
                  if (sourceState != SourceState.loading) {
                    return widget.emptyBuilder();
                  } else {
                    return const SizedBox();
                  }
                },
              ),
              // do not always enable hero, otherwise unwanted hero gets triggered
              // when using `Show in [...]` action from a chip in the Collection filter bar
              heroType: heroTypeValue,
              onTileTap: (gridItem, navigate) async {
                final selection = context.read<Selection<FilterGridItem<T>>?>();
                if (selection != null && selection.isSelecting) {
                  selection.toggleSelection(gridItem);
                } else {
                  final filter = gridItem.filter;
                  if (!await unlockFilter(context, filter)) return;

                  if (filter is GroupBaseFilter) {
                    context.read<FilterGroupNotifier>().value = filter.uri;
                  } else {
                    navigate(_buildCollectionPageRoute(filter));
                  }
                }
              },
            ),
          );
        },
      ),
    );
  }

  Route _buildCollectionPageRoute(CollectionFilter filter) {
    return MaterialPageRoute(
      settings: const RouteSettings(name: CollectionPage.routeName),
      builder: (context) => CollectionPage(
        source: context.read<CollectionSource>(),
        filters: {filter},
      ),
    );
  }
}
