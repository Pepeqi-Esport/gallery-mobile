import 'package:gallery/config/app_mode.dart';
import 'package:gallery/app/models/entry/entry.dart';
import 'package:gallery/app/models/selection.dart';
import 'package:gallery/app/models/settings/settings.dart';
import 'package:gallery/app/models/source/collection_lens.dart';
import 'package:gallery/app/services/intent_service.dart';
import 'package:gallery/views/pages/collection/album_transfer_panel.dart';
import 'package:gallery/views/pages/collection/grid/list_details.dart';
import 'package:gallery/views/pages/collection/grid/list_details_theme.dart';
import 'package:gallery/views/components/common/grid/scaling.dart';
import 'package:gallery/app/providers/viewer_entry_provider.dart';
import 'package:gallery/views/components/common/thumbnail/decorated.dart';
import 'package:gallery/views/components/common/thumbnail/image.dart';
import 'package:gallery/views/components/common/thumbnail/notifications.dart';
import 'package:gallery/views/pages/viewer/hero.dart';
import 'package:model/model.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class const InteractiveTile({
  super.key,
  required final CollectionLens collection,
  required final GalleryEntry entry,
  required final double thumbnailExtent,
  required final TileLayout tileLayout,
  final ValueNotifier<bool>? isScrollingNotifier,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    Widget child = InkWell(
      onTap: () {
        final appMode = context.read<ValueNotifier<AppMode>>().value;
        switch (appMode) {
          case .main:
            final selection = context.read<Selection<GalleryEntry>>();
            if (selection.isSelecting) {
              selection.toggleSelection(entry);
            } else {
              OpenViewerNotification(entry).dispatch(context);
            }
          case .pickSingleMediaExternal:
            IntentService.submitPickedItems([entry.uri]);
          case .pickMultipleMediaExternal:
            final selection = context.read<Selection<GalleryEntry>>();
            selection.toggleSelection(entry);
          case .pickFilteredMediaInternal:
          case .pickUnfilteredMediaInternal:
            Navigator.maybeOf(context)?.pop<GalleryEntry>(entry);
          default:
            break;
        }
      },
      child: MetaData(
        metaData: ScalerMetadata(entry),
        child: Tile(
          entry: entry,
          thumbnailExtent: thumbnailExtent,
          tileLayout: tileLayout,
          selectable: true,
          highlightable: true,
          isScrollingNotifier: isScrollingNotifier,
          heroTagger: () => EntryHeroInfo(collection, entry).tag,
        ),
      ),
    );

    // Samsung-style: long-press a selected tile to drag into the album panel.
    // Unselected tiles keep the grid range-selection long-press.
    final appMode = context.select<ValueNotifier<AppMode>, AppMode>((v) => v.value);
    if (appMode == .main) {
      final selection = context.watch<Selection<GalleryEntry>>();
      if (selection.isSelecting && selection.isSelected([entry])) {
        // Snapshot so drag data stays stable if selection changes mid-drag.
        final dragEntries = Set<GalleryEntry>.of(selection.selectedItems);
        final albumTransferActions = AlbumTransferActions.maybeOf(context);
        child = LongPressDraggable<Set<GalleryEntry>>(
          data: dragEntries,
          maxSimultaneousDrags: 1,
          hapticFeedbackOnStart: true,
          // Root overlay so the feedback stays visible while crossing into the album rail.
          rootOverlay: true,
          delay: settings.longPressTimeout,
          onDragStarted: () => albumTransferActions?.setSwipeDisabled(true),
          onDragEnd: (_) => albumTransferActions?.setSwipeDisabled(false),
          feedback: _AlbumDragFeedback(
            entries: dragEntries,
            extent: thumbnailExtent.clamp(48, 96),
          ),
          childWhenDragging: Opacity(
            opacity: .4,
            child: child,
          ),
          child: child,
        );
      }
    }

    return child;
  }
}

class _AlbumDragFeedback extends StatelessWidget {
  final Set<GalleryEntry> entries;
  final double extent;

  const _AlbumDragFeedback({
    required this.entries,
    required this.extent,
  });

  @override
  Widget build(BuildContext context) {
    final entry = entries.first;
    final count = entries.length;
    return Material(
      elevation: 6,
      borderRadius: const BorderRadius.all(Radius.circular(8)),
      clipBehavior: Clip.antiAlias,
      child: SizedBox.square(
        dimension: extent,
        child: Stack(
          fit: StackFit.expand,
          children: [
            ThumbnailImage(
              entry: entry,
              extent: extent,
              devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
            ),
            if (count > 1)
              Align(
                alignment: AlignmentDirectional.bottomEnd,
                child: Container(
                  margin: const EdgeInsets.all(4),
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '$count',
                    style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class const Tile({
  super.key,
  required final GalleryEntry entry,
  required final double thumbnailExtent,
  required final TileLayout tileLayout,
  final bool selectable = false,
  final bool highlightable = false,
  final ValueNotifier<bool>? isScrollingNotifier,
  final Object? Function()? heroTagger,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    switch (tileLayout) {
      case .mosaic:
      case .grid:
      case .calendar:
        return _buildThumbnail();
      case .list:
        return Row(
          crossAxisAlignment: .stretch,
          children: [
            SizedBox.square(
              dimension: context.select<EntryListDetailsThemeData, double>((v) => v.extent),
              child: _buildThumbnail(),
            ),
            Expanded(
              child: EntryListDetails(
                entry: entry,
              ),
            ),
          ],
        );
    }
  }

  Widget _buildThumbnail() => DecoratedThumbnail(
    entry: entry,
    tileExtent: thumbnailExtent,
    isMosaic: tileLayout == .mosaic,
    // when the user is scrolling faster than we can retrieve the thumbnails,
    // the retrieval task queue can pile up for thumbnails that got disposed
    // in this case we pause the image retrieval task to get it out of the queue
    cancellableNotifier: isScrollingNotifier,
    selectable: selectable,
    highlightable: highlightable,
    heroTagger: heroTagger,
    // do not use a hero placeholder but hide the thumbnail matching the viewer entry,
    // so that it can hero out on an entry and come back with a hero to a different entry
    heroPlaceholderBuilder: (context, heroSize, child) => child,
    imageDecorator: (context, child) {
      return Selector<ViewerEntryNotifier, bool>(
        selector: (context, v) => v.value == entry,
        builder: (context, isViewerEntry, child) {
          return Visibility.maintain(
            visible: !isViewerEntry,
            child: child!,
          );
        },
        child: child,
      );
    },
  );
}
