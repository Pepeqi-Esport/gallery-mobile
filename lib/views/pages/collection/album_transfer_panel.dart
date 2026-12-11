import 'dart:async';
import 'dart:math';

import 'package:gallery/app/models/entry/entry.dart';
import 'package:gallery/app/models/filters/covered/stored_album.dart';
import 'package:gallery/app/models/selection.dart';
import 'package:gallery/app/models/source/collection_lens.dart';
import 'package:gallery/app/models/source/collection_source.dart';
import 'package:gallery/config/theme/durations.dart';
import 'package:gallery/views/pages/collection/collection_page.dart';
import 'package:gallery/views/pages/collection/entry_set_action_delegate.dart';
import 'package:gallery/views/components/common/extensions/build_context.dart';
import 'package:gallery/views/components/common/thumbnail/image.dart';
import 'package:gallery/views/components/dialogs/copy_move_dialog.dart';
import 'package:gallery/views/components/navigation/drawer/tile.dart';
import 'package:flutter/foundation.dart';
import 'package:model/model.dart';
import 'package:collection/collection.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

/// Imperative open/close for the album transfer rail (burger menu, etc.).
class AlbumTransferActions extends InheritedWidget {
  final VoidCallback open;
  final VoidCallback close;
  final VoidCallback toggle;
  final ValueListenable<bool> isOpenListenable;
  final void Function(bool disabled) setSwipeDisabled;

  const new({
    super.key,
    required this.open,
    required this.close,
    required this.toggle,
    required this.isOpenListenable,
    required this.setSwipeDisabled,
    required super.child,
  });

  static AlbumTransferActions? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<AlbumTransferActions>();
  }

  @override
  bool updateShouldNotify(AlbumTransferActions oldWidget) => false;
}

/// Host that adds a Samsung Gallery-style album rail: opening it **pushes**
/// the collection aside (grid shrinks) instead of covering it, so selected
/// photos stay visible for drag-and-drop into albums.
class AlbumTransferHost extends StatefulWidget {
  final CollectionLens currentCollection;
  final bool enabled;
  final Widget child;

  const new({
    super.key,
    required this.currentCollection,
    required this.enabled,
    required this.child,
  });

  @override
  State<AlbumTransferHost> createState() => _AlbumTransferHostState();
}

class _AlbumTransferHostState extends State<AlbumTransferHost> with SingleTickerProviderStateMixin {
  /// Samsung Gallery-like narrow album rail (~1/4–1/3 of the screen).
  static const double _panelWidthFraction = .30;
  static const double _panelMaxWidth = 128;
  static const double _openThreshold = .35;
  static const double _minFlingVelocity = 365;
  static const double _horizontalSlop = 20;

  late final AnimationController _controller;
  final ValueNotifier<bool> _isOpenNotifier = ValueNotifier(false);
  bool _dragging = false;
  int _swipeDisableCount = 0;

  // Raw pointer tracking so sidebar swipe is not stolen by grid/scale recognizers.
  int? _activePointer;
  Offset? _pointerStart;
  Offset? _lastPosition;
  int _lastTimestampMicros = 0;
  double _velocityPxPerSec = 0;
  bool _panelGestureActive = false;

  bool get _isSwipeDisabled => _swipeDisableCount > 0;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: ADurations.drawerTransitionLoose,
    )..addListener(_onControllerChanged);
  }

  @override
  void dispose() {
    _controller.removeListener(_onControllerChanged);
    _controller.dispose();
    _isOpenNotifier.dispose();
    super.dispose();
  }

  void _onControllerChanged() {
    final open = _controller.value > 0;
    if (_isOpenNotifier.value != open) {
      _isOpenNotifier.value = open;
    }
  }

  void _setSwipeDisabled(bool disabled) {
    if (disabled) {
      _swipeDisableCount++;
      if (_panelGestureActive) {
        _onDragCancel();
      }
      _resetPointerTracking();
    } else if (_swipeDisableCount > 0) {
      _swipeDisableCount--;
    }
  }

  void _open() {
    if (_controller.value == 1.0) return;
    _controller.animateTo(1, curve: Curves.easeOutCubic);
  }

  void _close() {
    if (_controller.value == 0.0) return;
    _controller.animateTo(0, curve: Curves.easeOutCubic);
  }

  void _toggle() {
    if (_controller.value >= _openThreshold) {
      _close();
    } else {
      _open();
    }
  }

  void _onDragStart() {
    _dragging = true;
    _controller.stop();
  }

  void _onDragUpdate(double delta, double panelWidth) {
    _controller.value = (_controller.value + delta / panelWidth).clamp(0.0, 1.0);
  }

  void _onDragEnd(double velocity, double panelWidth) {
    _dragging = false;
    if (velocity.abs() >= _minFlingVelocity) {
      final unitsPerSecond = (velocity / panelWidth).clamp(-8.0, 8.0);
      _controller.fling(velocity: unitsPerSecond);
      return;
    }
    if (_controller.value >= _openThreshold) {
      _open();
    } else {
      _close();
    }
  }

  void _onDragCancel() {
    _dragging = false;
    if (_controller.value >= _openThreshold) {
      _open();
    } else {
      _close();
    }
  }

  void _resetPointerTracking() {
    _activePointer = null;
    _pointerStart = null;
    _lastPosition = null;
    _lastTimestampMicros = 0;
    _velocityPxPerSec = 0;
    _panelGestureActive = false;
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled) return widget.child;

    final width = MediaQuery.sizeOf(context).width;
    final panelWidth = min(width * _panelWidthFraction, _panelMaxWidth);
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final textDirection = Directionality.of(context);
    // Keep app bar / filter chips from accidentally opening the rail.
    final appBarExcludeBottom = MediaQuery.paddingOf(context).top + 112;

    return AlbumTransferActions(
      open: _open,
      close: _close,
      toggle: _toggle,
      isOpenListenable: _isOpenNotifier,
      setSwipeDisabled: _setSwipeDisabled,
      child: AnimatedBuilder(
        animation: _controller,
        child: widget.child,
        builder: (context, child) {
          final t = _controller.value;
          final revealed = panelWidth * t;

          return Stack(
            fit: StackFit.expand,
            children: [
              Row(
                textDirection: textDirection,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ClipRect(
                    child: SizedBox(
                      width: revealed,
                      child: OverflowBox(
                        alignment: AlignmentDirectional.centerStart,
                        minWidth: panelWidth,
                        maxWidth: panelWidth,
                        child: SizedBox(
                          width: panelWidth,
                          child: IgnorePointer(
                            ignoring: t == 0 && !_dragging,
                            child: PrimaryScrollController.none(
                              child: Material(
                                elevation: 0,
                                color: Theme.of(context).colorScheme.surface,
                                child: AlbumTransferPanel(
                                  currentCollection: widget.currentCollection,
                                  onRequestClose: _close,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Expanded(child: child!),
                ],
              ),
              // Translucent: grid still receives taps/scrolls; we only claim clear horizontal swipes.
              Positioned.fill(
                child: Listener(
                  behavior: HitTestBehavior.translucent,
                  onPointerDown: (e) {
                    if (_isSwipeDisabled || _activePointer != null) return;
                    _activePointer = e.pointer;
                    _pointerStart = e.position;
                    _lastPosition = e.position;
                    _lastTimestampMicros = e.timeStamp.inMicroseconds;
                    _velocityPxPerSec = 0;
                    _panelGestureActive = false;
                  },
                  onPointerMove: (e) {
                    if (_isSwipeDisabled) return;
                    if (e.pointer != _activePointer || _pointerStart == null) return;

                    final totalDx = e.position.dx - _pointerStart!.dx;
                    final totalDy = e.position.dy - _pointerStart!.dy;
                    final double signedTotalDx;
                    if (isRtl) {
                      signedTotalDx = -totalDx;
                    } else {
                      signedTotalDx = totalDx;
                    }

                    final now = e.timeStamp.inMicroseconds;
                    final dtSec = (now - _lastTimestampMicros) / 1e6;
                    if (dtSec > 0 && _lastPosition != null) {
                      final stepDx = e.position.dx - _lastPosition!.dx;
                      final double conditionalValue;
                      if (isRtl) {
                        conditionalValue = -stepDx;
                      } else {
                        conditionalValue = stepDx;
                      }
                      _velocityPxPerSec = (conditionalValue) / dtSec;
                    }
                    _lastPosition = e.position;
                    _lastTimestampMicros = now;

                    if (!_panelGestureActive) {
                      if (totalDx.abs() < _horizontalSlop && totalDy.abs() < _horizontalSlop) return;
                      if (totalDx.abs() <= totalDy.abs() * 1.15) return;
                      if (t == 0) {
                        if (signedTotalDx <= 0) return;
                        if (_pointerStart!.dy < appBarExcludeBottom) return;
                      }
                      _panelGestureActive = true;
                      _onDragStart();
                      _onDragUpdate(signedTotalDx, panelWidth);
                      return;
                    }

                    final double stepDx;
                    if (isRtl) {
                      stepDx = -e.delta.dx;
                    } else {
                      stepDx = e.delta.dx;
                    }
                    _onDragUpdate(stepDx, panelWidth);
                  },
                  onPointerUp: (e) {
                    if (e.pointer != _activePointer) return;
                    if (_panelGestureActive) {
                      _onDragEnd(_velocityPxPerSec, panelWidth);
                    }
                    _resetPointerTracking();
                  },
                  onPointerCancel: (e) {
                    if (e.pointer != _activePointer) return;
                    if (_panelGestureActive) {
                      _onDragCancel();
                    }
                    _resetPointerTracking();
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Album rail content — Samsung Gallery-style vertical folder cards.
class AlbumTransferPanel extends StatefulWidget {
  final CollectionLens? currentCollection;
  final VoidCallback? onRequestClose;

  const new({
    super.key,
    this.currentCollection,
    this.onRequestClose,
  });

  static const double _horizontalPadding = 10;
  static const double _coverRadius = 18;
  static const double _selectedBorderWidth = 3;

  @override
  State<AlbumTransferPanel> createState() => _AlbumTransferPanelState();
}

class _AlbumTransferPanelState extends State<AlbumTransferPanel> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final source = context.watch<CollectionSource>();
    final currentAlbum = widget.currentCollection?.filters.whereType<StoredAlbumFilter>().firstOrNull?.album;

    final albums = source.rawAlbums.toList()
      ..sort((a, b) => source.getStoredAlbumDisplayName(context, a).toLowerCase().compareTo(source.getStoredAlbumDisplayName(context, b).toLowerCase()));

    final RenderObjectWidget childValue;
    if (albums.isEmpty) {
      childValue = Center(child: Text(l10n.albumEmpty));
    } else {
      childValue = LayoutBuilder(builder: (context, constraints) {final coverExtent = (constraints.maxWidth - AlbumTransferPanel._horizontalPadding * 2).clamp(56.0, 104.0); return ScrollConfiguration(behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false), child: ListView.builder(key: const Key('album-transfer-scrollview'), controller: _scrollController, primary: false, padding: const EdgeInsets.fromLTRB(AlbumTransferPanel._horizontalPadding, 12, AlbumTransferPanel._horizontalPadding, 24), itemCount: albums.length, itemBuilder: (context, index) {final album = albums[index]; final filter = StoredAlbumFilter(album, source.getStoredAlbumDisplayName(context, album)); return _AlbumTransferTile(filter: filter, coverEntry: source.recentEntry(filter), entryCount: source.albumEntryCount(filter), isCurrent: album == currentAlbum, coverExtent: coverExtent, onTap: () => _goToAlbum(context, filter), onAcceptEntries: (entries) => _onDrop(context, album, filter, entries));}));});
    }
    return SafeArea(
      right: false,
      child: childValue,
    );
  }

  void _goToAlbum(BuildContext context, StoredAlbumFilter filter) {
    final collection = widget.currentCollection;
    if (collection != null) {
      // Switch album in place so the rail stays open (Samsung-style split).
      collection.addFilters({filter});
      return;
    }
    widget.onRequestClose?.call();
    unawaited(
      Navigator.maybeOf(context)?.pushAndRemoveUntil(
        MaterialPageRoute(
          settings: const RouteSettings(name: CollectionPage.routeName),
          builder: (context) => CollectionPage(
            source: context.read<CollectionSource>(),
            filters: {filter},
          ),
        ),
        (route) => false,
      ),
    );
  }

  Future<void> _onDrop(BuildContext context, String albumPath, StoredAlbumFilter filter, Set<GalleryEntry> entries) async {
    if (entries.isEmpty) return;

    final albumLabel = filter.getLabel(context);
    final itemCount = entries.length;

    // Keep the split view open so the grid stays visible during Copy/Move.
    final moveType = await showCopyMoveDialog(
      context: context,
      albumName: albumLabel,
      itemCount: itemCount,
    );
    if (moveType == null || !context.mounted) return;

    final selection = context.read<Selection<GalleryEntry>>();
    selection.select();
    selection.clearSelection();
    selection.addToSelection(entries);

    await EntrySetActionDelegate().quickMove(
      context,
      albumPath,
      copy: moveType == MoveType.copy,
    );

    if (moveType == MoveType.move && context.mounted) {
      selection.browse();
    }
  }
}

class _AlbumTransferTile extends StatelessWidget {
  final StoredAlbumFilter filter;
  final GalleryEntry? coverEntry;
  final int entryCount;
  final bool isCurrent;
  final double coverExtent;
  final VoidCallback onTap;
  final Future<void> Function(Set<GalleryEntry> entries) onAcceptEntries;

  const new({
    required this.filter,
    required this.coverEntry,
    required this.entryCount,
    required this.isCurrent,
    required this.coverExtent,
    required this.onTap,
    required this.onAcceptEntries,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    // Samsung uses a strong accent ring on the active folder cover.
    final accent = colorScheme.primary;

    return DragTarget<Set<GalleryEntry>>(
      onWillAcceptWithDetails: (details) {
        if (isCurrent) return false;
        final entries = details.data;
        return entries.isNotEmpty && entries.any((e) => e.directory != filter.album);
      },
      onAcceptWithDetails: (details) => onAcceptEntries(details.data),
      builder: (context, candidateData, rejectedData) {
        final hovering = candidateData.isNotEmpty;
        final showRing = isCurrent || hovering;

        final double conditionalValue2;
        if (showRing) {
          conditionalValue2 = AlbumTransferPanel._selectedBorderWidth;
        } else {
          conditionalValue2 = 0;
        }
        final Border? borderValue;
        if (showRing) {
          borderValue = Border.all(color: hovering ? colorScheme.tertiary : accent, width: AlbumTransferPanel._selectedBorderWidth);
        } else {
          borderValue = null;
        }
        return Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(AlbumTransferPanel._coverRadius + 4),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedContainer(
                  duration: ADurations.chipDecorationAnimation,
                  curve: Curves.easeOutCubic,
                  padding: EdgeInsets.all(conditionalValue2),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(AlbumTransferPanel._coverRadius + AlbumTransferPanel._selectedBorderWidth),
                    border: borderValue,
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(AlbumTransferPanel._coverRadius - (showRing ? 2 : 0)),
                    child: SizedBox.square(
                      dimension: coverExtent - (showRing ? AlbumTransferPanel._selectedBorderWidth * 2 : 0),
                      child: _buildCover(context),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  filter.getLabel(context),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: isCurrent ? FontWeight.w600 : FontWeight.w500,
                    height: 1.1,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '$entryCount',
                  maxLines: 1,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                    height: 1.1,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildCover(BuildContext context) {
    final entry = coverEntry;
    if (entry != null) {
      return ThumbnailImage(
        entry: entry,
        extent: coverExtent,
        devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
      );
    }
    return ColoredBox(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: Center(
        child: IconTheme.merge(
          data: IconThemeData(size: coverExtent * .4),
          child: DrawerFilterIcon(filter: filter),
        ),
      ),
    );
  }
}
