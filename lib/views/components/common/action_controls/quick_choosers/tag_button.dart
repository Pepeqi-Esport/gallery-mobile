import 'package:gallery/app/models/filters/covered/tag.dart';
import 'package:gallery/app/models/filters/filters.dart';
import 'package:gallery/app/models/settings/settings.dart';
import 'package:gallery/app/models/source/collection_source.dart';
import 'package:gallery/app/helpers/view/view.dart';
import 'package:gallery/views/components/common/action_controls/quick_choosers/common/button.dart';
import 'package:gallery/views/components/common/action_controls/quick_choosers/filter_quick_chooser_mixin.dart';
import 'package:gallery/views/components/common/action_controls/quick_choosers/tag_chooser.dart';
import 'package:gallery/app/providers/media_query_data_provider.dart';
import 'package:gallery/views/pages/filter_grids/common/filter_nav_page.dart';
import 'package:model/model.dart';
import 'package:collection/collection.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class const TagButton({
  super.key,
  required super.blurred,
  super.onChooserValues,
  super.focusNode,
  required super.onPressed,
}) extends ChooserQuickButton<CollectionFilter> {
  this : super(allowMultipleSelection: true);

  @override
  State<TagButton> createState() => _TagButtonState();
}

class _TagButtonState extends ChooserQuickButtonState<TagButton, CollectionFilter> {
  EntryAction get action => EntryAction.editTags;

  @override
  Widget get icon => action.getIcon();

  @override
  String get tooltip => action.getText(context);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final source = context.read<CollectionSource?>();
      settings.removeObsoleteRecentTags(source);
    });
  }

  @override
  Widget buildChooser(Animation<double> animation, PopupMenuPosition chooserPosition) {
    final options = settings.recentTags;
    final takeCount = FilterQuickChooserMixin.maxTotalOptionCount - options.length;
    if (takeCount > 0) {
      final source = context.read<CollectionSource>();
      final filters = source.sortedTags.map(TagFilter.new).whereNot(options.contains).toSet();
      final allMapEntries = filters.map((filter) => FilterGridItem(filter, source.recentEntry(filter))).toList();
      allMapEntries.sort(FilterNavigationPage.compareFiltersByDate);
      options.addAll(allMapEntries.take(takeCount).map((v) => v.filter));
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
          child: TagQuickChooser(
            valuesNotifier: chooserValuesNotifier,
            options: options,
            blurred: widget.blurred,
            chooserPosition: chooserPosition,
            pointerGlobalPosition: pointerGlobalPosition,
            selectionModeNotifier: selectionModeNotifier,
          ),
        ),
      ),
    );
  }
}
