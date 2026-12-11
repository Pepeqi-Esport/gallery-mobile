import 'package:gallery/app/models/app_inventory.dart';
import 'package:gallery/app/models/covers.dart';
import 'package:gallery/app/models/dynamic_albums.dart';
import 'package:gallery/app/models/entry/extensions/props.dart';
import 'package:gallery/app/models/filters/container/album_group.dart';
import 'package:gallery/app/models/filters/container/dynamic_album.dart';
import 'package:gallery/app/models/filters/covered/stored_album.dart';
import 'package:gallery/app/models/filters/filters.dart';
import 'package:gallery/app/models/grouping/common.dart';
import 'package:gallery/app/models/settings/settings.dart';
import 'package:gallery/app/models/source/album.dart';
import 'package:gallery/app/models/source/collection_source.dart';
import 'package:gallery/config/theme/icons.dart';
import 'package:gallery/views/components/common/behaviour/deferred_body.dart';
import 'package:gallery/views/components/common/extensions/build_context.dart';
import 'package:gallery/views/components/common/identity/empty.dart';
import 'package:gallery/app/providers/filter_group_provider.dart';
import 'package:gallery/views/pages/filter_grids/common/action_delegates/album_set.dart';
import 'package:gallery/views/pages/filter_grids/common/enums.dart';
import 'package:gallery/views/pages/filter_grids/common/filter_nav_page.dart';
import 'package:gallery/views/pages/filter_grids/common/filter_page_loading.dart';
import 'package:gallery/views/pages/filter_grids/common/section_keys.dart';
import 'package:model/model.dart';
import 'package:collection/collection.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class AlbumListPage extends StatelessWidget {
  static const routeName = '/albums';

  final Uri? initialGroup;

  const new({
    super.key,
    required this.initialGroup,
  });

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<FilterGrouping>.value(value: albumGrouping),
        FilterGroupProvider(initialValue: initialGroup),
      ],
      child: Builder(
        // to access filter group provider from subtree context
        builder: (context) {
          final source = context.read<CollectionSource>();
          final title = context.l10n.albumPageTitle;
          return DeferredBody<({List<FilterGridItem<AlbumBaseFilter>> gridItems, Map<ChipSectionKey, List<FilterGridItem<AlbumBaseFilter>>> sections})>(
            loadingBuilder: (context) => FilterPageLoadingShell(title: title),
            prepare: (context) {
              // Heavy work runs while the loading shell is on screen.
              source.warmAlbumFilterSummaries();
              for (final album in source.rawAlbums) {
                source.getStoredAlbumDisplayName(context, album);
              }
              final groupUri = context.read<FilterGroupNotifier>().value;
              final gridItems = getGridItems(context, source, AlbumChipType.values.toSet(), groupUri);
              return (
                gridItems: gridItems,
                sections: groupToSections(context, source, gridItems),
              );
            },
            contentBuilder: (context, _) {
              return Selector<Settings, (ChipSectionFactor, SortFactor, bool, Set<CollectionFilter>, Set<CollectionFilter>)>(
                selector: (context, s) => (s.albumSectionFactor, s.albumSortFactor, s.albumSortReverse, s.hiddenFilters, s.pinnedFilters),
                shouldRebuild: (t1, t2) {
                  // `Selector` by default uses `DeepCollectionEquality`, which does not go deep in collections within records
                  const eq = DeepCollectionEquality();
                  return !(eq.equals(t1.$1, t2.$1) && eq.equals(t1.$2, t2.$2) && eq.equals(t1.$3, t2.$3) && eq.equals(t1.$4, t2.$4) && eq.equals(t1.$5, t2.$5));
                },
                builder: (context, _, child) {
                  return ListenableBuilder(
                    listenable: appInventory.areAppNamesReadyNotifier,
                    builder: (context, child) {
                      return ListenableBuilder(
                        listenable: Listenable.merge({albumGrouping, dynamicAlbums}),
                        builder: (context, child) => StreamBuilder<AlbumsChangedEvent>(
                          stream: source.eventBus.on<AlbumsChangedEvent>(),
                          builder: (context, _) {
                            final groupUri = context.watch<FilterGroupNotifier>().value;
                            // Caches were filled in prepare(); this rebuild stays cheap.
                            final gridItems = getGridItems(context, source, AlbumChipType.values.toSet(), groupUri);
                            return StreamBuilder<Set<CollectionFilter>?>(
                              // to update sections by tier
                              stream: covers.packageChangeStream,
                              builder: (context, _) {
                                final filterSections = groupToSections(context, source, gridItems);
                                final bool showHeaders;
                                if (settings.albumSectionFactor == ChipSectionFactor.none) {
                                  showHeaders = false;
                                } else {
                                  showHeaders = filterSections.keys.any((key) => key.title.isNotEmpty);
                                }
                                return FilterNavigationPage<AlbumBaseFilter, AlbumChipSetActionDelegate>(
                                  source: source,
                                  title: title,
                                  sortFactor: settings.albumSortFactor,
                                  showHeaders: showHeaders,
                                  actionDelegate: AlbumChipSetActionDelegate(gridItems),
                                  filterSections: filterSections,
                                  newFilters: source.getNewAlbumFilters(context),
                                  emptyBuilder: () => EmptyContent(
                                    icon: AIcons.album,
                                    text: context.l10n.albumEmpty,
                                  ),
                                );
                              },
                            );
                          },
                        ),
                      );
                    },
                  );
                },
              );
            },
          );
        },
      ),
    );
  }

  // common with picking page

  static List<FilterGridItem<AlbumBaseFilter>> getGridItems(
    BuildContext context,
    CollectionSource source,
    Set<AlbumChipType> albumChipTypes,
    Uri? groupUri,
  ) {
    final groupContent = albumGrouping.getDirectChildren(groupUri);

    Set<T> whereTypeRecursively<T>(Set<CollectionFilter> filters) {
      return {
        ...filters.whereType<T>(),
        ...filters.whereType<AlbumGroupFilter>().expand((v) => whereTypeRecursively<T>(v.filter.innerFilters)),
      };
    }

    // show hidden filters when they are pinned
    final pinned = settings.pinnedFilters.whereType<AlbumBaseFilter>();
    final hidden = settings.hiddenFilters.whereNot(pinned.contains).toSet();

    final listedStoredAlbumPaths = <String>{};
    if (albumChipTypes.contains(AlbumChipType.stored)) {
      final allAlbums = source.rawAlbums;
      if (groupUri == null) {
        final withinGroups = whereTypeRecursively<StoredAlbumFilter>(groupContent).map((v) => v.album).toSet();
        listedStoredAlbumPaths.addAll(allAlbums.whereNot(withinGroups.contains));
      } else {
        // check that group content is listed from source, to prevent displaying hidden content
        listedStoredAlbumPaths.addAll(groupContent.whereType<StoredAlbumFilter>().map((v) => v.album).where(allAlbums.contains));
      }
    }
    final listedStoredAlbums = listedStoredAlbumPaths.map((album) => StoredAlbumFilter(album, source.getStoredAlbumDisplayName(context, album))).whereNot(hidden.contains).toSet();

    final listedDynamicAlbums = <DynamicAlbumFilter>{};
    if (albumChipTypes.contains(AlbumChipType.dynamic)) {
      final allDynamicAlbums = dynamicAlbums.all.whereNot(hidden.contains).toSet();
      if (groupUri == null) {
        final withinGroups = whereTypeRecursively<DynamicAlbumFilter>(groupContent).toSet();
        listedDynamicAlbums.addAll(allDynamicAlbums.whereNot(withinGroups.contains));
      } else {
        // check that group content is listed from source, to prevent displaying hidden content
        listedDynamicAlbums.addAll(groupContent.whereType<DynamicAlbumFilter>().where(allDynamicAlbums.contains));
      }
    }

    // always show groups, which are needed to navigate to other types
    final albumGroupFilters = groupContent.whereType<AlbumGroupFilter>().whereNot(hidden.contains).toSet();

    final filters = <AlbumBaseFilter>{
      ...albumGroupFilters,
      ...listedStoredAlbums,
      ...listedDynamicAlbums,
    };

    return FilterNavigationPage.sort(settings.albumSortFactor, settings.albumSortReverse, source, filters);
  }

  static Map<ChipSectionKey, List<FilterGridItem<AlbumBaseFilter>>> groupToSections(BuildContext context, CollectionSource source, Iterable<FilterGridItem<AlbumBaseFilter>> sortedMapEntries) {
    final newFilters = source.getNewAlbumFilters(context);
    final pinned = settings.pinnedFilters.whereType<AlbumBaseFilter>();

    final List<FilterGridItem<AlbumBaseFilter>> newMapEntries = [], pinnedMapEntries = [], unpinnedMapEntries = [];
    for (final item in sortedMapEntries) {
      final filter = item.filter;
      if (newFilters.contains(filter)) {
        newMapEntries.add(item);
      } else if (pinned.contains(filter)) {
        pinnedMapEntries.add(item);
      } else {
        unpinnedMapEntries.add(item);
      }
    }

    var sections = <ChipSectionKey, List<FilterGridItem<AlbumBaseFilter>>>{};
    switch (settings.albumSectionFactor) {
      case .importance:
        final groupKey = ChipImportanceSectionKey.group(context);
        final appsKey = ChipImportanceSectionKey.apps(context);
        final vaultKey = ChipImportanceSectionKey.vault(context);
        final dynamicKey = ChipImportanceSectionKey.dynamic(context);
        const regularKey = ChipSectionKey();
        sections = groupBy<FilterGridItem<AlbumBaseFilter>, ChipSectionKey>(unpinnedMapEntries, (kv) {
          final filter = kv.filter;
          switch (filter) {
            case AlbumGroupFilter _:
              return groupKey;
            case DynamicAlbumFilter _:
              return dynamicKey;
            case StoredAlbumFilter _:
              switch (covers.effectiveAlbumType(filter.album)) {
                case .app:
                  return appsKey;
                case .vault:
                  return vaultKey;
                default:
                  return regularKey;
              }
            default:
              return regularKey;
          }
        });

        sections = {
          // group ordering
          if (sections.containsKey(groupKey)) groupKey: sections[groupKey]!,
          if (sections.containsKey(appsKey)) appsKey: sections[appsKey]!,
          if (sections.containsKey(vaultKey)) vaultKey: sections[vaultKey]!,
          if (sections.containsKey(dynamicKey)) dynamicKey: sections[dynamicKey]!,
          if (sections.containsKey(regularKey)) regularKey: sections[regularKey]!,
        };
      case .mimeType:
        final visibleEntries = source.visibleEntries;
        sections = groupBy<FilterGridItem<AlbumBaseFilter>, ChipSectionKey>(unpinnedMapEntries, (kv) {
          final matches = visibleEntries.where(kv.filter.test);
          final hasImage = matches.any((v) => v.isImage);
          final hasVideo = matches.any((v) => v.isVideo);
          if (hasImage && !hasVideo) return MimeTypeSectionKey.images(context);
          if (!hasImage && hasVideo) return MimeTypeSectionKey.videos(context);
          return MimeTypeSectionKey.mixed(context);
        });
      case .volume:
        sections = groupBy<FilterGridItem<AlbumBaseFilter>, ChipSectionKey>(unpinnedMapEntries, (kv) {
          final filter = kv.filter;
          final StorageVolume? conditionalValue;
          if (filter is StoredAlbumFilter) {
            conditionalValue = filter.storageVolume;
          } else {
            conditionalValue = null;
          }
          return StorageVolumeSectionKey(context, conditionalValue);
        });
      case .none:
        return {
          if (sortedMapEntries.isNotEmpty)
            const ChipSectionKey(): [
              ...newMapEntries,
              ...pinnedMapEntries,
              ...unpinnedMapEntries,
            ],
        };
    }

    if (pinnedMapEntries.isNotEmpty) {
      sections = Map.fromEntries([
        MapEntry(ChipImportanceSectionKey.pinned(context), pinnedMapEntries),
        ...sections.entries,
      ]);
    }

    if (newMapEntries.isNotEmpty) {
      sections = Map.fromEntries([
        MapEntry(ChipImportanceSectionKey.newAlbum(context), newMapEntries),
        ...sections.entries,
      ]);
    }

    return sections;
  }
}
