import 'package:gallery/app/models/settings/settings.dart';
import 'package:gallery/config/theme/icons.dart';
import 'package:gallery/views/components/common/basic/divider.dart';
import 'package:gallery/views/components/common/extensions/build_context.dart';
import 'package:gallery/views/components/common/extensions/media_query.dart';
import 'package:gallery/views/pages/settings/navigation/drawer_editor_banner.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

typedef ItemWidgetBuilder<T> = Widget Function(T item);

class DrawerFixedListTab<T> extends StatefulWidget {
  final List<T> items;
  final Set<T> visibleItems;
  final ItemWidgetBuilder<T> leading;
  final ItemWidgetBuilder<T> title;

  const new({
    super.key,
    required this.items,
    required this.visibleItems,
    required this.leading,
    required this.title,
  });

  @override
  State<DrawerFixedListTab<T>> createState() => _DrawerFixedListTabState<T>();
}

class _DrawerFixedListTabState<T> extends State<DrawerFixedListTab<T>> {
  Set<T> get visibleItems => widget.visibleItems;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (!settings.useTvLayout) ...[
          const DrawerEditorBanner(),
          const ThinDivider(),
        ],
        Flexible(
          child: Selector<MediaQueryData, double>(
            selector: (context, mq) => mq.safeBottomPadding,
            builder: (context, safeBottomPadding, child) {
              // `ReorderableListView` does not automatically pad
              // for `MediaQuery` insets, like regular `ListView`
              return ReorderableListView.builder(
                padding: EdgeInsets.only(bottom: safeBottomPadding),
                itemBuilder: (context, index) {
                  final filter = widget.items[index];
                  final visible = visibleItems.contains(filter);
                  void onPressed() {
                    setState(() {
                      if (visible) {
                        visibleItems.remove(filter);
                      } else {
                        visibleItems.add(filter);
                      }
                    });
                  }

                  final double opacityValue;
                  if (visible) {
                    opacityValue = 1;
                  } else {
                    opacityValue = .4;
                  }
                  final IconData conditionalValue;
                  if (visible) {
                    conditionalValue = AIcons.hide;
                  } else {
                    conditionalValue = AIcons.show;
                  }
                  return Opacity(
                    key: ValueKey(filter),
                    opacity: opacityValue,
                    child: ListTile(
                      leading: widget.leading(filter),
                      title: widget.title(filter),
                      trailing: IconButton(
                        icon: Icon(conditionalValue),
                        onPressed: onPressed,
                        tooltip: visible ? context.l10n.hideTooltip : context.l10n.showTooltip,
                      ),
                      onTap: settings.useTvLayout ? onPressed : null,
                    ),
                  );
                },
                itemCount: widget.items.length,
                onReorderItem: (oldIndex, newIndex) {
                  setState(() {
                    widget.items.insert(newIndex, widget.items.removeAt(oldIndex));
                  });
                },
              );
            },
          ),
        ),
      ],
    );
  }
}
