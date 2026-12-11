import 'dart:math';

import 'package:gallery/app/models/settings/settings.dart';
import 'package:gallery/config/theme/durations.dart';
import 'package:gallery/views/layouts/main_layout.dart';
import 'package:gallery/views/components/common/bars/floating_bar.dart';
import 'package:gallery/views/components/common/basic/font_size_icon_theme.dart';
import 'package:gallery/views/components/common/basic/gestures/ink_well.dart';
import 'package:gallery/views/components/common/basic/insets.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class const GalleryAppBar({
  super.key,
  required final double contentHeight,
  required final bool pinned,
  required final Widget? leading,
  required final Widget title,
  required final List<Widget> Function(BuildContext context, double maxWidth) actions,
  final Widget? bottom,
  final Object? transitionKey,
}) extends StatelessWidget {
  static const leadingHeroTag = 'appbar-leading';
  static const titleHeroTag = 'appbar-title';
  static const double _titleMinWidth = 96;
  static const margin = EdgeInsets.all(8);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textScaler = MediaQuery.textScalerOf(context);
    final useTvLayout = settings.useTvLayout;

    Widget? _leading = leading;
    if (_leading != null) {
      _leading = FontSizeIconTheme(
        child: _leading,
      );
    }

    Widget _title = FontSizeIconTheme(
      child: LayoutBuilder(
        builder: (context, constraints) {
          return Row(
            key: ValueKey(transitionKey),
            children: [
              Expanded(child: title),
              ...(actions(context, max(0, constraints.maxWidth - _titleMinWidth))),
            ],
          );
        },
      ),
    );

    final animate = context.select<Settings, bool>((v) => v.animate);
    if (animate) {
      _title = Hero(
        tag: titleHeroTag,
        flightShuttleBuilder: _flightShuttleBuilder,
        transitionOnUserGestures: true,
        child: AnimatedSwitcher(
          duration: context.read<DurationsData>().iconAnimation,
          child: _title,
        ),
      );

      if (_leading != null) {
        _leading = Hero(
          tag: leadingHeroTag,
          flightShuttleBuilder: _flightShuttleBuilder,
          transitionOnUserGestures: true,
          child: _leading,
        );
      }
    }

    final SingleChildRenderObjectWidget conditionalValue;
    if (_leading != null) {
      conditionalValue = Padding(padding: const EdgeInsets.symmetric(horizontal: 4), child: _leading);
    } else {
      conditionalValue = const SizedBox(width: 16);
    }
    return SliverPersistentHeader(
      floating: !useTvLayout,
      pinned: pinned,
      delegate: _SliverAppBarDelegate(
        height: MediaQuery.paddingOf(context).top + appBarHeightForContentHeight(contentHeight),
        child: DirectionalSafeArea(
          start: !useTvLayout,
          bottom: false,
          child: AnnotatedRegion<SystemUiOverlayStyle>(
            value: GalleryApp.themeSystemOverlayStyle(theme),
            child: GalleryFloatingBar(
              margin: margin,
              builder: (context, backgroundColor, child) => Material(
                color: backgroundColor,
                child: AInkResponse(
                  // absorb taps while providing visual feedback
                  onTap: () {},
                  onLongPress: () {},
                  containedInkWell: true,
                  highlightShape: BoxShape.rectangle,
                  longPressTimeout: settings.longPressTimeout,
                  child: child,
                ),
              ),
              child: Theme(
                data: theme.copyWith(
                  colorScheme: colorScheme.copyWith(
                    onSurfaceVariant: colorScheme.onSurface,
                  ),
                ),
                child: Column(
                  children: [
                    SizedBox(
                      height: textScaler.scale(kToolbarHeight),
                      child: Row(
                        children: [
                          conditionalValue,
                          Expanded(
                            child: DefaultTextStyle(
                              style: theme.appBarTheme.titleTextStyle!,
                              child: _title,
                            ),
                          ),
                        ],
                      ),
                    ),
                    ?bottom,
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  static Widget _flightShuttleBuilder(
    BuildContext flightContext,
    Animation<double> animation,
    HeroFlightDirection flightDirection,
    BuildContext fromHeroContext,
    BuildContext toHeroContext,
  ) {
    final pushing = flightDirection == HeroFlightDirection.push;
    Widget popBuilder(context, child) => Opacity(opacity: 1 - animation.value, child: child);
    Widget pushBuilder(context, child) => Opacity(opacity: animation.value, child: child);
    return Material(
      type: MaterialType.transparency,
      child: DefaultTextStyle(
        style: DefaultTextStyle.of(toHeroContext).style,
        child: Stack(
          children: [
            AnimatedBuilder(
              animation: animation,
              builder: pushing ? popBuilder : pushBuilder,
              child: fromHeroContext.widget,
            ),
            AnimatedBuilder(
              animation: animation,
              builder: pushing ? pushBuilder : popBuilder,
              child: toHeroContext.widget,
            ),
          ],
        ),
      ),
    );
  }

  static double appBarHeightForContentHeight(double contentHeight) => margin.vertical + contentHeight;
}

class const _SliverAppBarDelegate({
  required final double height,
  required final Widget child,
}) extends SliverPersistentHeaderDelegate {
  @override
  double get minExtent => height;

  @override
  double get maxExtent => height;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) => child;

  @override
  bool shouldRebuild(covariant _SliverAppBarDelegate oldDelegate) => true;
}
