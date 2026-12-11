import 'package:gallery/app/models/filters/covered/stored_album.dart';
import 'package:gallery/app/models/filters/filters.dart';
import 'package:gallery/app/models/settings/settings.dart';
import 'package:gallery/app/models/source/collection_source.dart';
import 'package:gallery/app/helpers/view/view.dart';
import 'package:gallery/views/components/common/action_controls/quick_choosers/album_chooser.dart';
import 'package:gallery/views/components/common/action_controls/quick_choosers/common/button.dart';
import 'package:gallery/views/components/common/action_controls/quick_choosers/filter_quick_chooser_mixin.dart';
import 'package:gallery/app/providers/media_query_data_provider.dart';
import 'package:gallery/views/pages/filter_grids/common/filter_nav_page.dart';
import 'package:model/model.dart';
import 'package:collection/collection.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class const MoveButton({
  super.key,
  required final bool copy,
  required super.blurred,
  super.onChooserValues,
  required super.onPressed,
}) extends ChooserQuickButton<String> {
  @override
  State<MoveButton> createState() => _MoveButtonState();
}

class _MoveButtonState extends ChooserQuickButtonState<MoveButton, String> {
  EntryAction get action {
    if (widget.copy) {
      return EntryAction.copy;
    } else {
      return EntryAction.move;
    }
  }

  @override
  Widget get icon => action.getIcon();

  @override
  String get tooltip => action.getText(context);

  @override
  Widget buildChooser(Animation<double> animation, PopupMenuPosition chooserPosition) {
    final source = context.read<CollectionSource>();
    final rawAlbums = source.rawAlbums;
    final options = settings.recentDestinationAlbums.where(rawAlbums.contains).toList();
    final takeCount = FilterQuickChooserMixin.maxTotalOptionCount - options.length;
    if (takeCount > 0) {
      final filters = rawAlbums.whereNot(options.contains).map((album) => StoredAlbumFilter(album, null)).toSet();
      final allMapEntries = filters.map((filter) => FilterGridItem(filter, source.recentEntry(filter))).toList();
      allMapEntries.sort(FilterNavigationPage.compareFiltersByDate);
      options.addAll(allMapEntries.take(takeCount).map((v) => v.filter.album));
    }

    final Alignment alignmentValue;
    if (chooserPosition == PopupMenuPosition.over) {
      alignmentValue = Alignment.bottomCenter;
    } else {
      alignmentValue = Alignment.topCenter;
    }
    return MediaQueryDataProvider(
      child: FadeTransition(
        opacity: animation,
        child: ScaleTransition(
          scale: animation,
          alignment: alignmentValue,
          child: AlbumQuickChooser(
            valuesNotifier: chooserValuesNotifier,
            options: options,
            blurred: widget.blurred,
            chooserPosition: chooserPosition,
            pointerGlobalPosition: pointerGlobalPosition,
          ),
        ),
      ),
    );
  }
}
