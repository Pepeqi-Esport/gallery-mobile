import 'package:gallery/app/models/entry/entry.dart';
import 'package:gallery/app/models/source/collection_lens.dart';
import 'package:gallery/config/theme/durations.dart';
import 'package:gallery/app/utils/debouncer.dart';
import 'package:gallery/views/components/common/extensions/build_context.dart';
import 'package:gallery/views/components/common/identity/empty.dart';
import 'package:gallery/views/components/common/thumbnail/scroller.dart';
import 'package:gallery/views/pages/map/info_row.dart';
import 'package:gallery/views/pages/viewer/hero.dart';
import 'package:utils/utils.dart';
import 'package:material_ui/material_ui.dart';

class MapEntryScroller extends StatefulWidget {
  final ValueNotifier<CollectionLens?> regionCollectionNotifier;
  final ValueNotifier<GalleryEntry?> dotEntryNotifier;
  final ValueNotifier<int?> selectedIndexNotifier;
  final void Function(int index) onTap;

  const new({
    super.key,
    required this.regionCollectionNotifier,
    required this.dotEntryNotifier,
    required this.selectedIndexNotifier,
    required this.onTap,
  });

  @override
  State<MapEntryScroller> createState() => _MapEntryScrollerState();
}

class _MapEntryScrollerState extends State<MapEntryScroller> {
  final ValueNotifier<GalleryEntry?> _infoEntryNotifier = ValueNotifier(null);
  final Debouncer _infoDebouncer = Debouncer(delay: ADurations.mapInfoDebounceDelay);

  @override
  void initState() {
    super.initState();
    _registerWidget(widget);
    WidgetsBinding.instance.addPostFrameCallback((_) => _onSelectedEntryChanged());
  }

  @override
  void didUpdateWidget(covariant MapEntryScroller oldWidget) {
    super.didUpdateWidget(oldWidget);
    _unregisterWidget(oldWidget);
    _registerWidget(widget);
  }

  @override
  void dispose() {
    _infoEntryNotifier.dispose();
    _unregisterWidget(widget);
    super.dispose();
  }

  void _registerWidget(MapEntryScroller widget) {
    widget.dotEntryNotifier.addListener(_onSelectedEntryChanged);
  }

  void _unregisterWidget(MapEntryScroller widget) {
    widget.dotEntryNotifier.removeListener(_onSelectedEntryChanged);
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Column(
          crossAxisAlignment: .start,
          children: [
            SafeArea(
              top: false,
              bottom: false,
              child: MapInfoRow(entryNotifier: _infoEntryNotifier),
            ),
            const SizedBox(height: 8),
            NullableValueListenableBuilder<CollectionLens?>(
              valueListenable: widget.regionCollectionNotifier,
              builder: (context, regionCollection, child) {
                // update when entries are added/removed
                final regionEntries = regionCollection?.sortedEntries ?? [];
                return ThumbnailScroller(
                  availableWidth: MediaQuery.sizeOf(context).width,
                  entryCount: regionEntries.length,
                  entryBuilder: (index) {
                    if (index < regionEntries.length) {
                      return regionEntries[index];
                    } else {
                      return null;
                    }
                  },
                  indexNotifier: widget.selectedIndexNotifier,
                  onTap: widget.onTap,
                  heroTagger: (entry) => EntryHeroInfo(regionCollection, entry).tag,
                  highlightable: true,
                  showLocation: false,
                );
              },
            ),
          ],
        ),
        Positioned.fill(
          child: ValueListenableBuilder<GalleryEntry?>(
            valueListenable: _infoEntryNotifier,
            builder: (context, infoEntry, child) {
              return ValueListenableBuilder<CollectionLens?>(
                valueListenable: widget.regionCollectionNotifier,
                builder: (context, regionCollection, child) {
                  if (infoEntry == null && regionCollection != null && regionCollection.isEmpty) {
                    return EmptyContent(text: context.l10n.mapEmptyRegion, alignment: .center, fontSize: 18);
                  } else {
                    return const SizedBox();
                  }
                },
              );
            },
          ),
        ),
      ],
    );
  }

  void _onSelectedEntryChanged() {
    final selectedEntry = widget.dotEntryNotifier.value;
    if (_infoEntryNotifier.value == null || selectedEntry == null) {
      _infoEntryNotifier.value = selectedEntry;
    } else {
      _infoDebouncer(() => _infoEntryNotifier.value = selectedEntry);
    }
  }
}
