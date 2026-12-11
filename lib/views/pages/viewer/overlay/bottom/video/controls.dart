import 'package:gallery/app/models/settings/settings.dart';
import 'package:gallery/app/helpers/view/view.dart';
import 'package:gallery/views/components/common/action_controls/togglers/play.dart';
import 'package:gallery/views/components/common/identity/buttons/overlay_button.dart';
import 'package:gallery/views/pages/viewer/overlay/bottom/bottom.dart';
import 'package:model/model.dart';
import 'package:video/video.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class const VideoControlRow({
  super.key,
  final GalleryVideoController? controller,
  final Animation<double> scale = kAlwaysCompleteAnimation,
  final bool canOpenVideoPlayer = true,
  required final Function(EntryAction value) onActionSelected,
}) extends StatelessWidget {
  static const double _edgeButtonPadding = 3;
  static const Radius _radius = Radius.circular(123);

  static double preferredHeight(BuildContext context) => OverlayButton.getSize(context);

  @override
  Widget build(BuildContext context) {
    final actions = context.select<Settings, List<EntryAction>>((v) => v.videoControlActions);
    return Row(
      mainAxisSize: .min,
      textDirection: ViewerBottomOverlay.actionsDirection,
      children: actions.map((action) {
        // null radius yields a circular button
        BorderRadius? borderRadius;
        if (actions.length > 1) {
          // zero radius yields a square button
          borderRadius = BorderRadius.zero;
          if (action == actions.first) {
            borderRadius = const BorderRadius.horizontal(left: _radius);
          } else if (action == actions.last) {
            borderRadius = const BorderRadius.horizontal(right: _radius);
          }
        }
        return _VideoOverlayButton(
          controller: controller,
          scale: scale,
          canOpenVideoPlayer: canOpenVideoPlayer,
          onActionSelected: onActionSelected,
          action: action,
          borderRadius: borderRadius,
        );
      }).toList(),
    );
  }

  static double computeWidth(BuildContext context, List<EntryAction> actions) {
    final num conditionalValue;
    if (actions.isEmpty) {
      conditionalValue = 0;
    } else {
      conditionalValue = 2 * _edgeButtonPadding;
    }
    return actions.length * OverlayButton.getSize(context) + (conditionalValue);
  }
}

class const _VideoOverlayButton({
  required final GalleryVideoController? controller,
  required final Animation<double> scale,
  required final bool canOpenVideoPlayer,
  required final Function(EntryAction value) onActionSelected,
  required final EntryAction action,
  required final BorderRadius? borderRadius,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    Widget child;
    if (action == EntryAction.videoTogglePlay) {
      child = PlayToggler(
        controller: controller,
        onPressed: () => onActionSelected(action),
      );
    } else {
      final bool enabled;
      if (action == EntryAction.openVideoPlayer) {
        enabled = canOpenVideoPlayer;
      } else {
        enabled = true;
      }
      child = IconButton(
        onPressed: enabled ? () => onActionSelected(action) : null,
        tooltip: action.getText(context),
        icon: action.getIcon(),
      );
    }

    final _borderRadius = borderRadius;
    if (_borderRadius != null) {
      final double leftValue;
      if (_borderRadius.topLeft.x > 0) {
        leftValue = VideoControlRow._edgeButtonPadding;
      } else {
        leftValue = 0;
      }
      final double rightValue;
      if (_borderRadius.topRight.x > 0) {
        rightValue = VideoControlRow._edgeButtonPadding;
      } else {
        rightValue = 0;
      }
      child = Padding(
        padding: EdgeInsets.only(
          left: leftValue,
          right: rightValue,
        ),
        child: child,
      );
    }

    return OverlayButton(
      scale: scale,
      borderRadius: _borderRadius,
      child: child,
    );
  }
}
