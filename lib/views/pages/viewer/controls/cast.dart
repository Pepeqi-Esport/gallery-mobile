import 'package:gallery/app/models/entry/entry.dart';
import 'package:material_ui/material_ui.dart';

mixin CastMixin {
  bool get isCasting => false;

  Future<void> initCast(BuildContext context, List<GalleryEntry> entries) async {}

  Future<void> stopCast() async {}

  Future<void> castEntry(GalleryEntry entry) async {}
}
