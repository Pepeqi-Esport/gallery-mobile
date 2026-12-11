import 'dart:async';

import 'package:gallery/app/models/entry/entry.dart';
import 'package:gallery/app/models/entry/extensions/catalog.dart';
import 'package:gallery/app/models/entry/extensions/metadata_edition.dart';
import 'package:gallery/app/models/entry/extensions/multipage.dart';
import 'package:gallery/app/models/entry/extensions/props.dart';
import 'package:gallery/app/models/filters/covered/tag.dart';
import 'package:gallery/app/models/filters/filters.dart';
import 'package:gallery/app/models/filters/placeholder.dart';
import 'package:gallery/app/models/metadata/date_modifier.dart';
import 'package:gallery/app/models/source/collection_lens.dart';
import 'package:gallery/config/ref/mime_types.dart';
import 'package:gallery/app/services/common/services.dart';
import 'package:gallery/views/pages/collection/entry_set_action_delegate.dart';
import 'package:gallery/views/components/common/extensions/build_context.dart';
import 'package:gallery/views/components/dialogs/confirmation_dialog.dart';
import 'package:gallery/views/components/dialogs/app_dialog.dart';
import 'package:gallery/views/components/dialogs/entry_editors/edit_date_dialog.dart';
import 'package:gallery/views/components/dialogs/entry_editors/edit_description_dialog.dart';
import 'package:gallery/views/components/dialogs/entry_editors/edit_location_dialog.dart';
import 'package:gallery/views/components/dialogs/entry_editors/edit_rating_dialog.dart';
import 'package:gallery/views/components/dialogs/entry_editors/remove_metadata_dialog.dart';
import 'package:gallery/views/components/dialogs/entry_editors/tag_editor_page.dart';
import 'package:model/model.dart';
import 'package:material_ui/material_ui.dart';

mixin EntryEditorMixin {
  Future<DateModifier?> selectDateModifier(BuildContext context, Set<GalleryEntry> entries, CollectionLens? collection) async {
    if (entries.isEmpty) return null;

    return showGalleryDialog<DateModifier>(
      context: context,
      builder: (context) => EditEntryDateDialog(
        entry: entries.first,
        collection: collection,
      ),
      routeSettings: const RouteSettings(name: EditEntryDateDialog.routeName),
    );
  }

  Future<LocationEditActionResult?> selectLocation(BuildContext context, Set<GalleryEntry> entries, CollectionLens? collection) async {
    if (entries.isEmpty) return null;

    return showGalleryDialog<LocationEditActionResult>(
      context: context,
      builder: (context) => EditEntryLocationDialog(
        entries: entries,
        collection: collection,
      ),
      routeSettings: const RouteSettings(name: EditEntryLocationDialog.routeName),
    );
  }

  Future<Map<DescriptionField, String?>?> selectTitleDescriptionModifier(BuildContext context, Set<GalleryEntry> entries) async {
    if (entries.isEmpty) return null;

    final entry = entries.first;
    final initialTitle = entry.catalogMetadata?.xmpTitle ?? '';
    final fields = await metadataFetchService.getOverlayMetadata(entry, {MetadataSyntheticField.description});
    final initialDescription = fields.description ?? '';

    return showGalleryDialog<Map<DescriptionField, String?>>(
      context: context,
      builder: (context) => EditEntryTitleDescriptionDialog(
        initialTitle: initialTitle,
        initialDescription: initialDescription,
      ),
      routeSettings: const RouteSettings(name: EditEntryTitleDescriptionDialog.routeName),
    );
  }

  Future<int?> selectRating(BuildContext context, Set<GalleryEntry> entries) async {
    if (entries.isEmpty) return null;

    return showGalleryDialog<int>(
      context: context,
      builder: (context) => EditEntryRatingDialog(
        entry: entries.first,
      ),
      routeSettings: const RouteSettings(name: EditEntryRatingDialog.routeName),
    );
  }

  Future<Map<GalleryEntry, Set<String>>?> selectTags(BuildContext context, Set<GalleryEntry> entries) async {
    if (entries.isEmpty) return null;

    final oldTagsByEntry = Map.fromEntries(
      entries.map((v) {
        return MapEntry(v, v.tags.map(TagFilter.new).toSet());
      }),
    );
    final filtersByEntry =
        await Navigator.maybeOf(context)?.push<Map<GalleryEntry, Set<CollectionFilter>>>(
          MaterialPageRoute(
            settings: const RouteSettings(name: TagEditorPage.routeName),
            builder: (context) => TagEditorPage(
              tagsByEntry: oldTagsByEntry,
            ),
          ),
        ) ??
        oldTagsByEntry;

    final newTagsByEntry = <GalleryEntry, Set<String>>{};
    await Future.forEach(filtersByEntry.entries, (kv) async {
      final entry = kv.key;
      final filters = kv.value;
      newTagsByEntry[entry] = await getTagsFromFilters(filters, entry);
    });

    return newTagsByEntry;
  }

  Future<Set<String>> getTagsFromFilters(Set<CollectionFilter> filters, GalleryEntry entry) async {
    final tags = filters.whereType<TagFilter>().map((v) => v.tag).toSet();
    final placeholderTags = await Future.wait(filters.whereType<PlaceholderFilter>().map((v) => v.toTag(entry)));
    tags.addAll(placeholderTags.nonNulls.where((v) => v.isNotEmpty));
    return tags;
  }

  Future<Set<MetadataType>?> selectMetadataToRemove(BuildContext context, Set<GalleryEntry> entries) async {
    if (entries.isEmpty) return null;

    final types = await showGalleryDialog<Set<MetadataType>>(
      context: context,
      builder: (context) => RemoveEntryMetadataDialog(
        showJpegTypes: entries.any((entry) => entry.mimeType == MimeTypes.jpeg),
      ),
      routeSettings: const RouteSettings(name: RemoveEntryMetadataDialog.routeName),
    );
    if (types == null || types.isEmpty) return null;

    if (entries.any((entry) => entry.isMotionPhoto) && types.contains(MetadataType.xmp)) {
      final l10n = context.l10n;
      if (!await showConfirmationDialog(
        context: context,
        message: l10n.removeEntryMetadataMotionPhotoXmpWarningDialogMessage,
        ok: l10n.applyButtonLabel,
      )) {
        return null;
      }
    }

    return types;
  }

  Future<bool> checkUndatedItems(BuildContext context, Set<GalleryEntry> entries) async {
    // make sure entries are catalogued before we check whether they have a metadata date
    await Future.forEach(entries.where((entry) => !entry.isCatalogued), (entry) async {
      await entry.catalog(background: false, force: false, persistSourceFields: false);
    });

    final undatedItems = entries.where((entry) {
      if (!entry.isCatalogued) return false;
      return !entry.isDated;
    }).toSet();

    if (undatedItems.isNotEmpty) {
      // save metadata date before file operation
      final entriesToDate = undatedItems.where((entry) => entry.canEditDate).toSet();
      if (entriesToDate.isNotEmpty) {
        await EntrySetActionDelegate().editDate(
          context,
          entries: entriesToDate,
          modifier: DateModifier.copyField(.fileModifiedDate),
          showResult: false,
        );
        // recatalog so that the metadata dates are not ignored when best dates are evaluated
        await Future.forEach(entriesToDate, (entry) async {
          await entry.catalog(background: false, force: true, persistSourceFields: true);
          await localMediaDb.updateCatalogMetadata(entry.id, entry.catalogMetadata);
        });
      }
    }
    return true;
  }
}
