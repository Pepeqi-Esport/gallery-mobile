import 'dart:collection';
import 'dart:convert';

import 'package:gallery/app/utils/xmp_utils.dart';
import 'package:gallery/views/pages/viewer/info/metadata/model/xmp_namespaces.dart';
import 'package:collection/collection.dart';
import 'package:material_ui/material_ui.dart';

class const XmpDirTileBody({
  super.key,
  required final SplayTreeMap<String, String> allTags,
  required final SplayTreeMap<String, String> tags,
}) extends StatefulWidget {
  @override
  State<XmpDirTileBody> createState() => _XmpDirTileBodyState();
}

class _XmpDirTileBodyState extends State<XmpDirTileBody> {
  late final Map<String, String> _schemaRegistryPrefixes, _tags;

  static const schemaRegistryPrefixesKey = 'schemaRegistryPrefixes';

  @override
  void initState() {
    super.initState();
    _tags = Map.from(widget.tags)..remove(schemaRegistryPrefixesKey);
    final jsonString = widget.allTags[schemaRegistryPrefixesKey];
    final Map<String, Object?>? prefixesDecoded;
    if (jsonString != null) {
      prefixesDecoded = jsonDecode(jsonString) as Map<String, Object?>;
    } else {
      prefixesDecoded = null;
    }
    _schemaRegistryPrefixes = Map.fromEntries((prefixesDecoded ?? {}).entries.map((kv) => MapEntry(kv.key, kv.value as String)));
  }

  @override
  Widget build(BuildContext context) {
    final sections =
        groupBy<MapEntry<String, String>, String>(_tags.entries, (kv) {
            final fullKey = kv.key;
            final i = fullKey.indexOf(XMP.propNamespaceSeparator);
            final String nsPrefix;
            if (i == -1) {
              nsPrefix = '';
            } else {
              nsPrefix = fullKey.substring(0, i + 1);
            }
            return nsPrefix;
          }).entries.map((kv) {
            final nsPrefix = kv.key;
            final rawProps = Map.fromEntries(kv.value);
            return XmpNamespace.create(_schemaRegistryPrefixes, nsPrefix, rawProps);
          }).toList()
          ..sort((a, b) => compareAsciiUpperCase(a.displayTitle, b.displayTitle));

    return Column(
      crossAxisAlignment: .start,
      children: sections.expand((section) => section.buildNamespaceSection(context)).toList(),
    );
  }
}
