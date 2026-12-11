import 'package:gallery/app/utils/locale/app_locale.dart';
import 'package:gallery/app/services/common/services.dart';
import 'package:gallery/app/utils/android_file_utils.dart';
import 'package:gallery/app/utils/file_utils.dart';
import 'package:gallery/app/helpers/view/view.dart';
import 'package:gallery/views/components/common/identity/expansion_tile.dart';
import 'package:gallery/views/pages/settings/language/locales.dart';
import 'package:gallery/views/pages/viewer/info/common.dart';
import 'package:material_ui/material_ui.dart';

class const DebugOSStorageSection({super.key}) extends StatefulWidget {
  @override
  State<DebugOSStorageSection> createState() => _DebugOSStorageSectionState();
}

class _DebugOSStorageSectionState extends State<DebugOSStorageSection> with AutomaticKeepAliveClientMixin {
  final Map<String, int?> _freeSpaceByVolume = {};

  @override
  void initState() {
    super.initState();
    androidFileUtils.storageVolumes.forEach((volume) async {
      final byteCount = await storageService.getFreeSpace(volume);
      setState(() => _freeSpaceByVolume[volume.path] = byteCount);
    });
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    return GalleryExpansionTile(
      title: 'OS Storage',
      locale: KnownLocale.english,
      children: [
        ...androidFileUtils.storageVolumes.expand((v) {
          final freeSpace = _freeSpaceByVolume[v.path];
          return [
            Padding(
              padding: const EdgeInsets.all(8),
              child: Text(v.path),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: InfoRowGroup(
                info: {
                  'mediaStoreVolumeName': '${v.mediaStoreVolumeName}',
                  'description': v.getDescription(context),
                  'isPrimary': '${v.isPrimary}',
                  'isRemovable': '${v.isRemovable}',
                  'state': v.state,
                  if (freeSpace != null) 'freeSpace': formatFileSize(GalleryLocale.ascii, freeSpace),
                },
              ),
            ),
            const Divider(),
          ];
        }),
      ],
    );
  }

  @override
  bool get wantKeepAlive => true;
}
