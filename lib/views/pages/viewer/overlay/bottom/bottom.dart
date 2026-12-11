import 'package:gallery/config/app_mode.dart';
import 'package:gallery/app/models/entry/entry.dart';
import 'package:gallery/app/models/entry/extensions/multipage.dart';
import 'package:gallery/app/models/entry/extensions/props.dart';
import 'package:gallery/app/models/selection.dart';
import 'package:gallery/app/models/settings/settings.dart';
import 'package:gallery/app/models/source/collection_lens.dart';
import 'package:gallery/views/components/common/extensions/media_query.dart';
import 'package:gallery/views/pages/viewer/controls/intents.dart';
import 'package:gallery/views/pages/viewer/controls/notifications.dart';
import 'package:gallery/views/pages/viewer/multipage/controller.dart';
import 'package:gallery/views/pages/viewer/overlay/bottom/multipage.dart';
import 'package:gallery/views/pages/viewer/overlay/bottom/selection_button.dart';
import 'package:gallery/views/pages/viewer/overlay/bottom/thumbnail_preview.dart';
import 'package:gallery/views/pages/viewer/overlay/bottom/video/video.dart';
import 'package:gallery/views/pages/viewer/overlay/bottom/viewer_buttons.dart';
import 'package:gallery/views/pages/viewer/overlay/bottom/wallpaper_buttons.dart';
import 'package:gallery/views/pages/viewer/page_entry_builder.dart';
import 'package:collection/collection.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class const ViewerBottomOverlay({
  super.key,
  required final List<GalleryEntry> entries,
  required final int index,
  required final CollectionLens? collection,
  required final AnimationController animationController,
  required final Size availableSize,
  final EdgeInsets? viewInsets,
  final EdgeInsets? viewPadding,
  required final MultiPageController? multiPageController,
}) extends StatelessWidget {
  // always keep action buttons in the lower right corner, even with RTL locales
  static const actionsDirection = TextDirection.ltr;

  GalleryEntry? get entry {
    if (index < entries.length) {
      return entries[index];
    } else {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final mainEntry = entry;
    if (mainEntry == null) return const SizedBox();

    Widget _buildContent({GalleryEntry? pageEntry}) => _BottomOverlayContent(
      entries: entries,
      index: index,
      mainEntry: mainEntry,
      pageEntry: pageEntry ?? mainEntry,
      collection: collection,
      availableSize: availableSize,
      viewInsets: viewInsets,
      viewPadding: viewPadding,
      multiPageController: multiPageController,
      animationController: animationController,
    );

    Widget child;
    if (multiPageController != null) {
      child = PageEntryBuilder(multiPageController: multiPageController!, builder: (pageEntry) => _buildContent(pageEntry: pageEntry));
    } else {
      child = _buildContent();
    }

    return Selector<MediaQueryData, double>(
      selector: (context, mq) => mq.safeBottomPadding,
      builder: (context, safeBottomPadding, child) {
        return Padding(
          padding: EdgeInsets.only(bottom: safeBottomPadding),
          child: child,
        );
      },
      child: child,
    );
  }

  static double actionSafeHeight(BuildContext context, GalleryEntry? entry) {
    final isVideo = entry?.isVideo ?? false;
    final num videoButtonBarHeight;
    if (isVideo) {
      videoButtonBarHeight = VideoControlOverlay.preferredHeight(context) + ExtraBottomOverlay.padding;
    } else {
      videoButtonBarHeight = 0;
    }
    final viewerButtonBarHeight = ViewerButtons.preferredHeight(context);
    final num thumbnailHeight;
    if (settings.showOverlayThumbnailPreview) {
      thumbnailHeight = ViewerThumbnailPreview.preferredHeight;
    } else {
      thumbnailHeight = 0;
    }
    final safeBottomPadding = context.select<MediaQueryData, double>((mq) => mq.safeBottomPadding);
    return safeBottomPadding + thumbnailHeight + viewerButtonBarHeight + videoButtonBarHeight;
  }
}

class const _BottomOverlayContent({
  required final List<GalleryEntry> entries,
  required final int index,
  required final GalleryEntry mainEntry,
  required final GalleryEntry pageEntry,
  required final CollectionLens? collection,
  required final Size availableSize,
  required final EdgeInsets? viewInsets,
  required final EdgeInsets? viewPadding,
  required final MultiPageController? multiPageController,
  required final AnimationController animationController,
}) extends StatefulWidget {
  @override
  State<_BottomOverlayContent> createState() => _BottomOverlayContentState();
}

class _BottomOverlayContentState extends State<_BottomOverlayContent> {
  final FocusScopeNode _buttonRowFocusScopeNode = FocusScopeNode();
  late CurvedAnimation _buttonScale, _thumbnailOpacity;

  @override
  void initState() {
    super.initState();
    _registerWidget(widget);
    WidgetsBinding.instance.addPostFrameCallback((_) => _requestFocus());
  }

  @override
  void didUpdateWidget(covariant _BottomOverlayContent oldWidget) {
    super.didUpdateWidget(oldWidget);
    _unregisterWidget(oldWidget);
    _registerWidget(widget);
  }

  @override
  void dispose() {
    _unregisterWidget(widget);
    _buttonRowFocusScopeNode.dispose();
    super.dispose();
  }

  void _registerWidget(_BottomOverlayContent widget) {
    final animationController = widget.animationController;
    _buttonScale = CurvedAnimation(
      parent: animationController,
      // a little bounce at the top
      curve: Curves.easeOutBack,
    );
    _thumbnailOpacity = CurvedAnimation(
      parent: animationController,
      curve: Curves.easeOutQuad,
    );
  }

  void _unregisterWidget(_BottomOverlayContent widget) {
    _buttonScale.dispose();
    _thumbnailOpacity.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mainEntry = widget.mainEntry;
    final pageEntry = widget.pageEntry;
    final multiPageController = widget.multiPageController;
    final isWallpaperMode = context.read<ValueNotifier<AppMode>>().value == .setWallpaper;

    return ListenableBuilder(
      listenable: Listenable.merge([
        mainEntry.metadataChangeNotifier,
        pageEntry.metadataChangeNotifier,
      ]),
      builder: (context, child) {
        final viewInsetsPadding = (widget.viewInsets ?? EdgeInsets.zero) + (widget.viewPadding ?? EdgeInsets.zero);
        final selection = context.read<Selection<GalleryEntry>?>();
        final Widget viewerButtonRow;
        if ((selection?.isSelecting ?? false)) {
          viewerButtonRow = SelectionButton(mainEntry: mainEntry, scale: _buttonScale);
        } else {
          final Map<ShortcutActivator, Intent>? shortcutsValue;
          if (settings.useTvLayout) {
            shortcutsValue = const {SingleActivator(LogicalKeyboardKey.arrowUp) : TvShowLessInfoIntent()};
          } else {
            shortcutsValue = null;
          }
          viewerButtonRow = FocusableActionDetector(focusNode: _buttonRowFocusScopeNode, shortcuts: shortcutsValue, actions: {TvShowLessInfoIntent : CallbackAction<Intent>(onInvoke: (intent) => TvShowLessInfoNotification().dispatch(context))}, child: SafeArea(top: false, bottom: false, minimum: EdgeInsets.only(left: viewInsetsPadding.left, right: viewInsetsPadding.right), child: isWallpaperMode ? WallpaperButtons(entry: pageEntry, scale: _buttonScale) : ViewerButtons(mainEntry: mainEntry, pageEntry: pageEntry, collection: widget.collection, scale: _buttonScale)));
        }

        final showMultiPageOverlay = mainEntry.isMultiPage && multiPageController != null;
        final collapsedPageScroller = mainEntry.isMotionPhoto;

        final availableWidth = widget.availableSize.width;
        final Widget conditionalValue;
        if ((showMultiPageOverlay && collapsedPageScroller)) {
          conditionalValue = Row(crossAxisAlignment: .center, textDirection: ViewerBottomOverlay.actionsDirection, children: [SafeArea(top: false, bottom: false, child: Padding(padding: const EdgeInsets.only(bottom: 8), child: MultiPageOverlay(controller: multiPageController, availableWidth: availableWidth, scrollable: false))), Expanded(child: viewerButtonRow)]);
        } else {
          conditionalValue = viewerButtonRow;
        }
        return SizedBox(
          width: availableWidth,
          child: Column(
            mainAxisSize: .min,
            crossAxisAlignment: .start,
            children: [
              if (showMultiPageOverlay && !collapsedPageScroller)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: FadeTransition(
                    opacity: _thumbnailOpacity,
                    child: MultiPageOverlay(
                      controller: multiPageController,
                      availableWidth: availableWidth,
                      scrollable: true,
                    ),
                  ),
                ),
              conditionalValue,
              if (settings.showOverlayThumbnailPreview && !isWallpaperMode)
                FadeTransition(
                  opacity: _thumbnailOpacity,
                  child: ViewerThumbnailPreview(
                    availableWidth: availableWidth,
                    displayedIndex: widget.index,
                    entries: widget.entries,
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  void _requestFocus() => _buttonRowFocusScopeNode.children.firstOrNull?.requestFocus();
}

class const ExtraBottomOverlay({
  super.key,
  final EdgeInsets? viewInsets,
  final EdgeInsets? viewPadding,
  required final Widget child,
}) extends StatelessWidget {
  static const double padding = 8;

  @override
  Widget build(BuildContext context) {
    final viewInsets = this.viewInsets ?? MediaQuery.viewInsetsOf(context);
    final viewPadding = this.viewPadding ?? MediaQuery.viewPaddingOf(context);
    final safePadding = (viewInsets + viewPadding).copyWith(bottom: padding) + const EdgeInsets.symmetric(horizontal: padding);

    return Padding(
      padding: safePadding,
      child: SizedBox(
        width: MediaQuery.sizeOf(context).width - safePadding.horizontal,
        child: child,
      ),
    );
  }
}
