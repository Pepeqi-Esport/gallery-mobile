import 'dart:convert';

import 'package:gallery/app/utils/locale/intl.dart';
import 'package:gallery/app/models/filters/covered/stored_album.dart';
import 'package:gallery/app/models/filters/filters.dart';
import 'package:gallery/app/models/settings/settings.dart';
import 'package:gallery/config/ref/mime_types.dart';
import 'package:gallery/app/services/common/services.dart';
import 'package:gallery/config/theme/icons.dart';
import 'package:gallery/views/components/common/action_mixins/feedback.dart';
import 'package:gallery/views/components/common/basic/insets.dart';
import 'package:gallery/views/components/common/basic/scaffold.dart';
import 'package:gallery/views/components/common/extensions/build_context.dart';
import 'package:gallery/views/components/common/extensions/media_query.dart';
import 'package:gallery/views/components/common/identity/filter_chip.dart';
import 'package:gallery/views/pages/stats/filter_table.dart';
import 'package:gallery/views/pages/viewer/controls/notifications.dart';
import 'package:csv/csv.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class const StatsTopPage<T extends Comparable>({
  super.key,
  required final String title,
  required final int totalEntryCount,
  required final Map<T, int> entryCountMap,
  required final CollectionFilter Function(T key) filterBuilder,
  required final bool sortByCount,
  required final AFilterCallback onFilterSelection,
}) extends StatelessWidget with FeedbackMixin {
  static const routeName = '/collection/stats/top';

  @override
  Widget build(BuildContext context) {
    return GalleryScaffold(
      appBar: AppBar(
        automaticallyImplyLeading: !settings.useTvLayout,
        title: Text(title),
        actions: [
          IconButton(
            icon: const Icon(AIcons.fileExport),
            onPressed: () => _export(context),
            tooltip: context.l10n.settingsActionExport,
          ),
        ],
      ),
      body: GestureAreaProtectorStack(
        child: SafeArea(
          bottom: false,
          child: Builder(
            builder: (context) {
              return NotificationListener<SelectFilterNotification>(
                onNotification: (notification) {
                  onFilterSelection(notification.filter);
                  return true;
                },
                child: SingleChildScrollView(
                  padding:
                      const EdgeInsets.symmetric(vertical: 8) +
                      EdgeInsets.only(
                        bottom: context.select<MediaQueryData, double>((mq) => mq.safeBottomPadding),
                      ),
                  child: FilterTable(
                    totalEntryCount: totalEntryCount,
                    entryCountMap: entryCountMap,
                    filterBuilder: filterBuilder,
                    sortByCount: sortByCount,
                    maxRowCount: null,
                    onFilterSelection: onFilterSelection,
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Future<void> _export(BuildContext context) async {
    final sortedEntries = entryCountMap.entries.toList();
    if (sortByCount) {
      sortedEntries.sort((kv1, kv2) {
        final c = kv2.value.compareTo(kv1.value);
        if (c != 0) {
          return c;
        } else {
          return kv1.key.compareTo(kv2.key);
        }
      });
    }

    final csvContent = csv.encode([
      [title, '#'],
      ...sortedEntries.map((kv) {
        final filter = filterBuilder(kv.key);
        final count = kv.value;

        String label;
        switch (filter) {
          case StoredAlbumFilter _:
            label = filter.album;
          default:
            label = filter.getLabel(context);
        }
        return [label, count];
      }),
    ]);

    const mimeType = MimeTypes.csv;
    final date = DateFormat('yyyyMMdd_HHmmss', IntlUtils.rootLocaleName).format(DateTime.now());
    final success = await storageService.createFile(
      basename: 'aves-stats-$date',
      mimeType: mimeType,
      bytes: utf8.encode(csvContent),
    );
    if (success != null) {
      if (success) {
        showFeedback(context, FeedbackType.info, context.l10n.genericSuccessFeedback);
      } else {
        showFeedback(context, FeedbackType.warn, context.l10n.genericFailureFeedback);
      }
    }
  }
}
