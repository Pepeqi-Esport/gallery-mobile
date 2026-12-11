import 'dart:async';

import 'package:gallery/app/models/filters/container/album_group.dart';
import 'package:gallery/app/models/filters/covered/stored_album.dart';
import 'package:model/model.dart';
import 'package:gallery/app/models/filters/filters.dart';
import 'package:gallery/app/models/source/collection_source.dart';
import 'package:gallery/config/theme/icons.dart';
import 'package:gallery/views/pages/collection/collection_page.dart';
import 'package:gallery/views/components/common/action_mixins/feedback.dart';
import 'package:gallery/views/components/common/action_mixins/vault_aware.dart';
import 'package:gallery/views/components/common/extensions/build_context.dart';
import 'package:gallery/views/components/navigation/drawer/tile.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class const CollectionNavTile({
  super.key,
  required final Widget? leading,
  required final Widget title,
  final Widget? trailing,
  required final Set<CollectionFilter?>? filters,
  required final bool Function() isSelected,
}) extends StatelessWidget with FeedbackMixin, VaultAwareMixin {
  @override
  Widget build(BuildContext context) {
    final Builder? trailingValue;
    if (trailing != null) {
      trailingValue = Builder(builder: (context) {final trailingColor = IconTheme.of(context).color!.withValues(alpha: .6); return IconTheme.merge(data: IconThemeData(color: trailingColor), child: DefaultTextStyle.merge(style: TextStyle(color: trailingColor), child: trailing!));});
    } else {
      trailingValue = null;
    }
    return SafeArea(
      top: false,
      bottom: false,
      child: ListTile(
        leading: leading,
        title: title,
        trailing: trailingValue,
        onTap: () => _goToCollection(context),
        selected: context.currentRouteName == CollectionPage.routeName && isSelected(),
      ),
    );
  }

  Future<void> _goToCollection(BuildContext context) async {
    final _filters = filters;
    if (_filters != null) {
      for (final filter in _filters) {
        if (filter != null) {
          if (!await unlockFilter(context, filter)) return;
        }
      }
    }

    Navigator.maybeOf(context)?.pop();
    unawaited(
      Navigator.maybeOf(context)?.pushAndRemoveUntil(
        MaterialPageRoute(
          settings: const RouteSettings(name: CollectionPage.routeName),
          builder: (context) => CollectionPage(
            source: context.read<CollectionSource>(),
            filters: _filters,
          ),
        ),
        (route) => false,
      ),
    );
  }
}

class const AlbumNavTile({
  super.key,
  required final AlbumBaseFilter filter,
  required final bool Function() isSelected,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final _filter = filter;
    final StorageVolume? storageVolume;
    if (_filter is StoredAlbumFilter) {
      storageVolume = _filter.storageVolume;
    } else {
      storageVolume = null;
    }
    final Icon? trailingValue2;
    if (storageVolume?.isRemovable ?? false) {
      trailingValue2 = const Icon(AIcons.storageCard, size: 16);
    } else {
      trailingValue2 = null;
    }
    return CollectionNavTile(
      leading: DrawerFilterIcon(filter: _filter),
      title: DrawerFilterTitle(filter: _filter),
      trailing: trailingValue2,
      filters: {_filter},
      isSelected: isSelected,
    );
  }
}
