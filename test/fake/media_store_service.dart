import 'package:gallery/app/models/entry/entry.dart';
import 'package:gallery/app/models/entry/extensions/keys.dart';
import 'package:gallery/app/models/entry/origins.dart';
import 'package:gallery/config/ref/mime_types.dart';
import 'package:gallery/app/services/common/image_op_events.dart';
import 'package:gallery/app/services/media/media_store_service.dart';
import 'package:test/fake.dart';

class FakeMediaStoreService extends Fake implements MediaStoreService {
  late Set<GalleryEntry> entries;
  Duration? latency;

  void reset() {
    entries = {};
    latency = null;
  }

  @override
  Future<List<int>> checkObsoleteContentIds(List<int?> knownContentIds) async {
    if (latency != null) await Future.pause(latency!);
    return [];
  }

  @override
  Future<List<int>> checkObsoletePaths(Map<int?, String?> knownPathById) async {
    if (latency != null) await Future.pause(latency!);
    return [];
  }

  @override
  Future<Map<String, int>?> getGenerationByVolume() async {
    if (latency != null) await Future.pause(latency!);
    return null;
  }

  @override
  Stream<GalleryEntry> getEntries(Map<int?, int?> knownEntries, {String? directory}) => Stream.fromIterable(entries);

  static var _lastId = 1;

  static int get nextId => _lastId++;

  static int get dateMillis => DateTime.now().millisecondsSinceEpoch;

  static GalleryEntry newImage(String album, String fileNameWithoutExtension, {int? id, int? contentId}) {
    id ??= nextId;
    contentId ??= id;
    final _dateMillis = dateMillis;
    final _dateSecs = _dateMillis ~/ 1000;
    return GalleryEntry(
      origin: EntryOrigins.mediaStoreContent,
      id: id,
      uri: 'content://media/external/images/media/$contentId',
      path: '$album/$fileNameWithoutExtension.jpg',
      contentId: contentId,
      pageId: null,
      mimeType: MimeTypes.jpeg,
      width: 360,
      height: 720,
      rotationDegrees: 0,
      sizeBytes: 42,
      sourceTitle: fileNameWithoutExtension,
      dateAddedSecs: _dateSecs,
      dateModifiedMillis: _dateMillis,
      sourceDateTakenMillis: _dateMillis,
      durationMillis: null,
      trashed: false,
    );
  }

  static MoveOpEvent moveOpEventForMove(GalleryEntry entry, String sourceAlbum, String destinationAlbum) {
    final newContentId = nextId;
    return MoveOpEvent(
      success: true,
      skipped: false,
      uri: entry.uri,
      newFields: {
        EntryFields.uri: 'content://media/external/images/media/$newContentId',
        EntryFields.contentId: newContentId,
        EntryFields.path: entry.path!.replaceFirst(sourceAlbum, destinationAlbum),
        EntryFields.dateModifiedMillis: FakeMediaStoreService.dateMillis,
      },
      deleted: false,
    );
  }

  static MoveOpEvent moveOpEventForRename(GalleryEntry entry, String newName) {
    final newContentId = nextId;
    final oldName = entry.fileNameWithoutExtension!;
    return MoveOpEvent(
      success: true,
      skipped: false,
      uri: entry.uri,
      newFields: {
        EntryFields.uri: 'content://media/external/images/media/$newContentId',
        EntryFields.contentId: newContentId,
        EntryFields.path: entry.path!.replaceFirst(oldName, newName),
        EntryFields.dateModifiedMillis: FakeMediaStoreService.dateMillis,
      },
      deleted: false,
    );
  }
}
