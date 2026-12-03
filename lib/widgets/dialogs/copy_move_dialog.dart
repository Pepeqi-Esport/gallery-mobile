import 'package:aves/theme/themes.dart';
import 'package:aves/widgets/common/extensions/build_context.dart';
import 'package:aves/widgets/dialogs/aves_dialog.dart';
import 'package:aves_model/aves_model.dart';
import 'package:material_ui/material_ui.dart';

Future<MoveType?> showCopyMoveDialog({
  required BuildContext context,
  required String albumName,
  required int itemCount,
}) {
  final l10n = context.l10n;
  return showAvesDialog<MoveType>(
    context: context,
    builder: (context) => AvesDialog(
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
