import 'package:gallery/config/ref/metadata/xmp.dart';
import 'package:gallery/config/ref/mime_types.dart';
import 'package:gallery/views/components/common/extensions/build_context.dart';
import 'package:gallery/views/pages/viewer/info/common.dart';
import 'package:gallery/views/pages/viewer/info/embedded/notifications.dart';
import 'package:gallery/views/pages/viewer/info/metadata/model/xmp_card_data.dart';
import 'package:gallery/views/pages/viewer/info/metadata/model/xmp_namespaces.dart';

class XmpBasicNamespace extends XmpNamespace {
  new({required super.schemaRegistryPrefixes, required super.rawProps}) : super(nsUri: XmpNamespaces.xmp);

  @override
  late final List<XmpCardData> cards = [
    XmpCardData(
      RegExp(nsPrefix + r'Thumbnails\[(\d+)\]/(.*)'),
      spanBuilders: (index, struct) {
        return {
          if (struct.containsKey('xmpGImg:image'))
            'Image': InfoRowGroup.linkSpanBuilder(
              linkText: (context) => context.l10n.viewerInfoOpenLinkText,
              onTap: (context) => OpenEmbeddedDataNotification.xmp(
                propPath: [
                  const [XmpNamespaces.xmp, 'Thumbnails'],
                  index,
                  const [XmpNamespaces.xmpGImg, 'image'],
                ],
                mimeType: MimeTypes.jpeg,
              ).dispatch(context),
            ),
        };
      },
    ),
  ];
}
