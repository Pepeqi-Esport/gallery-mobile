import 'package:gallery/config/theme/durations.dart';
import 'package:gallery/views/components/common/basic/text/change_highlight.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class GalleryListSubtitle extends StatelessWidget {
  final String data;

  const new(
    this.data, {
    super.key,
  });

  // cf `_LisTileDefaultsM3` used by `ListTile`
  TextStyle _defaultTextStyle(ThemeData theme) {
    return theme.textTheme.bodyMedium!.copyWith(color: theme.colorScheme.onSurfaceVariant);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ChangeHighlightText(
      // provide key to refresh on theme brightness change
      key: ValueKey(theme.colorScheme),
      TextSpan(text: data),
      textStyle: theme.listTileTheme.subtitleTextStyle ?? _defaultTextStyle(theme),
      duration: context.read<DurationsData>().formTextStyleTransition,
    );
  }
}
