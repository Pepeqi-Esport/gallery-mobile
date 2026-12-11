import 'package:gallery/app/models/grouping/common.dart';
import 'package:gallery/app/models/settings/settings.dart';
import 'package:gallery/views/components/common/identity/expansion_tile.dart';
import 'package:gallery/views/components/common/identity/highlight_title.dart';
import 'package:gallery/views/pages/settings/language/locales.dart';
import 'package:gallery/views/pages/viewer/info/common.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class const DebugGroupsSection({super.key}) extends StatefulWidget {
  @override
  State<DebugGroupsSection> createState() => _DebugGroupsSectionState();
}

class _DebugGroupsSectionState extends State<DebugGroupsSection> with AutomaticKeepAliveClientMixin {
  @override
  Widget build(BuildContext context) {
    super.build(context);

    return Consumer<Settings>(
      builder: (context, settings, child) {
        return GalleryExpansionTile(
          title: 'Groups',
          locale: KnownLocale.english,
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 8, right: 8, bottom: 8),
              child: Column(
                crossAxisAlignment: .start,
                children: [
                  const HighlightTitle(
                    title: 'Albums (Grouping)',
                    locale: KnownLocale.english,
                  ),
                  InfoRowGroup(
                    info: Map.fromEntries(albumGrouping.allGroups.entries.map((kv) => MapEntry(kv.key.toString(), kv.value.toString()))),
                  ),
                  const HighlightTitle(
                    title: 'Albums (Settings)',
                    locale: KnownLocale.english,
                  ),
                  InfoRowGroup(
                    info: Map.fromEntries(settings.albumGroups.entries.map((kv) => MapEntry(kv.key.toString(), kv.value.toString()))),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(left: 8, right: 8, bottom: 8),
              child: Column(
                crossAxisAlignment: .start,
                children: [
                  const HighlightTitle(
                    title: 'Tags (Grouping)',
                    locale: KnownLocale.english,
                  ),
                  InfoRowGroup(
                    info: Map.fromEntries(tagGrouping.allGroups.entries.map((kv) => MapEntry(kv.key.toString(), kv.value.toString()))),
                  ),
                  const HighlightTitle(
                    title: 'Tags (Settings)',
                    locale: KnownLocale.english,
                  ),
                  InfoRowGroup(
                    info: Map.fromEntries(settings.tagGroups.entries.map((kv) => MapEntry(kv.key.toString(), kv.value.toString()))),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  bool get wantKeepAlive => true;
}
