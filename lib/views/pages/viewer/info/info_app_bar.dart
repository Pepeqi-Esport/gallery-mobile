import 'dart:collection';

import 'package:gallery/config/app_mode.dart';
import 'package:gallery/app/models/entry/entry.dart';
import 'package:gallery/app/models/entry/extensions/props.dart';
import 'package:gallery/app/models/selection.dart';
import 'package:gallery/app/models/settings/enums/accessibility_animations.dart';
import 'package:gallery/app/models/settings/settings.dart';
import 'package:gallery/app/models/source/collection_lens.dart';
import 'package:gallery/config/theme/icons.dart';
import 'package:gallery/config/theme/themes.dart';
import 'package:gallery/app/helpers/view/view.dart';
import 'package:gallery/views/components/common/bars/app_bar_title.dart';
import 'package:gallery/views/components/common/bars/sliver_app_bar_title.dart';
import 'package:gallery/views/components/common/basic/font_size_icon_theme.dart';
import 'package:gallery/views/components/common/basic/popup/menu_row.dart';
import 'package:gallery/views/components/common/extensions/build_context.dart';
import 'package:gallery/views/components/common/search/route.dart';
import 'package:gallery/views/pages/viewer/action/entry_info_action_delegate.dart';
import 'package:gallery/views/pages/viewer/info/info_search_delegate.dart';
import 'package:gallery/views/pages/viewer/info/metadata/model/metadata_dir.dart';
import 'package:model/model.dart';
import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class const InfoAppBar({
  super.key,
  required final GalleryEntry entry,
  required final CollectionLens? collection,
  required final EntryInfoActionDelegate actionDelegate,
  required final ValueNotifier<SplayTreeMap<String, MetadataDirectory>> metadataNotifier,
  required final VoidCallback onBackPressed,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final appMode = context.watch<ValueNotifier<AppMode>>().value;
    bool isVisible(EntryAction action) => actionDelegate.isVisible(
      appMode: appMode,
      targetEntry: entry,
      action: action,
    );
    final commonActions = EntryActions.commonMetadataActions.where(isVisible);
    final formatSpecificActions = EntryActions.formatSpecificMetadataActions.where(isVisible);
    final useTvLayout = settings.useTvLayout;
    final animations = context.select<Settings, AccessibilityAnimations>((v) => v.accessibilityAnimations);
    final FontSizeIconTheme? leadingValue;
    if (useTvLayout) {
      leadingValue = null;
    } else {
      leadingValue = FontSizeIconTheme(child: IconButton(key: const Key('back-button'), icon: const Icon(AIcons.goUp), onPressed: onBackPressed, tooltip: context.l10n.viewerInfoBackToViewerTooltip));
    }
    final List<Widget> actionsValue;
    if (useTvLayout) {
      actionsValue = [];
    } else {
      actionsValue = [IconButton(icon: const Icon(AIcons.search), onPressed: () => _goToSearch(context), tooltip: MaterialLocalizations.of(context).searchFieldLabel), if (entry.canEdit) PopupMenuButton<EntryAction>(itemBuilder: (context) => [...commonActions.map((action) => _toMenuItem(context, action, enabled: actionDelegate.canApply(entry, action))), if (formatSpecificActions.isNotEmpty) ...[const PopupMenuDivider(), ...formatSpecificActions.map((action) => _toMenuItem(context, action, enabled: actionDelegate.canApply(entry, action)))], if (isVisible(EntryAction.debug)) ...[const PopupMenuDivider(), _toMenuItem(context, EntryAction.debug, enabled: true)]], onSelected: (action) async {await Future.pause(animations.popUpAnimationDelay * timeDilation); await actionDelegate.onActionSelected(context, entry, collection, action);}, popUpAnimationStyle: animations.popUpAnimationStyle)].map((v) => FontSizeIconTheme(child: v)).toList();
    }
    return SliverAppBar(
      leading: leadingValue,
      automaticallyImplyLeading: false,
      title: SliverAppBarTitleWrapper(
        child: InteractiveAppBarTitle(
          onTap: () => _goToSearch(context),
          child: Text(context.l10n.viewerInfoPageTitle),
        ),
      ),
      actions: actionsValue,
      floating: true,
      // as of Flutter v3.44.4, `SliverAppBar` does not automatically pick up `systemOverlayStyle` from `AppBar` theme
      systemOverlayStyle: Theme.of(context).appBarTheme.systemOverlayStyle,
    );
  }

  PopupMenuItem<EntryAction> _toMenuItem(BuildContext context, EntryAction action, {required bool enabled}) {
    return PopupMenuItem(
      value: action,
      enabled: enabled,
      child: MenuRow(text: action.getText(context), icon: action.getIcon()),
    );
  }

  void _goToSearch(BuildContext context) {
    final isSelecting = context.read<Selection<GalleryEntry>?>()?.isSelecting ?? false;
    Navigator.maybeOf(context)?.push(
      SearchPageRoute(
        delegate: InfoSearchDelegate(
          searchFieldLabel: context.l10n.viewerInfoSearchFieldLabel,
          searchFieldStyle: Themes.searchFieldStyle(context),
          entry: entry,
          metadataNotifier: metadataNotifier,
          isSelecting: isSelecting,
        ),
        background: Theme.of(context).scaffoldBackgroundColor,
      ),
    );
  }
}
