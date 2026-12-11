import 'package:gallery/app/models/filters/filters.dart';
import 'package:gallery/app/models/settings/settings.dart';
import 'package:gallery/app/models/source/collection_source.dart';
import 'package:gallery/app/utils/file_utils.dart';
import 'package:gallery/views/components/common/extensions/build_context.dart';
import 'package:gallery/views/components/common/grid/draggable_thumb_label.dart';
import 'package:model/model.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class FilterDraggableThumbLabel<T extends CollectionFilter> extends StatelessWidget {
  final SortFactor sortFactor;
  final double offsetY;

  const new({
    super.key,
    required this.sortFactor,
    required this.offsetY,
  });

  @override
  Widget build(BuildContext context) {
    return DraggableThumbLabel<FilterGridItem<T>>(
      offsetY: offsetY,
      lineBuilder: (context, filterGridItem) {
        switch (sortFactor) {
          case .date:
            return [
              DraggableThumbLabel.formatMonthThumbLabel(context, settings.galleryLocale, filterGridItem.entry?.bestDate),
            ];
          case .chipName:
          case .path:
            return [
              filterGridItem.filter.getLabel(context),
            ];
          case .count:
            return [
              context.l10n.itemCount(context.read<CollectionSource>().count(filterGridItem.filter)),
            ];
          case .size:
            return [
              formatFileSize(settings.galleryLocale, context.read<CollectionSource>().size(filterGridItem.filter)),
            ];
          case .albumItemName:
          case .rating:
          case .duration:
          case .random:
            throw UnimplementedError();
        }
      },
    );
  }
}
