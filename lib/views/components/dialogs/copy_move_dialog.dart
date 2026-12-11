import 'package:gallery/config/theme/themes.dart';
import 'package:gallery/views/components/common/extensions/build_context.dart';
import 'package:gallery/views/components/dialogs/app_dialog.dart';
import 'package:model/model.dart';
import 'package:material_ui/material_ui.dart';

Future<MoveType?> showCopyMoveDialog({
  required BuildContext context,
  required String albumName,
  required int itemCount,
}) {
  final l10n = context.l10n;
  return showGalleryDialog<MoveType>(
    context: context,
    builder: (context) => GalleryDialog(
      title: albumName,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.itemCount(itemCount),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          TextButton(
            onPressed: () => Navigator.maybeOf(context)?.pop(MoveType.copy),
            child: Text(Themes.asButtonLabel(l10n.collectionActionCopy)),
          ),
          TextButton(
            onPressed: () => Navigator.maybeOf(context)?.pop(MoveType.move),
            child: Text(Themes.asButtonLabel(l10n.collectionActionMove)),
          ),
          CancelButton<MoveType>(),
        ],
      ),
      actions: const [],
    ),
    routeSettings: const RouteSettings(name: '/dialog/copy-move'),
  );
}
