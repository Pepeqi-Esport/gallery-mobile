import 'package:gallery/app/models/entry/entry.dart';
import 'package:gallery/app/models/source/collection_lens.dart';
import 'package:gallery/app/models/source/section_keys.dart';
import 'package:gallery/views/pages/collection/grid/headers/any.dart';
import 'package:gallery/views/components/common/grid/header.dart';
import 'package:gallery/views/components/common/grid/sections/provider.dart';
import 'package:material_ui/material_ui.dart';

class SectionedEntryListLayoutProvider extends SectionedListLayoutProvider<GalleryEntry> {
  final CollectionLens collection;
  final bool selectable;

  new({
    super.key,
    required this.collection,
    required this.selectable,
    required super.scrollableWidth,
    required super.tileLayout,
    required super.columnCount,
    required super.spacing,
    required super.horizontalPadding,
    required double tileExtent,
    required super.tileBuilder,
    required super.tileAnimationDelay,
    required super.child,
  }) : super(
         tileWidth: tileExtent,
         tileHeight: tileExtent,
         coverRatioResolver: (item) => item.displayAspectRatio,
       );

  @override
  bool get showHeaders => collection.showHeaders;

  @override
  Map<SectionKey, List<GalleryEntry>> get sections => collection.sections;

  @override
  double getHeaderExtent(BuildContext context, SectionKey sectionKey) {
    final headerExtent = sectionKey.getPreferredHeight(context, scrollableWidth, source: collection.source);
    return headerExtent + SectionHeader.padding.vertical + SectionHeader.margin.vertical;
  }

  @override
  Widget buildHeader(BuildContext context, SectionKey sectionKey, double headerExtent) {
    return CollectionSectionHeader(
      collection: collection,
      sectionKey: sectionKey,
      height: headerExtent,
      selectable: selectable,
    );
  }
}
