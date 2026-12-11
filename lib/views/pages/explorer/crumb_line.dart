import 'package:gallery/app/services/common/services.dart';
import 'package:gallery/app/utils/android_file_utils.dart';
import 'package:gallery/app/helpers/view/view.dart';
import 'package:gallery/views/components/common/bars/crumb_line.dart';
import 'package:model/model.dart';
import 'package:material_ui/material_ui.dart';

class const ExplorerCrumbLine({
  super.key,
  required final VolumeRelativeDirectory? directory,
  required final void Function(VolumeRelativeDirectory? combinedPath) onTap,
  required final WidgetBuilder? lastCrumbBuilder,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return CrumbLine<VolumeRelativeDirectory?>(
      split: _split,
      combine: _combine,
      onTap: onTap,
      lastCrumbBuilder: lastCrumbBuilder,
    );
  }

  List<String> _split(BuildContext context) {
    final _directory = directory;
    if (_directory == null) return [];
    return [
      _directory.getVolumeDescription(context),
      ...pContext.split(_directory.relativeDir),
    ];
  }

  VolumeRelativeDirectory? _combine(BuildContext context, int index) {
    final _directory = directory;
    if (_directory == null) return null;

    final path = pContext.joinAll([
      _directory.volumePath,
      ..._split(context).skip(1).take(index),
    ]);
    return androidFileUtils.relativeDirectoryFromPath(path);
  }
}
