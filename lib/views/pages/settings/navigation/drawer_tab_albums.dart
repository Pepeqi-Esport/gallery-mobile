import 'package:gallery/app/models/filters/container/album_group.dart';
import 'package:gallery/app/models/settings/settings.dart';
import 'package:gallery/config/theme/icons.dart';
import 'package:gallery/views/components/common/basic/divider.dart';
import 'package:gallery/views/components/common/extensions/build_context.dart';
import 'package:gallery/views/components/common/identity/buttons/outlined_button.dart';
import 'package:gallery/views/components/dialogs/pick_dialogs/album_pick_page.dart';
import 'package:gallery/views/pages/filter_grids/common/enums.dart';
import 'package:gallery/views/components/navigation/drawer/tile.dart';
import 'package:gallery/views/pages/settings/navigation/drawer_editor_banner.dart';
import 'package:material_ui/material_ui.dart';

class DrawerAlbumTab extends StatefulWidget {
  final List<AlbumBaseFilter> items;

  const new({
    super.key,
    required this.items,
  });

  @override
  State<DrawerAlbumTab> createState() => _DrawerAlbumTabState();
}

class _DrawerAlbumTabState extends State<DrawerAlbumTab> {
  List<AlbumBaseFilter> get items => widget.items;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (!settings.useTvLayout) ...[
          const DrawerEditorBanner(),
          const ThinDivider(),
        ],
        Flexible(
          child: ReorderableListView.builder(
            itemBuilder: (context, index) {
              final filter = items[index];
              void onPressed() => setState(() => items.remove(filter));
              return ListTile(
                key: ValueKey(filter.key),
                leading: DrawerFilterIcon(filter: filter),
                title: DrawerFilterTitle(filter: filter),
                trailing: IconButton(
                  icon: const Icon(AIcons.clear),
                  onPressed: onPressed,
                  tooltip: context.l10n.actionRemove,
                ),
                onTap: settings.useTvLayout ? onPressed : null,
              );
            },
            itemCount: items.length,
            onReorderItem: (oldIndex, newIndex) {
              setState(() {
                items.insert(newIndex, items.removeAt(oldIndex));
              });
            },
            shrinkWrap: true,
          ),
        ),
        const ThinDivider(),
        const SizedBox(height: 8),
        SafeArea(
          child: GalleryOutlinedButton(
            icon: const Icon(AIcons.add),
            label: context.l10n.settingsNavigationDrawerAddAlbum,
            onPressed: () async {
              final albumFilter = await pickAlbum(
                context: context,
                moveType: null,
                chipTypes: AlbumChipType.values.toSet(),
                initialGroup: null,
              );
              if (albumFilter == null || items.contains(albumFilter)) return;
              setState(() => items.add(albumFilter));
            },
          ),
        ),
      ],
    );
  }
}
