import 'package:gallery/app/models/entry/entry.dart';
import 'package:gallery/views/components/common/thumbnail/scroller.dart';
import 'package:gallery/views/pages/viewer/controls/notifications.dart';
import 'package:material_ui/material_ui.dart';

class const ViewerThumbnailPreview({
  super.key,
  required final List<GalleryEntry> entries,
  required final int displayedIndex,
  required final double availableWidth,
}) extends StatefulWidget {
  @override
  State<ViewerThumbnailPreview> createState() => _ViewerThumbnailPreviewState();

  static double get preferredHeight => ThumbnailScroller.preferredHeight;
}

class _ViewerThumbnailPreviewState extends State<ViewerThumbnailPreview> {
  late final ValueNotifier<int> _entryIndexNotifier;

  List<GalleryEntry> get entries => widget.entries;

  int get entryCount => entries.length;

  @override
  void initState() {
    super.initState();
    _entryIndexNotifier = ValueNotifier(widget.displayedIndex);
    _entryIndexNotifier.addListener(_onScrollerIndexChanged);
  }

  @override
  void didUpdateWidget(covariant ViewerThumbnailPreview oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.displayedIndex != widget.displayedIndex) {
      _entryIndexNotifier.value = widget.displayedIndex;
    }
  }

  @override
  void dispose() {
    _entryIndexNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ThumbnailScroller(
      availableWidth: widget.availableWidth,
      entryCount: entryCount,
      entryBuilder: (index) {
        if (0 <= index && index < entryCount) {
          return entries[index];
        } else {
          return null;
        }
      },
      indexNotifier: _entryIndexNotifier,
      onTap: (index) => ShowEntryNotification(animate: false, index: index).dispatch(context),
    );
  }

  void _onScrollerIndexChanged() {
    if (!mounted) return;
    ShowEntryNotification(animate: false, index: _entryIndexNotifier.value).dispatch(context);
  }
}
