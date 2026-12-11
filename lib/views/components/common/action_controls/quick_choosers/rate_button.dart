import 'package:gallery/app/helpers/view/view.dart';
import 'package:gallery/views/components/common/action_controls/quick_choosers/common/button.dart';
import 'package:gallery/views/components/common/action_controls/quick_choosers/rate_chooser.dart';
import 'package:model/model.dart';
import 'package:material_ui/material_ui.dart';

class const RateButton({
  super.key,
  required super.blurred,
  super.onChooserValues,
  super.focusNode,
  required super.onPressed,
}) extends ChooserQuickButton<int> {
  @override
  State<RateButton> createState() => _RateButtonState();
}

class _RateButtonState extends ChooserQuickButtonState<RateButton, int> {
  static const _action = EntryAction.editRating;

  @override
  Widget get icon => _action.getIcon();

  @override
  String get tooltip => _action.getText(context);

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
        child: RateQuickChooser(
          blurred: widget.blurred,
          valuesNotifier: chooserValuesNotifier,
          pointerGlobalPosition: pointerGlobalPosition,
        ),
      ),
    );
  }
}
