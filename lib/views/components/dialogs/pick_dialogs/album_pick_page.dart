import 'package:gallery/config/app_mode.dart';
import 'package:gallery/app/models/filters/container/album_group.dart';
import 'package:gallery/app/models/filters/container/dynamic_album.dart';
import 'package:gallery/app/models/filters/covered/stored_album.dart';
import 'package:gallery/app/models/filters/filters.dart';
import 'package:gallery/app/models/grouping/common.dart';
import 'package:gallery/app/models/selection.dart';
import 'package:gallery/app/models/settings/enums/accessibility_animations.dart';
import 'package:gallery/app/models/settings/settings.dart';
import 'package:gallery/app/models/source/album.dart';
import 'package:gallery/app/models/source/collection_source.dart';
import 'package:gallery/app/models/vaults/details.dart';
import 'package:gallery/app/models/vaults/vaults.dart';
import 'package:gallery/app/services/common/services.dart';
import 'package:gallery/config/theme/durations.dart';
import 'package:gallery/config/theme/icons.dart';
import 'package:gallery/app/helpers/view/view.dart';
import 'package:gallery/views/components/common/action_mixins/feedback.dart';
import 'package:gallery/views/components/common/action_mixins/vault_aware.dart';
import 'package:gallery/views/components/common/extensions/build_context.dart';
import 'package:gallery/views/components/common/identity/filter_chip.dart';
import 'package:gallery/views/components/common/identity/buttons/captioned_button.dart';
import 'package:gallery/views/components/common/identity/empty.dart';
import 'package:gallery/app/providers/filter_group_provider.dart';
import 'package:gallery/app/providers/query_provider.dart';
import 'package:gallery/app/providers/selection_provider.dart';
import 'package:gallery/views/components/dialogs/confirmation_dialog.dart';
import 'package:gallery/views/components/dialogs/app_dialog.dart';
import 'package:gallery/views/components/dialogs/filter_editors/create_group_dialog.dart';
import 'package:gallery/views/components/dialogs/filter_editors/create_stored_album_dialog.dart';
import 'package:gallery/views/components/dialogs/filter_editors/edit_vault_dialog.dart';
import 'package:gallery/views/pages/filter_grids/albums_page.dart';
import 'package:gallery/views/pages/filter_grids/common/action_delegates/album_set.dart';
import 'package:gallery/views/pages/filter_grids/common/app_bar.dart';
import 'package:gallery/views/pages/filter_grids/common/enums.dart';
import 'package:gallery/views/pages/filter_grids/common/filter_grid_page.dart';
import 'package:model/model.dart';
import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

Future<AlbumBaseFilter?> pickAlbum({
  required BuildContext context,
  required MoveType? moveType,
  required Set<AlbumChipType> chipTypes,
  required Uri? initialGroup,
  GroupUriPredicate? isValidGroupPick,
}) async {
  final source = context.read<CollectionSource>();
  if (source.targetScope != CollectionSource.fullScope) {
    await reportService.log('Complete source initialization to pick album');
    // source may not be fully initialized in view mode
    source.canAnalyze = true;
    await source.init(scope: CollectionSource.fullScope);
  }
  return await Navigator.maybeOf(context)?.push<AlbumBaseFilter>(
    MaterialPageRoute(
      settings: const RouteSettings(name: _AlbumPickPage.routeName),
      builder: (context) => _AlbumPickPage(
        source: source,
        moveType: moveType,
        chipTypes: chipTypes,
        initialGroup: initialGroup,
        isValidGroupPick: isValidGroupPick,
      ),
    ),
  );
}

class const _AlbumPickPage({
  required final CollectionSource source,
  required final MoveType? moveType,
  required final Set<AlbumChipType> chipTypes,
  required final Uri? initialGroup,
  required final GroupUriPredicate? isValidGroupPick,
}) extends StatefulWidget {
  static const routeName = '/album_pick';

  @override
  State<_AlbumPickPage> createState() => _AlbumPickPageState();
}

class _AlbumPickPageState extends State<_AlbumPickPage> with FeedbackMixin, VaultAwareMixin {
  final ValueNotifier<double> _appBarHeightNotifier = ValueNotifier(0);
  final ValueNotifier<AppMode> _appModeNotifier = ValueNotifier(.pickFilterInternal);

  CollectionSource get source => widget.source;

  Set<AlbumChipType> get albumChipTypes => widget.chipTypes;

  bool get isPickingGroup => albumChipTypes.length == 1 && albumChipTypes.contains(AlbumChipType.group);

  bool get canPickGroupFromCrumbLine => albumChipTypes.length == AlbumChipType.values.length;

  String get title {
    final l10n = context.l10n;
    if (isPickingGroup) {
      return l10n.groupPickerTitle;
    } else {
      return switch (widget.moveType) {
        MoveType.copy => l10n.albumPickPageTitleCopy,
        MoveType.move => l10n.albumPickPageTitleMove,
        MoveType.export => l10n.albumPickPageTitleExport,
        MoveType.toBin || MoveType.fromBin || null => l10n.albumPickPageTitlePick,
      };
    }
  }

  @override
  void dispose() {
    _appBarHeightNotifier.dispose();
    _appModeNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableProvider<ValueNotifier<AppMode>>.value(
      value: _appModeNotifier,
      child: MultiProvider(
        providers: [
          ChangeNotifierProvider<FilterGrouping>.value(value: albumGrouping),
          FilterGroupProvider(initialValue: widget.initialGroup),
        ],
        child: Builder(
          // to access filter group provider from subtree context
          builder: (context) {
            return Selector<Settings, (ChipSectionFactor, SortFactor)>(
              selector: (context, s) => (s.albumSectionFactor, s.albumSortFactor),
              builder: (context, _, child) {
                return StreamBuilder<AlbumsChangedEvent>(
                  stream: source.eventBus.on<AlbumsChangedEvent>(),
                  builder: (context, _) {
                    final groupUri = context.watch<FilterGroupNotifier>().value;
                    final gridItems = AlbumListPage.getGridItems(context, source, albumChipTypes, groupUri);
                    final scrollController = PrimaryScrollController.of(context);
                    return SelectionProvider<FilterGridItem<AlbumBaseFilter>>(
                      child: QueryProvider(
                        startEnabled: settings.getShowTitleQuery(context.currentRouteName!),
                        child: FilterGridPage<AlbumBaseFilter>(
                          settingsRouteKey: AlbumListPage.routeName,
                          appBar: FilterGridAppBar(
                            source: source,
                            title: title,
                            actionDelegate: AlbumChipSetActionDelegate(gridItems),
                            actionsBuilder: _buildActions,
                            appBarHeightNotifier: _appBarHeightNotifier,
                            scrollController: scrollController,
                            onGroupCrumbTap: canPickGroupFromCrumbLine ? _pickFilter : null,
                          ),
                          appBarHeightNotifier: _appBarHeightNotifier,
                          scrollController: scrollController,
                          sections: AlbumListPage.groupToSections(context, source, gridItems),
                          newFilters: source.getNewAlbumFilters(context),
                          sortFactor: settings.albumSortFactor,
                          showHeaders: settings.albumSectionFactor != ChipSectionFactor.none,
                          selectable: false,
                          emptyBuilder: () {
                            if (isPickingGroup) {
                              return EmptyContent(icon: AIcons.group, text: context.l10n.groupEmpty);
                            } else {
                              return EmptyContent(icon: AIcons.album, text: context.l10n.albumEmpty);
                            }
                          },
                          heroType: HeroType.never,
                          floatingActionButton: _buildFab(context),
                          onTileTap: (gridItem, _) async {
                            final filter = gridItem.filter;
                            if (!await unlockFilter(context, filter)) return;
                            switch (filter) {
                              case AlbumGroupFilter _:
                                context.read<FilterGroupNotifier>().value = filter.uri;
                              case StoredAlbumFilter _:
                              case DynamicAlbumFilter _:
                                _pickFilter(context, filter);
                            }
                          },
                        ),
                      ),
                    );
                  },
                );
              },
            );
          },
        ),
      ),
    );
  }

  Widget? _buildFab(BuildContext context) {
    if (isPickingGroup) {
      return Selector<FilterGroupNotifier, Uri?>(selector: (context, v) => v.value, builder: (context, groupUri, child) {final isValid = widget.isValidGroupPick?.call(groupUri) ?? true; final Color? backgroundColorValue;
      if (isValid) {
        backgroundColorValue = null;
      } else {
        backgroundColorValue = Theme.of(context).disabledColor;
      }
      return FloatingActionButton.extended(onPressed: isValid ? () {final CollectionFilter? filter;
      if (groupUri != null) {
        filter = albumGrouping.uriToFilter(groupUri);
      } else {
        filter = AlbumGroupFilter.root;
      } if (filter is AlbumBaseFilter) {_pickFilter(context, filter);}} : null, backgroundColor: backgroundColorValue, icon: const Icon(AIcons.apply), label: Text(context.l10n.groupPickerUseThisGroupButton));});
    } else {
      return null;
    }
  }

  List<Widget> _buildActions(
    BuildContext context,
    AppMode appMode,
    Selection<FilterGridItem<AlbumBaseFilter>> selection,
    AlbumChipSetActionDelegate actionDelegate,
  ) {
    final itemCount = actionDelegate.allItems.length;
    final isSelecting = selection.isSelecting;
    final selectedFilters = selection.selectedItems.map((v) => v.filter).toSet();

    bool isVisible(ChipSetAction action) => actionDelegate.isVisible(
      action,
      appMode: appMode,
      isSelecting: isSelecting,
      itemCount: itemCount,
      selectedFilters: selectedFilters,
    );

    void onActionSelected(ChipSetAction action) {
      switch (action) {
        case .createGroup:
          final parentGroupUri = context.read<FilterGroupNotifier>().value;
          _createGroup(parentGroupUri);
        case .createAlbum:
          _createAlbum();
        case .createVault:
          _createVault();
        default:
          actionDelegate.onActionSelected(context, action);
      }
    }

    if (settings.useTvLayout) {
      return _buildTelevisionActions(context: context, isVisible: isVisible, onActionSelected: onActionSelected);
    } else {
      return _buildMobileActions(context: context, isVisible: isVisible, onActionSelected: onActionSelected);
    }
  }

  List<Widget> _buildTelevisionActions({
    required BuildContext context,
    required bool Function(ChipSetAction action) isVisible,
    required void Function(ChipSetAction action) onActionSelected,
  }) {
    return [
      ...ChipSetActions.general,
    ].where(isVisible).map((action) {
      return CaptionedButton(
        icon: action.getIcon(),
        caption: action.getText(context),
        onPressed: () => onActionSelected(action),
      );
    }).toList();
  }

  List<Widget> _buildMobileActions({
    required BuildContext context,
    required bool Function(ChipSetAction action) isVisible,
    required void Function(ChipSetAction action) onActionSelected,
  }) {
    final animations = context.select<Settings, AccessibilityAnimations>((v) => v.accessibilityAnimations);

    final canCreateStoredAlbums = widget.moveType != null;
    final quickActions = <ChipSetAction>[
      if (isPickingGroup) .createGroup,
      if (canCreateStoredAlbums) .createAlbum,
    ];

    // `null` items are converted to dividers
    final menuActions = <ChipSetAction?>[
      ...ChipSetActions.general,
      null,
      .toggleTitleSearch,
      if (canCreateStoredAlbums) ...[
        null,
        .createVault,
      ],
    ];

    return [
      ...quickActions
          .where(isVisible)
          .map(
            (action) => IconButton(
              icon: action.getIcon(),
              onPressed: () => onActionSelected(action),
              tooltip: action.getText(context),
            ),
          ),
      PopupMenuButton<ChipSetAction>(
        itemBuilder: (context) {
          return menuActions.where((v) => v == null || isVisible(v)).map((action) {
            if (action == null) return const PopupMenuDivider();
            return FilterGridAppBar.toMenuItem(context, action, enabled: true);
          }).toList();
        },
        onSelected: (action) async {
          // remove focus, if any, to prevent the keyboard from showing up
          // after the user is done with the popup menu
          FocusManager.instance.primaryFocus?.unfocus();

          // wait for the popup menu to hide before proceeding with the action
          await Future.pause(animations.popUpAnimationDelay * timeDilation);
          onActionSelected(action);
        },
        popUpAnimationStyle: animations.popUpAnimationStyle,
      ),
    ];
  }

  Future<void> _createGroup(Uri? parentGroupUri) async {
    final uri = await showGalleryDialog<Uri>(
      context: context,
      builder: (context) => CreateGroupDialog(grouping: albumGrouping, parentGroupUri: parentGroupUri),
      routeSettings: const RouteSettings(name: CreateGroupDialog.routeName),
    );
    if (uri == null) return;

    // wait for the dialog to hide
    await Future.pause(ADurations.dialogTransitionLoose * timeDilation);

    _pickFilter(context, AlbumGroupFilter.empty(uri));
  }

  Future<void> _createAlbum() async {
    final directory = await showGalleryDialog<String>(
      context: context,
      builder: (context) => const CreateStoredAlbumDialog(),
      routeSettings: const RouteSettings(name: CreateStoredAlbumDialog.routeName),
    );
    if (directory == null) return;

    // wait for the dialog to hide
    await Future.pause(ADurations.dialogTransitionLoose * timeDilation);

    _pickStoredAlbum(context, directory);
  }

  Future<void> _createVault() async {
    final l10n = context.l10n;
    if (!await showSkippableConfirmationDialog(
      context: context,
      type: ConfirmationDialog.createVault,
      message: l10n.newVaultWarningDialogMessage,
      confirmationButtonLabel: l10n.continueButtonLabel,
    )) {
      return;
    }

    final details = await showGalleryDialog<VaultDetails>(
      context: context,
      builder: (context) => const EditVaultDialog(),
      routeSettings: const RouteSettings(name: EditVaultDialog.routeName),
    );
    if (details == null) return;

    // wait for the dialog to hide
    await Future.pause(ADurations.dialogTransitionLoose * timeDilation);

    await vaults.create(details);
    _pickStoredAlbum(context, details.path);
  }

  void _pickStoredAlbum(BuildContext context, String directory) {
    source.createStoredAlbum(directory);
    final displayName = source.getStoredAlbumDisplayName(context, directory);
    _pickFilter(context, StoredAlbumFilter(directory, displayName));
  }

  void _pickFilter(BuildContext context, AlbumBaseFilter filter) async {
    Navigator.maybeOf(context)?.pop<AlbumBaseFilter>(filter);
  }
}
