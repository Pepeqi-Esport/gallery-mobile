import 'package:gallery/views/components/common/extensions/build_context.dart';
import 'package:gallery/views/components/navigation/drawer/tile.dart';
import 'package:gallery/views/components/navigation/nav_item.dart';
import 'package:material_ui/material_ui.dart';

typedef TileRouteBuilder = Route Function(BuildContext context, String routeName, bool topLevel);

class const PageNavTile({
  super.key,
  final Widget? leading,
  final Widget? title,
  final Widget? trailing,
  required final GalleryNavItem navItem,
  final bool Function()? isSelected,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final routeName = navItem.route;
    final Builder? trailingValue;
    if (trailing != null) {
      trailingValue = Builder(builder: (context) => DefaultTextStyle.merge(style: TextStyle(color: IconTheme.of(context).color!.withValues(alpha: .6)), child: trailing!));
    } else {
      trailingValue = null;
    }
    return SafeArea(
      top: false,
      bottom: false,
      child: ListTile(
        // key is expected by test driver
        key: Key('$routeName-tile'),
        leading: leading ?? DrawerPageIcon(route: routeName),
        title: title ?? DrawerPageTitle(route: routeName),
        trailing: trailingValue,
        onTap: () {
          Navigator.maybeOf(context)?.pop();
          navItem.goTo(context);
        },
        selected: context.currentRouteName == routeName && (isSelected?.call() ?? true),
      ),
    );
  }
}
