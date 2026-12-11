import 'dart:collection';

import 'package:gallery/app/models/entry/entry.dart';
import 'package:gallery/config/theme/icons.dart';
import 'package:gallery/views/components/common/extensions/build_context.dart';
import 'package:gallery/views/components/common/identity/empty.dart';
import 'package:gallery/app/providers/media_query_data_provider.dart';
import 'package:gallery/views/components/common/search/delegate.dart';
import 'package:gallery/views/pages/viewer/info/embedded/embedded_data_opener.dart';
import 'package:gallery/views/pages/viewer/info/metadata/dir_tiles/metadata.dart';
import 'package:gallery/views/pages/viewer/info/metadata/model/metadata_dir.dart';
import 'package:collection/collection.dart';
import 'package:material_ui/material_ui.dart';

class InfoSearchDelegate({
  required super.searchFieldLabel,
  required super.searchFieldStyle,
  required final GalleryEntry entry,
  required final ValueNotifier<SplayTreeMap<String, MetadataDirectory>> metadataNotifier,
  required final bool isSelecting,
}) extends GallerySearchDelegate {
  static const pageRouteName = '/info/search';

  this : super(routeName: pageRouteName);

  @override
  Widget? buildLeading(BuildContext context) {
    return IconButton(
      icon: AnimatedIcon(
        icon: AnimatedIcons.menu_arrow,
        progress: transitionAnimation,
      ),
      onPressed: () => Navigator.maybeOf(context)?.pop(),
      tooltip: MaterialLocalizations.of(context).backButtonTooltip,
    );
  }

  @override
  List<Widget>? buildActions(BuildContext context) {
    return [
      if (query.isNotEmpty)
        IconButton(
          icon: const Icon(AIcons.clear),
          onPressed: () {
            query = '';
            showSuggestions(context);
          },
          tooltip: context.l10n.clearTooltip,
        ),
    ];
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    final l10n = context.l10n;
    final suggestions = {
      l10n.viewerInfoSearchSuggestionDate: 'date or time or when -timer -uptime -exposure -timeline -verbatim',
      l10n.viewerInfoSearchSuggestionDescription: 'description or title or comment or textual or abstract or object name -line',
      l10n.viewerInfoSearchSuggestionDimensions: 'width or height or dimension or framesize or imagelength',
      l10n.viewerInfoSearchSuggestionResolution: 'resolution',
      l10n.viewerInfoSearchSuggestionRights: 'rights or copyright or attribution or license or artist or creator or by-line or credit -tool',
    };
    return ListView(
      children: suggestions.entries
          .map(
            (kv) => ListTile(
              title: Text(kv.key),
              onTap: () {
                query = kv.value;
                showResults(context);
              },
            ),
          )
          .toList(),
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    if (query.isEmpty) {
      showSuggestions(context);
      return const SizedBox();
    }

    final queryParts = query.toUpperCase().split(' ')..removeWhere((s) => s.isEmpty);
    final queryExcludeIncludeGroups = groupBy<String, bool>(queryParts, (s) => s.startsWith('-'));
    final queryExcludeAll = (queryExcludeIncludeGroups[true] ?? []).map((s) => s.substring(1));
    final queryIncludeAny = (queryExcludeIncludeGroups[false] ?? []).join(' ').split(' OR ');

    bool testKey(String key) {
      key = key.toUpperCase();
      return queryIncludeAny.any(key.contains) && queryExcludeAll.every((q) => !key.contains(q));
    }

    final tiles = metadataNotifier.value
        .map((k, v) => MapEntry(k, v.filterKeys(testKey)))
        .entries
        .where((kv) => kv.value.tags.isNotEmpty)
        .map(
          (kv) => MetadataDirTile(
            entry: entry,
            title: kv.key,
            dir: kv.value,
            initiallyExpanded: true,
            showThumbnails: false,
          ),
        )
        .toList();
    final StatelessWidget childValue;
    if (tiles.isEmpty) {
      childValue = EmptyContent(icon: AIcons.info, text: context.l10n.viewerInfoSearchEmpty);
    } else {
      childValue = EmbeddedDataOpener(enabled: !isSelecting, entry: entry, child: ListView.builder(padding: const EdgeInsets.all(8), itemBuilder: (context, index) => tiles[index], itemCount: tiles.length));
    }
    return MediaQueryDataProvider(
      child: SafeArea(
        child: childValue,
      ),
    );
  }
}
