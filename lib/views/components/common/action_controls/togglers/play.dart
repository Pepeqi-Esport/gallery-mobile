import 'dart:async';

import 'package:gallery/config/theme/durations.dart';
import 'package:gallery/config/theme/icons.dart';
import 'package:gallery/views/components/common/basic/popup/menu_row.dart';
import 'package:gallery/views/components/common/extensions/build_context.dart';
import 'package:gallery/views/components/common/identity/buttons/captioned_button.dart';
import 'package:video/video.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class const PlayToggler({
  super.key,
  required final GalleryVideoController? controller,
  final bool isMenuItem = false,
  final FocusNode? focusNode,
  final VoidCallback? onPressed,
}) extends StatefulWidget {
  @override
  State<PlayToggler> createState() => _PlayTogglerState();
}

class _PlayTogglerState extends State<PlayToggler> with SingleTickerProviderStateMixin {
  final Set<StreamSubscription> _subscriptions = {};
  late AnimationController _playPauseAnimation;

  GalleryVideoController? get controller => widget.controller;

  bool get isPlaying => controller?.isPlaying ?? false;

  @override
  void initState() {
    super.initState();
    _playPauseAnimation = AnimationController(
      duration: context.read<DurationsData>().iconAnimation,
      vsync: this,
    );
    _registerWidget(widget);
  }

  @override
  void didUpdateWidget(covariant PlayToggler oldWidget) {
    super.didUpdateWidget(oldWidget);
    _unregisterWidget(oldWidget);
    _registerWidget(widget);
  }

  @override
  void dispose() {
    _unregisterWidget(widget);
    _playPauseAnimation.dispose();
    super.dispose();
  }

  void _registerWidget(PlayToggler widget) {
    final controller = widget.controller;
    if (controller != null) {
      _subscriptions.add(controller.statusStream.listen(_onStatusChanged));
      _onStatusChanged(controller.status);
    }
  }

  void _unregisterWidget(PlayToggler widget) {
    _subscriptions
      ..forEach((sub) => sub.cancel())
      ..clear();
  }

  @override
  Widget build(BuildContext context) {
    final String text;
    if (isPlaying) {
      text = context.l10n.videoActionPause;
    } else {
      text = context.l10n.videoActionPlay;
    }

    if (widget.isMenuItem) {
      final IconData conditionalValue;
      if (isPlaying) {
        conditionalValue = AIcons.pause;
      } else {
        conditionalValue = AIcons.play;
      }
      return MenuRow(text: text, icon: Icon(conditionalValue));
    } else {
      return IconButton(icon: AnimatedIcon(icon: AnimatedIcons.play_pause, progress: _playPauseAnimation), onPressed: widget.onPressed, focusNode: widget.focusNode, tooltip: text);
    }
  }

  void _onStatusChanged(PlaybackStatus status) {
    final status = _playPauseAnimation.status;
    if (isPlaying && !status.isForwardOrCompleted) {
      _playPauseAnimation.forward();
    } else if (!isPlaying && status.isForwardOrCompleted) {
      _playPauseAnimation.reverse();
    }
  }
}

class const PlayTogglerCaption({
  super.key,
  required final GalleryVideoController? controller,
  required final bool enabled,
}) extends StatelessWidget {
  bool get isPlaying => controller?.isPlaying ?? false;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<PlaybackStatus>(
      stream: controller?.statusStream ?? Stream.value(.idle),
      builder: (context, _) {
        final String textValue;
        if (isPlaying) {
          textValue = context.l10n.videoActionPause;
        } else {
          textValue = context.l10n.videoActionPlay;
        }
        return CaptionedButtonText(
          text: textValue,
          enabled: enabled,
        );
      },
    );
  }
}
