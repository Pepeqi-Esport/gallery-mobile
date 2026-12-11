import 'package:gallery/app/models/filters/filters.dart';
import 'package:gallery/app/services/intent_service.dart';
import 'package:gallery/config/theme/icons.dart';
import 'package:gallery/views/pages/collection/filter_bar.dart';
import 'package:gallery/views/components/common/extensions/build_context.dart';
import 'package:gallery/views/components/common/identity/list_subtitle.dart';
import 'package:material_ui/material_ui.dart';

class const SettingsCollectionTile({
  super.key,
  required final Set<CollectionFilter> filters,
  required final void Function(Set<CollectionFilter>) onSelection,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final hasSubtitle = filters.isEmpty;

    // size and padding to match `ListTile`
    final double conditionalValue;
    if (hasSubtitle) {
      conditionalValue = 72.0;
    } else {
      conditionalValue = 56.0;
    }
    return ConstrainedBox(
      constraints: BoxConstraints(
        minHeight: (conditionalValue) + theme.visualDensity.baseSizeAdjustment.dy,
      ),
      child: Center(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Column(
                    crossAxisAlignment: .start,
                    children: [
                      Text(
                        l10n.settingsCollectionTile,
                        // fallback to `ListTile` M3 default style
                        style: theme.listTileTheme.titleTextStyle ?? theme.textTheme.bodyLarge!.copyWith(color: theme.colorScheme.onSurface),
                      ),
                      if (hasSubtitle) GalleryListSubtitle(l10n.drawerCollectionAll),
                    ],
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () async {
                      final selection = await IntentService.pickCollectionFilters(filters);
                      if (selection != null) {
                        onSelection(selection);
                      }
                    },
                    icon: const Icon(AIcons.edit),
                  ),
                ],
              ),
            ),
            if (filters.isNotEmpty)
              FilterBar(
                filters: filters,
                interactive: false,
              ),
          ],
        ),
      ),
    );
  }
}
