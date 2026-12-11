import 'package:material_ui/material_ui.dart';

class const GalleryScaffold({
  super.key,
  final PreferredSizeWidget? appBar,
  final Widget? body,
  final Widget? floatingActionButton,
  final Widget? drawer,
  final Widget? bottomNavigationBar,
  final Color? backgroundColor,
  final bool? resizeToAvoidBottomInset,
  final bool extendBody = false,
  final bool safeAreaBottom = true,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    // prevent conflict between drawer drag gesture and Android navigation gestures
    final drawerEnableOpenDragGesture = MediaQuery.systemGestureInsetsOf(context).horizontal == 0;

    Widget child = BackdropGroup(
      child: Scaffold(
        appBar: appBar,
        body: body,
        floatingActionButton: floatingActionButton,
        drawer: drawer,
        bottomNavigationBar: bottomNavigationBar,
        backgroundColor: backgroundColor,
        resizeToAvoidBottomInset: resizeToAvoidBottomInset,
        extendBody: extendBody,
        drawerEnableOpenDragGesture: drawerEnableOpenDragGesture,
      ),
    );

    if (safeAreaBottom) {
      final effectiveBackgroundColor = backgroundColor ?? Theme.of(context).scaffoldBackgroundColor;
      child = ColoredBox(
        color: effectiveBackgroundColor,
        child: SafeArea(
          top: false,
          left: false,
          right: false,
          bottom: true,
          child: child,
        ),
      );
    }

    return child;
  }
}
