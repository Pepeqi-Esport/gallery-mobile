import 'package:gallery/app/models/settings/settings.dart';
import 'package:gallery/config/theme/text.dart';
import 'package:gallery/views/components/common/basic/list_tiles/common.dart';
import 'package:gallery/views/components/common/extensions/build_context.dart';
import 'package:gallery/views/components/common/identity/list_subtitle.dart';
import 'package:gallery/views/components/dialogs/app_dialog.dart';
import 'package:gallery/views/components/dialogs/duration_dialog.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class const SettingsDurationListTile({
  super.key,
  required final int Function(BuildContext, Settings) selector,
  required final ValueChanged<int> onChanged,
  required final TitleBuilder title,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Selector<Settings, int>(
      selector: selector,
      builder: (context, current, child) {
        final currentMinutes = current ~/ Duration.secondsPerMinute;
        final currentSeconds = current % Duration.secondsPerMinute;

        final l10n = context.l10n;
        final subtitle = [
          if (currentMinutes > 0) l10n.timeMinutes(currentMinutes),
          if (currentSeconds > 0) l10n.timeSeconds(currentSeconds),
        ].join(' ');

        return ListTile(
          title: Text(title(context) ?? AText.valueNotAvailable),
          subtitle: GalleryListSubtitle(subtitle),
          onTap: () async {
            final seconds = await showGalleryDialog<int>(
              context: context,
              builder: (context) => DurationDialog(initialSeconds: current),
            );
            if (seconds != null) {
              onChanged(seconds);
            }
          },
        );
      },
    );
  }
}
