import 'package:gallery/app/models/entry/entry.dart';
import 'package:gallery/app/models/metadata/catalog.dart';
import 'package:gallery/app/services/metadata/metadata_fetch_service.dart';
import 'package:flutter/foundation.dart';
import 'package:test/fake.dart';

class FakeMetadataFetchService extends Fake implements MetadataFetchService {
  final Map<GalleryEntry, Map> _metaMap = {};

  void setUp(GalleryEntry entry, CatalogMetadata metadata) => _metaMap[entry] = metadata.toMap();

  @override
  Future<Map?> getCatalogMetadata(GalleryEntry entry, {bool background = false}) => SynchronousFuture(_metaMap[entry]);
}
