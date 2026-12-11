import 'package:gallery/app/models/entry/entry.dart';
import 'package:gallery/app/models/entry/extensions/multipage.dart';
import 'package:gallery/app/helpers/view/view.dart';
import 'package:gallery/views/components/common/action_controls/quick_choosers/common/button.dart';
import 'package:gallery/views/components/common/action_controls/quick_choosers/share_chooser.dart';
import 'package:model/model.dart';
import 'package:material_ui/material_ui.dart';

class const ShareButton({
  super.key,
  required super.blurred,
  required final Set<GalleryEntry> entries,
  super.onChooserValues,
  super.focusNode,
  required super.onPressed,
}) extends ChooserQuickButton<ShareAction> {
  @override
  State<ShareButton> createState() => _ShareButtonState();
}

class _ShareButtonState extends ChooserQuickButtonState<ShareButton, ShareAction> {
  EntryAction get action => EntryAction.share;

  @override
  Widget get icon => action.getIcon();

  @override
  String get tooltip => action.getText(context);

  @override
  bool get hasChooser => super.hasChooser && options.isNotEmpty;

  List<ShareAction> get options => [
    if (widget.entries.any((entry) => entry.isMotionPhoto)) ...[
      ShareAction.imageOnly,
      ShareAction.videoOnly,
    ],
  ];

  @override
  Widget buildChooser(Animation<double> animation, PopupMenuPosition chooserPosition) {
    final Alignment alignmentValue;
    if (chooserPosition == PopupMenuPosition.over) {
      alignmentValue = Alignment.bottomCenter;
    } else {
      alignmentValue = Alignment.topCenter;
    }
    return FadeTransition(
      opacity: animation,
      child: ScaleTransition(
        scale: animation,
        alignment: alignmentValue,
        child: ShareQuickChooser(
          valuesNotifier: chooserValuesNotifier,
          options: options,
          blurred: widget.blurred,
          chooserPosition: chooserPosition,
          pointerGlobalPosition: pointerGlobalPosition,
        ),
      ),
    );
  }
}
