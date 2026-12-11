import 'package:gallery/config/theme/durations.dart';
import 'package:gallery/views/components/dialogs/app_dialog.dart';
import 'package:gallery/views/components/dialogs/selection_dialogs/single_selection.dart';
import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

Future<void> showSelectionDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  required void Function(T value) onSelection,
}) async {
  final value = await showGalleryDialog<T>(
    context: context,
    builder: builder,
    routeSettings: const RouteSettings(name: GallerySingleSelectionDialog.routeName),
  );
  // wait for the dialog to hide
  await Future.pause(ADurations.dialogTransitionLoose * timeDilation);
  if (value != null) {
    onSelection(value);
  }
}

typedef IconBuilder<T> = IconData? Function(T value);
typedef TextBuilder<T> = String? Function(T value);
