import 'dart:async';

import 'package:gallery/app/models/settings/settings.dart';
import 'package:gallery/config/theme/durations.dart';
import 'package:gallery/config/theme/text.dart';
import 'package:gallery/views/components/common/basic/list_tiles/common.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class const SettingsSwitchListTile({
  super.key,
  required final bool Function(BuildContext, Settings) selector,
  required final FutureOr<void> Function(bool value)? onChanged,
  final Widget? leading,
  required final TitleBuilder title,
  final TitleBuilder? subtitle,
  final Widget? trailing,
}) extends StatefulWidget {
  static const disabledOpacity = .2;

  @override
  State<SettingsSwitchListTile> createState() => _SettingsSwitchListTileState();
}

class _SettingsSwitchListTileState extends State<SettingsSwitchListTile> {
  @override
  Widget build(BuildContext context) {
    return Selector<Settings, bool>(
      selector: widget.selector,
      builder: (context, current, child) {
        Widget? leading = widget.leading;
        Widget titleWidget = Text(widget.title(context) ?? AText.valueNotAvailable);
        final subtitle = widget.subtitle?.call(context);
        final trailing = widget.trailing;
        final onChanged = widget.onChanged;

        if (leading != null) {
          final double opacityValue;
          if (current && onChanged != null) {
            opacityValue = 1;
          } else {
            opacityValue = SettingsSwitchListTile.disabledOpacity;
          }
          leading = AnimatedOpacity(
            opacity: opacityValue,
            duration: ADurations.toggleableTransitionLoose,
            child: leading,
          );
        }

        if (trailing != null) {
          final double opacityValue2;
          if (current && onChanged != null) {
            opacityValue2 = 1;
          } else {
            opacityValue2 = SettingsSwitchListTile.disabledOpacity;
          }
          titleWidget = Row(
            children: [
              Expanded(child: titleWidget),
              AnimatedOpacity(
                opacity: opacityValue2,
                duration: ADurations.toggleableTransitionLoose,
                child: trailing,
              ),
            ],
          );
        }

        final Text? subtitleValue;
        if (subtitle != null) {
          subtitleValue = Text(subtitle);
        } else {
          subtitleValue = null;
        }
        return SwitchListTile(
          value: current,
          onChanged: onChanged != null
              ? (v) async {
                  await onChanged(v);
                  // update in case other props (e.g. subtitle) changed as a consequence
                  setState(() {});
                }
              : null,
          title: titleWidget,
          subtitle: subtitleValue,
          secondary: leading,
        );
      },
    );
  }
}
