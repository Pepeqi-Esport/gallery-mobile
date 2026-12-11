import 'package:gallery/config/app_mode.dart';
import 'package:gallery/app/models/settings/settings.dart';
import 'package:gallery/app/models/source/collection_lens.dart';
import 'package:gallery/views/pages/collection/collection_page.dart';
import 'package:gallery/views/components/common/bars/floating_bar.dart';
import 'package:gallery/views/components/common/basic/draggable_scrollbar/notifications.dart';
import 'package:gallery/views/components/common/extensions/build_context.dart';
import 'package:gallery/views/components/common/extensions/media_query.dart';
import 'package:gallery/views/components/navigation/nav_bar/floating.dart';
import 'package:gallery/views/components/navigation/nav_item.dart';
import 'package:collection/collection.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class const AppBottomNavBar({
  super.key,
  required final Stream<DraggableScrollbarEvent> events,
  // collection loaded in the `CollectionPage`, if any
  final CollectionLens? currentCollection,
}) extends StatefulWidget {
  static EdgeInsets getMargin(double safeBottomPadding) {
    return const EdgeInsets.all(8);
  }

  static double getHeightWithMargin(double safeBottomPadding) {
    return kBottomNavigationBarHeight + getMargin(safeBottomPadding).vertical;
  }

  @override
  State<AppBottomNavBar> createState() => _AppBottomNavBarState();
}

class _AppBottomNavBarState extends State<AppBottomNavBar> {
  String? _lastRoute;

  @override
  void initState() {
    super.initState();
    _registerWidget(widget);
  }

  @override
  void didUpdateWidget(covariant AppBottomNavBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    _unregisterWidget(oldWidget);
    _registerWidget(widget);
  }

  @override
  void dispose() {
    _unregisterWidget(widget);
    super.dispose();
  }

  void _registerWidget(AppBottomNavBar widget) {
    widget.currentCollection?.filterChangeNotifier.addListener(_onCollectionFilterChanged);
  }

  void _unregisterWidget(AppBottomNavBar widget) {
    widget.currentCollection?.filterChangeNotifier.removeListener(_onCollectionFilterChanged);
  }

  @override
  Widget build(BuildContext context) {
    final items = context.select<Settings, List<GalleryNavItem>>((v) => v.bottomNavigationActions);
    if (items.length < 2) return const SizedBox();

    final safeBottomPadding = context.select<MediaQueryData, double>((mq) => mq.safeBottomPadding);
    Widget child = FloatingNavBar(
      scrollController: PrimaryScrollController.of(context),
      events: widget.events,
      childHeight: AppBottomNavBar.getHeightWithMargin(safeBottomPadding),
      child: SafeArea(
        bottom: false,
        child: MediaQuery.removePadding(
          context: context,
          // `bottom` is computed beforehand and used in multiple places,
          // so we remove it from context to prevent additional padding
          removeBottom: true,
          child: GalleryFloatingBar(
            margin: AppBottomNavBar.getMargin(safeBottomPadding),
            builder: (context, backgroundColor, child) => BottomNavigationBar(
              items: items.map((item) {
                final label = item.getText(context);
                return BottomNavigationBarItem(
                  icon: item.getIcon(context),
                  label: label,
                  tooltip: label,
                );
              }).toList(),
              onTap: (index) => _goTo(context, items, index),
              currentIndex: _getCurrentIndex(context, items),
              type: BottomNavigationBarType.fixed,
              backgroundColor: backgroundColor,
              showSelectedLabels: false,
              showUnselectedLabels: false,
            ),
          ),
        ),
      ),
    );

    final animate = context.select<Settings, bool>((v) => v.animate);
    if (animate) {
      child = Hero(
        tag: 'nav-bar',
        createRectTween: (begin, end) {
          return RectTween(begin: begin, end: end);
        },
        flightShuttleBuilder: (flightContext, animation, flightDirection, fromHeroContext, toHeroContext) {
          return MediaQuery.removeViewInsets(
            context: flightContext,
            removeBottom: true,
            child: toHeroContext.widget,
          );
        },
        child: child,
      );
    }

    return child;
  }

  void _onCollectionFilterChanged() => setState(() {});

  int _getCurrentIndex(BuildContext context, List<GalleryNavItem> items) {
    // current route may be null during navigation
    final currentRoute = context.currentRouteName ?? _lastRoute;
    _lastRoute = currentRoute;

    final currentItem = items.firstWhereOrNull((item) {
      final itemRoute = item.route;
      if (currentRoute != itemRoute) return false;

      switch (itemRoute) {
        case CollectionPage.routeName:
          final currentFilters = widget.currentCollection?.filters ?? {};
          return const SetEquality().equals(currentFilters, item.filters ?? {});
        default:
          return true;
      }
    });
    final int currentIndex;
    if (currentItem != null) {
      currentIndex = items.indexOf(currentItem);
    } else {
      currentIndex = 0;
    }
    return currentIndex;
  }

  void _goTo(BuildContext context, List<GalleryNavItem> items, int index) {
    final item = items[index];
    item.goTo(context, topLevel: null);
  }
}

class const NavBarPaddingSliver({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final canNavigate = context.select<ValueNotifier<AppMode>, bool>((v) => v.value.canNavigate);
    final enableBottomNavigationBar = context.select<Settings, bool>((v) => v.enableBottomNavigationBar);
    final safeBottomPadding = context.select<MediaQueryData, double>((mq) => mq.safeBottomPadding);
    final showBottomNavigationBar = canNavigate && enableBottomNavigationBar;
    final double height;
    if (showBottomNavigationBar) {
      height = AppBottomNavBar.getHeightWithMargin(safeBottomPadding);
    } else {
      height = safeBottomPadding;
    }
    return SliverToBoxAdapter(
      child: SizedBox(height: height),
    );
  }
}
