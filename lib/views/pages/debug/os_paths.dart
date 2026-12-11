import 'dart:collection';

import 'package:gallery/app/services/android_debug_service.dart';
import 'package:gallery/views/components/common/identity/expansion_tile.dart';
import 'package:gallery/views/pages/settings/language/locales.dart';
import 'package:gallery/views/pages/viewer/info/common.dart';
import 'package:material_ui/material_ui.dart';

class const DebugOSPathSection({super.key}) extends StatefulWidget {
  @override
  State<DebugOSPathSection> createState() => _DebugOSPathSectionState();
}

class _DebugOSPathSectionState extends State<DebugOSPathSection> with AutomaticKeepAliveClientMixin {
  late Future<Map> _loader;

  @override
  void initState() {
    super.initState();
    _loader = AndroidDebugService.getContextDirs();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    return GalleryExpansionTile(
      title: 'OS Paths',
      locale: KnownLocale.english,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 8, right: 8, bottom: 8),
          child: FutureBuilder<Map>(
            future: _loader,
            builder: (context, snapshot) {
              if (snapshot.hasError) return Text(snapshot.error.toString());
              if (snapshot.connectionState != ConnectionState.done) return const SizedBox();
              final data = SplayTreeMap.of(snapshot.data!.map((k, v) => MapEntry(k.toString(), v?.toString() ?? 'null')));
              return InfoRowGroup(info: data);
            },
          ),
        ),
      ],
    );
  }

  @override
  bool get wantKeepAlive => true;
}
