import 'package:gallery/app/services/android_debug_service.dart';
import 'package:gallery/views/components/common/basic/query_bar.dart';
import 'package:gallery/views/components/common/identity/expansion_tile.dart';
import 'package:gallery/views/components/common/identity/highlight_title.dart';
import 'package:gallery/views/pages/settings/language/locales.dart';
import 'package:gallery/views/pages/viewer/info/common.dart';
import 'package:collection/collection.dart';
import 'package:material_ui/material_ui.dart';

class const DebugOSCodecSection({super.key}) extends StatefulWidget {
  @override
  State<DebugOSCodecSection> createState() => _DebugOSCodecSectionState();
}

class _DebugOSCodecSectionState extends State<DebugOSCodecSection> with AutomaticKeepAliveClientMixin {
  late Future<List<Map>> _loader;
  final ValueNotifier<String> _queryNotifier = ValueNotifier('');

  @override
  void initState() {
    super.initState();
    _loader = AndroidDebugService.getCodecs();
  }

  @override
  void dispose() {
    _queryNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    return GalleryExpansionTile(
      title: 'OS Codecs',
      locale: KnownLocale.english,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 8, right: 8, bottom: 8),
          child: FutureBuilder<List<Map>>(
            future: _loader,
            builder: (context, snapshot) {
              if (snapshot.hasError) return Text(snapshot.error.toString());
              if (snapshot.connectionState != ConnectionState.done) return const SizedBox();

              final codecs = snapshot.data!.map((codec) {
                return codec.map((k, v) => MapEntry(k.toString(), v.toString()));
              }).toList()..sort((a, b) => compareNatural(a['rank'] ?? '', b['rank'] ?? ''));
              final byEncoder = groupBy<Map<String, String>, bool>(codecs, (v) => v['isEncoder'] == 'true');
              final decoders = byEncoder[false] ?? [];
              final encoders = byEncoder[true] ?? [];

              Widget _toCodecColumn(List<Map<String, String>> codecs) => ValueListenableBuilder<String>(
                valueListenable: _queryNotifier,
                builder: (context, query, child) => Column(
                  crossAxisAlignment: .start,
                  children: codecs.expand((codecInfo) {
                    if ((query.isEmpty || codecInfo.keys.any((key) => key.contains(query)))) {
                      return [InfoRowGroup(info: Map.fromEntries(codecInfo.entries.where((kv) => kv.key != 'isEncoder'))), const Divider()];
                    } else {
                      return <Widget>[];
                    }
                  }).toList(),
                ),
              );
              return Column(
                crossAxisAlignment: .start,
                children: [
                  QueryBar(queryNotifier: _queryNotifier),
                  const HighlightTitle(
                    title: 'Decoders',
                    locale: KnownLocale.english,
                  ),
                  _toCodecColumn(decoders),
                  const HighlightTitle(
                    title: 'Encoders',
                    locale: KnownLocale.english,
                  ),
                  _toCodecColumn(encoders),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  @override
  bool get wantKeepAlive => true;
}
