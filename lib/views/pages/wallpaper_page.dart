import 'package:gallery/app/models/entry/entry.dart';
import 'package:gallery/app/models/entry/extensions/multipage.dart';
import 'package:gallery/views/pages/viewer/multipage/controller.dart';
import 'package:gallery/app/models/entry/extensions/props.dart';
import 'package:gallery/app/models/settings/settings.dart';
import 'package:gallery/app/services/common/services.dart';
import 'package:gallery/config/theme/durations.dart';
import 'package:gallery/views/layouts/main_layout.dart';
import 'package:gallery/views/components/common/basic/insets.dart';
import 'package:gallery/views/components/common/basic/scaffold.dart';
import 'package:gallery/views/components/common/extensions/theme.dart';
import 'package:gallery/views/pages/viewer/action/video_action_delegate.dart';
import 'package:gallery/views/pages/viewer/controls/controller.dart';
import 'package:gallery/views/pages/viewer/controls/notifications.dart';
import 'package:gallery/views/pages/viewer/entry_horizontal_pager.dart';
import 'package:gallery/views/pages/viewer/multipage/conductor.dart';
import 'package:gallery/views/pages/viewer/overlay/bottom/bottom.dart';
import 'package:gallery/views/pages/viewer/overlay/bottom/video/video.dart';
import 'package:gallery/views/pages/viewer/page_entry_builder.dart';
import 'package:gallery/views/pages/viewer/providers.dart';
import 'package:gallery/views/pages/viewer/video/conductor.dart';
import 'package:gallery/views/pages/viewer/visual/controller_mixin.dart';
import 'package:magnifier/magnifier.dart';
import 'package:model/model.dart';
import 'package:video/video.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class WallpaperPage extends StatelessWidget {
  static const routeName = '/set_wallpaper';

  final GalleryEntry? entry;

  const new({
    super.key,
    required this.entry,
  });

  @override
  Widget build(BuildContext context) {
    final Widget bodyValue;
    if (entry != null) {
      bodyValue = MultiProvider(
        providers: [ViewStateConductorProvider(), VideoConductorProvider(), MultiPageConductorProvider()],
        child: EntryEditor(entry: entry!),
      );
    } else {
      bodyValue = const SizedBox();
    }
    final Color backgroundColorValue;
    if (Theme.of(context).isDark) {
      backgroundColorValue = Colors.black;
    } else {
      backgroundColorValue = Colors.white;
    }
    return GalleryScaffold(
      body: bodyValue,
      backgroundColor: backgroundColorValue,
      resizeToAvoidBottomInset: false,
    );
  }
}

class EntryEditor extends StatefulWidget {
  final GalleryEntry entry;

  const new({
    super.key,
    required this.entry,
  });

  @override
  State<EntryEditor> createState() => _EntryEditorState();
}

class _EntryEditorState extends State<EntryEditor> with EntryViewControllerMixin, SingleTickerProviderStateMixin {
  final ValueNotifier<bool> _overlayVisible = ValueNotifier(true);
  late AnimationController _overlayAnimationController;
  late CurvedAnimation _overlayVideoControlScale;
  EdgeInsets? _frozenViewInsets, _frozenViewPadding;
  late VideoActionDelegate _videoActionDelegate;
  late final ViewerController _viewerController;

  @override
  bool get isViewingImage => true;

  @override
  final ValueNotifier<GalleryEntry?> entryNotifier = ValueNotifier(null);

  GalleryEntry get entry => widget.entry;

  @override
  void initState() {
    super.initState();
    if (settings.maxBrightness == MaxBrightness.viewerOnly) {
      GalleryApp.screenBrightness?.setApplicationScreenBrightness(1);
    }
    if (settings.keepScreenOn == .viewerOnly) {
      windowService.keepScreenOn(true);
    }

    entryNotifier.value = entry;
    _overlayAnimationController = AnimationController(
      duration: context.read<DurationsData>().viewerOverlayAnimation,
      vsync: this,
    );
    _overlayVideoControlScale = CurvedAnimation(
      parent: _overlayAnimationController,
      // no bounce at the bottom, to avoid video controller displacement
      curve: Curves.easeOutQuad,
    );
    _overlayVisible.addListener(_onOverlayVisibleChanged);
    _videoActionDelegate = VideoActionDelegate(
      collection: null,
    );

    _viewerController = ViewerController(
      initialScale: const ScaleLevel(ref: ScaleReference.covered),
    );
    initEntryControllers(entry);
    _onOverlayVisibleChanged();
  }

  @override
  void dispose() {
    cleanEntryControllers(entry);
    _overlayVisible.dispose();
    _overlayVideoControlScale.dispose();
    _overlayAnimationController.dispose();
    _videoActionDelegate.dispose();
    _viewerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return NotificationListener(
      onNotification: _handleNotification,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final viewSize = Size(constraints.maxWidth, constraints.maxHeight);
          return Stack(
            children: [
              SingleEntryScroller(
                entry: entry,
                viewerController: _viewerController,
              ),
              Positioned(
                bottom: 0,
                child: _buildBottomOverlay(viewSize),
              ),
              const TopGestureAreaProtector(),
              const SideGestureAreaProtector(),
              const BottomGestureAreaProtector(),
            ],
          );
        },
      ),
    );
  }

  bool _handleNotification(Notification notification) {
    if (notification is ToggleOverlayNotification) {
      _overlayVisible.value = notification.visible ?? !_overlayVisible.value;
    } else if (notification is VideoActionNotification) {
      _onVideoAction(
        context: context,
        entry: notification.entry,
        controller: notification.controller,
        action: notification.action,
      );
    }
    return true;
  }

  Widget _buildBottomOverlay(Size viewSize) {
    final mainEntry = entry;
    final MultiPageController? multiPageController;
    if (mainEntry.isMultiPage) {
      multiPageController = context.read<MultiPageConductor>().getController(mainEntry);
    } else {
      multiPageController = null;
    }

    Widget? _buildExtraBottomOverlay({GalleryEntry? pageEntry}) {
      final targetEntry = pageEntry ?? mainEntry;
      Widget? child;
      // a 360 video is both a video and a panorama but only the video controls are displayed
      if (targetEntry.isPureVideo) {
        child = Selector<VideoConductor, GalleryVideoController?>(
          selector: (context, vc) => vc.getController(targetEntry),
          builder: (context, videoController, child) => VideoControlOverlay(
            entry: targetEntry,
            controller: videoController,
            scale: _overlayVideoControlScale,
            onActionSelected: (action) => _onVideoAction(
              context: context,
              entry: targetEntry,
              controller: videoController,
              action: action,
            ),
          ),
        );
      }
      if (child != null) {
        return ExtraBottomOverlay(viewInsets: _frozenViewInsets, viewPadding: _frozenViewPadding, child: child);
      } else {
        return null;
      }
    }

    final Widget? extraBottomOverlay;
    if (mainEntry.isMultiPage) {
      extraBottomOverlay = PageEntryBuilder(
        multiPageController: multiPageController,
        builder: (pageEntry) => _buildExtraBottomOverlay(pageEntry: pageEntry) ?? const SizedBox(),
      );
    } else {
      extraBottomOverlay = _buildExtraBottomOverlay();
    }

    final child = TooltipTheme(
      data: TooltipTheme.of(context).copyWith(
        preferBelow: false,
      ),
      child: Column(
        children: [
          ?extraBottomOverlay,
          ViewerBottomOverlay(
            entries: [widget.entry],
            index: 0,
            collection: null,
            animationController: _overlayAnimationController,
            availableSize: viewSize,
            viewInsets: _frozenViewInsets,
            viewPadding: _frozenViewPadding,
            multiPageController: multiPageController,
          ),
        ],
      ),
    );

    return ValueListenableBuilder<double>(
      valueListenable: _overlayAnimationController,
      builder: (context, animation, child) {
        return Visibility(
          visible: !_overlayAnimationController.isDismissed,
          child: child!,
        );
      },
      child: child,
    );
  }

  void _onVideoAction({
    required BuildContext context,
    required GalleryEntry entry,
    required GalleryVideoController? controller,
    required EntryAction action,
  }) {
    if (controller != null) {
      _videoActionDelegate.onActionSelected(context, entry, controller, action);
    }
  }

  // overlay

  Future<void> _onOverlayVisibleChanged({bool animate = true}) async {
    if (_overlayVisible.value) {
      await GalleryApp.showSystemUI(true);
      if (animate) {
        await _overlayAnimationController.forward();
      } else {
        _overlayAnimationController.value = _overlayAnimationController.upperBound;
      }
    } else {
      final mediaQuery = context.read<MediaQueryData>();
      setState(() {
        _frozenViewInsets = mediaQuery.viewInsets;
        _frozenViewPadding = mediaQuery.viewPadding;
      });
      await GalleryApp.showSystemUI(false);
      if (animate) {
        await _overlayAnimationController.reverse();
      } else {
        _overlayAnimationController.reset();
      }
      setState(() {
        _frozenViewInsets = null;
        _frozenViewPadding = null;
      });
    }
  }
}
