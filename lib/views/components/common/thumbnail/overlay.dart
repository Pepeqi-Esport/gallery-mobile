import 'dart:math';

import 'package:gallery/app/models/entry/entry.dart';
import 'package:gallery/app/models/highlight.dart';
import 'package:gallery/app/models/selection.dart';
import 'package:gallery/config/theme/durations.dart';
import 'package:gallery/config/theme/icons.dart';
import 'package:gallery/views/components/common/fx/sweeper.dart';
import 'package:gallery/views/components/common/grid/theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class const ThumbnailEntryOverlay({
  super.key,
  required final GalleryEntry entry,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final iconBuilder = context.select<GridThemeData, GridThemeIconBuilder>((t) => t.iconBuilder);
    final children = iconBuilder(context, entry);
    if (children.isEmpty) return const SizedBox();
    return Align(
      alignment: .bottomStart,
      child: Column(
        mainAxisSize: .min,
        crossAxisAlignment: .start,
        children: children,
      ),
    );
  }
}

class const ThumbnailHighlightOverlay({
  super.key,
  required final GalleryEntry entry,
}) extends StatefulWidget {
  @override
  State<ThumbnailHighlightOverlay> createState() => _ThumbnailHighlightOverlayState();
}

class _ThumbnailHighlightOverlayState extends State<ThumbnailHighlightOverlay> {
  final ValueNotifier<bool> _highlightedNotifier = ValueNotifier(false);

  GalleryEntry get entry => widget.entry;

  static const startAngle = pi * -3 / 4;

  @override
  void dispose() {
    _highlightedNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final highlightInfo = context.watch<HighlightInfo>();
    _highlightedNotifier.value = highlightInfo.contains(entry);
    return Sweeper(
      builder: (context) => Container(
        decoration: BoxDecoration(
          border: Border.fromBorderSide(
            BorderSide(
              color: Theme.of(context).colorScheme.primary,
              width: context.select<GridThemeData, double>((t) => t.highlightBorderWidth),
            ),
          ),
        ),
      ),
      toggledNotifier: _highlightedNotifier,
      startAngle: startAngle,
      centerSweep: false,
      onSweepEnd: highlightInfo.clear,
    );
  }
}

class const ThumbnailZoomOverlay({
  super.key,
  final VoidCallback? onZoom,
}) extends StatelessWidget {
  static const alignment = AlignmentDirectional.bottomEnd;

  @override
  Widget build(BuildContext context) {
    final useTvLayout = context.select<GridThemeData, bool>((t) => t.useTvLayout);
    if (useTvLayout) return const SizedBox();

    final duration = context.select<DurationsData, Duration>((v) => v.formTransition);
    final isSelecting = context.select<Selection<GalleryEntry>, bool>((selection) => selection.isSelecting);
    final interactiveDimension = context.select<GridThemeData, double>((t) => t.interactiveDimension);
    final SingleChildRenderObjectWidget childValue;
    if (isSelecting) {
      childValue = Align(alignment: alignment, child: GestureDetector(onTap: onZoom, child: Container(alignment: alignment, padding: const EdgeInsets.symmetric(vertical: 1, horizontal: 2), color: Colors.transparent, width: interactiveDimension, height: interactiveDimension, child: Icon(AIcons.showFullscreenArrows, size: context.select<GridThemeData, double>((t) => t.iconSize), color: Colors.white70))));
    } else {
      childValue = const SizedBox();
    }
    return AnimatedSwitcher(
      duration: duration,
      child: childValue,
    );
  }
}
