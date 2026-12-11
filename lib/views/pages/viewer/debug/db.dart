import 'package:gallery/app/models/entry/entry.dart';
import 'package:gallery/app/models/metadata/address.dart';
import 'package:gallery/app/models/metadata/catalog.dart';
import 'package:gallery/app/models/metadata/trash.dart';
import 'package:gallery/app/models/source/collection_source.dart';
import 'package:gallery/app/models/viewer/video_playback.dart';
import 'package:gallery/config/ref/mime_types.dart';
import 'package:gallery/app/services/common/services.dart';
import 'package:gallery/views/pages/viewer/debug/utils.dart';
import 'package:gallery/views/pages/viewer/info/common.dart';
import 'package:collection/collection.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class DbTab extends StatefulWidget {
  final GalleryEntry entry;

  const new({
    super.key,
    required this.entry,
  });

  @override
  State<DbTab> createState() => _DbTabState();
}

class _DbTabState extends State<DbTab> {
  late Future<DateAndZone?> _dbDateLoader;
  late Future<GalleryEntry?> _dbEntryLoader;
  late Future<CatalogMetadata?> _dbMetadataLoader;
  late Future<AddressDetails?> _dbAddressLoader;
  late Future<TrashDetails?> _dbTrashDetailsLoader;
  late Future<VideoPlaybackRow?> _dbVideoPlaybackLoader;

  GalleryEntry get entry => widget.entry;

  @override
  void initState() {
    super.initState();
    _loadDatabase();
  }

  void _loadDatabase() {
    final id = entry.id;
    _dbDateLoader = localMediaDb.loadDates().then((values) => values[id]);
    _dbEntryLoader = localMediaDb.loadEntriesById({id}).then((values) => values.firstOrNull);
    _dbMetadataLoader = localMediaDb.loadCatalogMetadata().then((values) => values.firstWhereOrNull((row) => row.id == id));
    _dbAddressLoader = localMediaDb.loadAddresses().then((values) => values.firstWhereOrNull((row) => row.id == id));
    _dbTrashDetailsLoader = localMediaDb.loadAllTrashDetails().then((values) => values.firstWhereOrNull((row) => row.id == id));
    _dbVideoPlaybackLoader = localMediaDb.loadVideoPlayback(id);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        FutureBuilder<DateAndZone?>(
          future: _dbDateLoader,
          builder: (context, snapshot) {
            if (snapshot.hasError) return Text(snapshot.error.toString());
            if (snapshot.connectionState != ConnectionState.done) return const SizedBox();
            final (dateMillis, timeZoneOffsetMinutes) = snapshot.data ?? (null, null);
            final String conditionalValue;
            if (dateMillis == null) {
              conditionalValue = ' no row';
            } else {
              conditionalValue = '';
            }
            return Column(
              crossAxisAlignment: .start,
              children: [
                Text('DB date:${conditionalValue}'),
                if (dateMillis != null)
                  InfoRowGroup(
                    info: {
                      'dateMillis': ViewerDebugUtils.toDateValue(dateMillis, isUtc: timeZoneOffsetMinutes != null),
                      'timeZoneOffsetMinutes': '$timeZoneOffsetMinutes',
                    },
                  ),
              ],
            );
          },
        ),
        const SizedBox(height: 16),
        FutureBuilder<GalleryEntry?>(
          future: _dbEntryLoader,
          builder: (context, snapshot) {
            if (snapshot.hasError) return Text(snapshot.error.toString());
            if (snapshot.connectionState != ConnectionState.done) return const SizedBox();
            final data = snapshot.data;
            final String conditionalValue2;
            if (data == null) {
              conditionalValue2 = ' no row';
            } else {
              conditionalValue2 = '';
            }
            return Column(
              crossAxisAlignment: .start,
              children: [
                Text('DB entry:${conditionalValue2}'),
                if (data != null) ...[
                  ElevatedButton(
                    onPressed: () async {
                      final source = context.read<CollectionSource>();
                      await source.removeEntries({entry.uri}, includeTrash: true);
                    },
                    child: const Text('Untrack entry'),
                  ),
                  ElevatedButton(
                    onPressed: () async {
                      final duplicates = {entry.copyWith(id: localMediaDb.nextId)};
                      final source = context.read<CollectionSource>();
                      source.addEntries(duplicates);
                      await localMediaDb.insertEntries(duplicates);
                    },
                    child: const Text('Duplicate entry'),
                  ),
                  ElevatedButton(
                    onPressed: () async {
                      await localMediaDb.updateEntry(entry.id, entry.copyWith(mimeType: MimeTypes.jpeg));
                      await localMediaDb.updateCatalogMetadata(
                        entry.id,
                        entry.catalogMetadata?.copyWith(
                          isAnimated: false,
                        ),
                      );
                    },
                    child: const Text('Update as JPEG in DB'),
                  ),
                  ElevatedButton(
                    onPressed: () async {
                      await appService.open(Uri.file(entry.path!).toString(), MimeTypes.jpeg, forceChooser: true);
                    },
                    child: const Text('Open as JPEG content'),
                  ),
                  InfoRowGroup(
                    info: Map.fromEntries(data.toDatabaseMap().entries.map((kv) => MapEntry(kv.key, kv.value?.toString() ?? ''))),
                  ),
                ],
              ],
            );
          },
        ),
        const SizedBox(height: 16),
        FutureBuilder<CatalogMetadata?>(
          future: _dbMetadataLoader,
          builder: (context, snapshot) {
            if (snapshot.hasError) return Text(snapshot.error.toString());
            if (snapshot.connectionState != ConnectionState.done) return const SizedBox();
            final data = snapshot.data;
            final String conditionalValue3;
            if (data == null) {
              conditionalValue3 = ' no row';
            } else {
              conditionalValue3 = '';
            }
            return Column(
              crossAxisAlignment: .start,
              children: [
                Text('DB metadata:${conditionalValue3}'),
                if (data != null)
                  InfoRowGroup(
                    info: Map.fromEntries(data.toMap().entries.map((kv) => MapEntry(kv.key, kv.value?.toString() ?? ''))),
                  ),
              ],
            );
          },
        ),
        const SizedBox(height: 16),
        FutureBuilder<AddressDetails?>(
          future: _dbAddressLoader,
          builder: (context, snapshot) {
            if (snapshot.hasError) return Text(snapshot.error.toString());
            if (snapshot.connectionState != ConnectionState.done) return const SizedBox();
            final data = snapshot.data;
            final String conditionalValue4;
            if (data == null) {
              conditionalValue4 = ' no row';
            } else {
              conditionalValue4 = '';
            }
            return Column(
              crossAxisAlignment: .start,
              children: [
                Text('DB address:${conditionalValue4}'),
                if (data != null)
                  InfoRowGroup(
                    info: Map.fromEntries(data.toMap().entries.map((kv) => MapEntry(kv.key, kv.value?.toString() ?? ''))),
                  ),
              ],
            );
          },
        ),
        const SizedBox(height: 16),
        FutureBuilder<TrashDetails?>(
          future: _dbTrashDetailsLoader,
          builder: (context, snapshot) {
            if (snapshot.hasError) return Text(snapshot.error.toString());
            if (snapshot.connectionState != ConnectionState.done) return const SizedBox();
            final data = snapshot.data;
            final String conditionalValue5;
            if (data == null) {
              conditionalValue5 = ' no row';
            } else {
              conditionalValue5 = '';
            }
            return Column(
              crossAxisAlignment: .start,
              children: [
                Text('DB trash details:${conditionalValue5}'),
                if (data != null) ...[
                  ElevatedButton(
                    onPressed: () async {
                      entry.trashDetails = null;
                      await localMediaDb.updateTrash(entry.id, entry.trashDetails);
                      _loadDatabase();
                    },
                    child: const Text('Remove details'),
                  ),
                  InfoRowGroup(
                    info: {
                      'dateMillis': ViewerDebugUtils.toDateValue(data.dateMillis),
                      'path': data.path,
                    },
                  ),
                ],
              ],
            );
          },
        ),
        const SizedBox(height: 16),
        FutureBuilder<VideoPlaybackRow?>(
          future: _dbVideoPlaybackLoader,
          builder: (context, snapshot) {
            if (snapshot.hasError) return Text(snapshot.error.toString());
            if (snapshot.connectionState != ConnectionState.done) return const SizedBox();
            final data = snapshot.data;
            final String conditionalValue6;
            if (data == null) {
              conditionalValue6 = ' no row';
            } else {
              conditionalValue6 = '';
            }
            return Column(
              crossAxisAlignment: .start,
              children: [
                Text('DB video playback:${conditionalValue6}'),
                if (data != null)
                  InfoRowGroup(
                    info: {
                      'resumeTimeMillis': '${data.resumeTimeMillis}',
                    },
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}
