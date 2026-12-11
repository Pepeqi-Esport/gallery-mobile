import 'package:gallery/app/models/entry/entry.dart';
import 'package:gallery/app/models/source/section_keys.dart';
import 'package:gallery/config/theme/icons.dart';
import 'package:gallery/app/utils/android_file_utils.dart';
import 'package:gallery/views/components/common/extensions/build_context.dart';
import 'package:gallery/views/components/common/grid/header.dart';
import 'package:gallery/views/components/common/identity/icons/album.dart';
import 'package:material_ui/material_ui.dart';

class const AlbumSectionHeader({
  super.key,
  required final String? directory,
  required final String? albumName,
  required final bool selectable,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    Widget? albumIcon;
    final _directory = directory;
    if (_directory != null) {
      albumIcon = IconUtils.getAlbumIcon(context: context, albumPath: _directory);
      if (albumIcon != null) {
        albumIcon = RepaintBoundary(
          child: albumIcon,
        );
      }
    }
    final Icon? trailingValue;
    if (_directory != null && androidFileUtils.isOnRemovableStorage(_directory)) {
      trailingValue = const Icon(AIcons.storageCard, size: 16, color: Color(0xFF757575));
    } else {
      trailingValue = null;
    }
    return SectionHeader<GalleryEntry>(
      sectionKey: EntryAlbumSectionKey(_directory),
      leading: albumIcon,
      title: albumName ?? context.l10n.sectionUnknown,
      trailing: trailingValue,
      selectable: selectable,
    );
  }
}
