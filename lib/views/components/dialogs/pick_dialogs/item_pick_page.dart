import 'package:gallery/config/app_mode.dart';
import 'package:gallery/app/models/entry/entry.dart';
import 'package:gallery/app/models/filters/query.dart';
import 'package:gallery/app/models/settings/settings.dart';
import 'package:gallery/app/models/source/collection_lens.dart';
import 'package:gallery/views/pages/collection/collection_grid.dart';
import 'package:gallery/views/pages/collection/collection_page.dart';
import 'package:gallery/views/components/common/basic/insets.dart';
import 'package:gallery/views/components/common/basic/scaffold.dart';
import 'package:gallery/views/components/common/extensions/build_context.dart';
import 'package:gallery/app/providers/query_provider.dart';
import 'package:gallery/app/providers/selection_provider.dart';
import 'package:collection/collection.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class ItemPickPage extends StatefulWidget {
  static const routeName = '/item_pick';

  final CollectionLens collection;
  final bool canRemoveFilters;

  const new({
    super.key,
    required this.collection,
    required this.canRemoveFilters,
  });

  @override
  State<ItemPickPage> createState() => _ItemPickPageState();
}

class _ItemPickPageState extends State<ItemPickPage> {
  final ValueNotifier<AppMode> _appModeNotifier = ValueNotifier(.initialization);

  @override
  void dispose() {
    _appModeNotifier.dispose();
    // provided collection should be a new instance specifically created
    // for the `ItemPickPage` widget, so it can be safely disposed here
    widget.collection.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final collection = widget.collection;
    final liveFilter = collection.filters.firstWhereOrNull((v) => v is QueryFilter && v.live) as QueryFilter?;
    final AppMode conditionalValue;
    if (widget.canRemoveFilters) {
      conditionalValue = .pickUnfilteredMediaInternal;
    } else {
      conditionalValue = .pickFilteredMediaInternal;
    }
    _appModeNotifier.value = conditionalValue;
    return ListenableProvider<ValueNotifier<AppMode>>.value(
      value: _appModeNotifier,
      child: GalleryScaffold(
        body: SelectionProvider<GalleryEntry>(
          toSelectableItems: (entry) => entry.toSelectableItems(),
          child: QueryProvider(
            startEnabled: settings.getShowTitleQuery(context.currentRouteName!),
            initialQuery: liveFilter?.query,
            child: GestureAreaProtectorStack(
              child: SafeArea(
                top: false,
                bottom: false,
                child: ChangeNotifierProvider<CollectionLens>.value(
                  value: collection,
                  child: const CollectionGrid(
                    settingsRouteKey: CollectionPage.routeName,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
