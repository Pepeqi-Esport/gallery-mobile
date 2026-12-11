import 'dart:typed_data';

import 'package:gallery/app/providers/image/thumbnail_provider.dart';
import 'package:gallery/app/models/entry/entry.dart';
import 'package:gallery/app/models/entry/extensions/images.dart';
import 'package:model/model.dart';
import 'package:gallery/app/models/entry/extensions/props.dart';
import 'package:gallery/app/models/settings/settings.dart';
import 'package:gallery/app/services/android_debug_service.dart';
import 'package:gallery/views/components/common/basic/keep_alive.dart';
import 'package:gallery/views/components/common/identity/expansion_tile.dart';
import 'package:gallery/views/pages/settings/language/locales.dart';
import 'package:material_ui/material_ui.dart';

class const ThumbnailsTab({
  super.key,
  required final GalleryEntry entry,
}) extends StatefulWidget {
  @override
  State<ThumbnailsTab> createState() => _ThumbnailsTabState();
}

class _ThumbnailsTabState extends State<ThumbnailsTab> {
  late final Future<List<MapEntry<ThumbnailMethod, Uint8List?>>> _byMethodLoader;

  GalleryEntry get entry => widget.entry;

  @override
  void initState() {
    super.initState();
    final List<VideoThumbnailMethod>? videoThumbnailMethodsValue;
    if (entry.isVideo) {
      videoThumbnailMethodsValue = settings.videoThumbnailMethods;
    } else {
      videoThumbnailMethodsValue = null;
    }
    final providerKey = ThumbnailProviderKey(
      uri: entry.uri,
      mimeType: entry.mimeType,
      pageId: entry.pageId,
      rotationDegrees: entry.rotationDegrees,
      isFlipped: entry.isFlipped,
      dateModifiedMillis: entry.dateModifiedMillis ?? -1,
      videoThumbnailMethods: videoThumbnailMethodsValue,
    );
    _byMethodLoader = Future.wait(
      ThumbnailMethod.values.map((method) async {
        final bytes = await AndroidDebugService.getThumbnail(providerKey, method);
        return MapEntry(method, bytes);
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(8),
      children: [
        AKeepAlive(
          child: GalleryExpansionTile(
            title: 'Cached',
            locale: KnownLocale.english,
            children: entry.cachedThumbnails
                .expand(
                  (provider) => [
                    Text('Thumb extent: ${provider.key.extent}'),
                    Image(image: provider),
                    const SizedBox(height: 16),
                  ],
                )
                .toList(),
          ),
        ),
        AKeepAlive(
          child: FutureBuilder<List<MapEntry<ThumbnailMethod, Uint8List?>>>(
            future: _byMethodLoader,
            builder: (context, snapshot) {
              if (snapshot.hasError) return Text(snapshot.error.toString());
              if (snapshot.connectionState != ConnectionState.done) return const SizedBox();

              final result = snapshot.data!;

              return GalleryExpansionTile(
                title: 'By method',
                locale: KnownLocale.english,
                children: result.expand((kv) {
                  final method = kv.key;
                  final bytes = kv.value;
                  return <Widget>[
                    Text('$method'),
                    if (bytes != null) Image.memory(bytes) else const Text('null'),
                  ];
                }).toList(),
              );
            },
          ),
        ),
      ],
    );
  }
}
