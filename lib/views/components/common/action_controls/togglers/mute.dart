import 'dart:async';

import 'package:gallery/config/theme/icons.dart';
import 'package:gallery/views/components/common/basic/popup/menu_row.dart';
import 'package:gallery/views/components/common/extensions/build_context.dart';
import 'package:gallery/views/components/common/identity/buttons/captioned_button.dart';
import 'package:utils/utils.dart';
import 'package:video/video.dart';
import 'package:material_ui/material_ui.dart';

class const MuteToggler({
  super.key,
  required final GalleryVideoController? controller,
  final bool isMenuItem = false,
  final FocusNode? focusNode,
  final VoidCallback? onPressed,
}) extends StatelessWidget {
  bool get isMuted => controller?.isMuted ?? false;

  @override
  Widget build(BuildContext context) {
    return NullableValueListenableBuilder<bool>(
      valueListenable: controller?.canMuteNotifier,
      builder: (context, value, child) {
        final canDo = value ?? false;
        return StreamBuilder<double>(
          stream: controller?.volumeStream ?? Stream.value(1.0),
          builder: (context, _) {
            final IconData conditionalValue;
            if (isMuted) {
              conditionalValue = AIcons.unmute;
            } else {
              conditionalValue = AIcons.mute;
            }
            final icon = Icon(conditionalValue);
            final String text;
            if (isMuted) {
              text = context.l10n.videoActionUnmute;
            } else {
              text = context.l10n.videoActionMute;
            }

            if (isMenuItem) {
              return MenuRow(text: text, icon: icon);
            } else {
              return IconButton(icon: icon, onPressed: canDo ? onPressed : null, focusNode: focusNode, tooltip: text);
            }
          },
        );
      },
    );
  }
}

class const MuteTogglerCaption({
  super.key,
  required final GalleryVideoController? controller,
  required final bool enabled,
}) extends StatelessWidget {
  bool get isMuted => controller?.isMuted ?? false;

  @override
  Widget build(BuildContext context) {
    return NullableValueListenableBuilder<bool>(
      valueListenable: controller?.canMuteNotifier,
      builder: (context, value, child) {
        final canDo = value ?? false;
        return StreamBuilder<double>(
          stream: controller?.volumeStream ?? Stream.value(1.0),
          builder: (context, _) {
            final String textValue;
            if (isMuted) {
              textValue = context.l10n.videoActionUnmute;
            } else {
              textValue = context.l10n.videoActionMute;
            }
            return CaptionedButtonText(
              text: textValue,
              enabled: canDo && enabled,
            );
          },
        );
      },
    );
  }
}
