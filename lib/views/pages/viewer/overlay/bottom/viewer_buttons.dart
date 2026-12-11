import 'dart:math';

import 'package:gallery/config/app_mode.dart';
import 'package:gallery/app/models/entry/entry.dart';
import 'package:gallery/app/models/entry/extensions/multipage.dart';
import 'package:gallery/app/models/settings/enums/accessibility_animations.dart';
import 'package:gallery/app/models/settings/settings.dart';
import 'package:gallery/app/models/source/collection_lens.dart';
import 'package:gallery/app/services/common/services.dart';
import 'package:gallery/config/theme/icons.dart';
import 'package:gallery/app/helpers/view/view.dart';
import 'package:gallery/views/components/common/action_controls/quick_choosers/move_button.dart';
import 'package:gallery/views/components/common/action_controls/quick_choosers/rate_button.dart';
import 'package:gallery/views/components/common/action_controls/quick_choosers/share_button.dart';
import 'package:gallery/views/components/common/action_controls/quick_choosers/tag_button.dart';
import 'package:gallery/views/components/common/action_controls/togglers/favourite.dart';
import 'package:gallery/views/components/common/action_controls/togglers/mute.dart';
import 'package:gallery/views/components/common/action_controls/togglers/play.dart';
import 'package:gallery/views/components/common/basic/font_size_icon_theme.dart';
import 'package:gallery/views/components/common/basic/popup/container.dart';
import 'package:gallery/views/components/common/basic/popup/expansion_panel.dart';
import 'package:gallery/views/components/common/basic/popup/menu_row.dart';
import 'package:gallery/views/components/common/extensions/build_context.dart';
import 'package:gallery/views/components/common/identity/buttons/captioned_button.dart';
import 'package:gallery/views/components/common/identity/buttons/overlay_button.dart';
import 'package:gallery/views/pages/settings/settings_search_page_route.dart';
import 'package:gallery/views/pages/viewer/action/entry_action_delegate.dart';
import 'package:gallery/views/pages/viewer/controls/notifications.dart';
import 'package:gallery/views/pages/viewer/overlay/bottom/bottom.dart';
import 'package:gallery/views/pages/viewer/video/conductor.dart';
import 'package:model/model.dart';
import 'package:utils/utils.dart';
import 'package:video/video.dart';
import 'package:collection/collection.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class const ViewerButtons({
  super.key,
  required final GalleryEntry mainEntry,
  required final GalleryEntry pageEntry,
  required final CollectionLens? collection,
  required final Animation<double> scale,
}) extends StatelessWidget {
  static const double outerPadding = 8;
  static const double innerPadding = 8;

  static double preferredHeight(BuildContext context) => _buttonSize(context) + ViewerButtonRowContent.padding;

  static double _buttonSize(BuildContext context) => OverlayButton.getSize(context);

  @override
  Widget build(BuildContext context) {
    final actionDelegate = EntryActionDelegate(mainEntry, pageEntry, collection);

    if (settings.useTvLayout) {
      return _TvButtonRowContent(
        actionDelegate: actionDelegate,
        scale: scale,
        mainEntry: mainEntry,
        pageEntry: pageEntry,
      );
    }

    final appMode = context.watch<ValueNotifier<AppMode>>().value;
    bool isVisible(EntryAction action) => actionDelegate.isVisible(
      appMode: appMode,
      action: action,
    );

    final trashed = mainEntry.trashed;
    return SafeArea(
      top: false,
      bottom: false,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final buttonWidth = _buttonSize(context);
          final availableCount = ((constraints.maxWidth - outerPadding * 2) / (buttonWidth + innerPadding)).floor();
          return Selector<Settings, bool>(
            selector: (context, s) => s.isRotationLocked,
            builder: (context, _, child) {
              final List<EntryAction> conditionalValue;
              if (trashed) {
                conditionalValue = EntryActions.trashed;
              } else {
                conditionalValue = settings.viewerQuickActions;
              }
              final quickActions = (conditionalValue).where(isVisible).where(actionDelegate.canApply).take(max(0, availableCount - 1)).toList();
              List<EntryAction> getMenuActions(List<EntryAction> categoryActions) {
                return categoryActions.where((action) => !quickActions.contains(action)).where(isVisible).toList();
              }

              return ViewerButtonRowContent(
                actionDelegate: actionDelegate,
                quickActions: quickActions,
                topLevelActions: getMenuActions(EntryActions.topLevel),
                exportActions: getMenuActions(EntryActions.export),
                videoActions: getMenuActions(EntryActions.video),
                scale: scale,
                mainEntry: mainEntry,
                pageEntry: pageEntry,
              );
            },
          );
        },
      ),
    );
  }
}

class const _TvButtonRowContent({
  required final EntryActionDelegate actionDelegate,
  required final Animation<double> scale,
  required final GalleryEntry mainEntry,
  required final GalleryEntry pageEntry,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final appMode = context.watch<ValueNotifier<AppMode>>().value;
    return Selector<VideoConductor, GalleryVideoController?>(
      selector: (context, vc) => vc.getController(pageEntry),
      builder: (context, videoController, child) {
        return Row(
          mainAxisAlignment: .center,
          crossAxisAlignment: .start,
          textDirection: ViewerBottomOverlay.actionsDirection,
          children:
              [
                    ...EntryActions.topLevel,
                    ...EntryActions.export,
                    ...EntryActions.videoPlayback,
                    ...EntryActions.video,
                  ]
                  .where(
                    (action) => actionDelegate.isVisible(
                      appMode: appMode,
                      action: action,
                    ),
                  )
                  .map((action) {
                    final enabled = actionDelegate.canApply(action);
                    return CaptionedButton(
                      scale: scale,
                      iconButtonBuilder: (context, focusNode) => _ViewerButtonRowContentState._buildButtonIcon(
                        context: context,
                        action: action,
                        mainEntry: mainEntry,
                        pageEntry: pageEntry,
                        videoController: videoController,
                        actionDelegate: actionDelegate,
                        focusNode: focusNode,
                      ),
                      captionText: _buildButtonCaption(
                        context: context,
                        action: action,
                        mainEntry: mainEntry,
                        pageEntry: pageEntry,
                        videoController: videoController,
                        enabled: enabled,
                      ),
                      onPressed: enabled ? () => actionDelegate.onActionSelected(context, action) : null,
                    );
                  })
                  .toList(),
        );
      },
    );
  }

  static Widget _buildButtonCaption({
    required BuildContext context,
    required EntryAction action,
    required GalleryEntry mainEntry,
    required GalleryEntry pageEntry,
    required GalleryVideoController? videoController,
    required bool enabled,
  }) {
    switch (action) {
      case .toggleFavourite:
        final GalleryEntry favouriteTargetEntry;
        if (mainEntry.isStack) {
          favouriteTargetEntry = pageEntry;
        } else {
          favouriteTargetEntry = mainEntry;
        }
        return FavouriteTogglerCaption(
          entries: {favouriteTargetEntry},
          enabled: enabled,
        );
      case .videoToggleMute:
        return MuteTogglerCaption(
          controller: videoController,
          enabled: enabled,
        );
      case .videoTogglePlay:
        return PlayTogglerCaption(
          controller: videoController,
          enabled: enabled,
        );
      default:
        return CaptionedButtonText(
          text: action.getText(context),
          enabled: enabled,
        );
    }
  }
}

class const ViewerButtonRowContent({
  super.key,
  required final EntryActionDelegate actionDelegate,
  required final List<EntryAction> quickActions,
  required final List<EntryAction> topLevelActions,
  required final List<EntryAction> exportActions,
  required final List<EntryAction> videoActions,
  required final Animation<double> scale,
  required final GalleryEntry mainEntry,
  required final GalleryEntry pageEntry,
}) extends StatefulWidget {
  static const double padding = 8;

  @override
  State<ViewerButtonRowContent> createState() => _ViewerButtonRowContentState();
}

class _ViewerButtonRowContentState extends State<ViewerButtonRowContent> {
  final ValueNotifier<String?> _popupExpandedNotifier = ValueNotifier(null);

  EntryActionDelegate get actionDelegate => widget.actionDelegate;

  GalleryEntry get mainEntry => widget.mainEntry;

  GalleryEntry get pageEntry => widget.pageEntry;

  GalleryEntry get favouriteTargetEntry {
    if (mainEntry.isStack) {
      return pageEntry;
    } else {
      return mainEntry;
    }
  }

  static const double padding = ViewerButtonRowContent.padding;

  @override
  void dispose() {
    _popupExpandedNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appMode = context.watch<ValueNotifier<AppMode>>().value;
    bool isVisible(EntryAction action) => actionDelegate.isVisible(
      appMode: appMode,
      action: action,
    );
    final showOrientationActions = EntryActions.orientationActions.any(isVisible);
    final topLevelActions = widget.topLevelActions;
    final exportActions = widget.exportActions;
    final videoActions = widget.videoActions;

    final hasOverflowMenu = showOrientationActions || topLevelActions.isNotEmpty || exportActions.isNotEmpty || videoActions.isNotEmpty;
    final animations = context.select<Settings, AccessibilityAnimations>((v) => v.accessibilityAnimations);
    return Selector<VideoConductor, GalleryVideoController?>(
      selector: (context, vc) => vc.getController(pageEntry),
      builder: (context, videoController, child) {
        return Padding(
          padding: const EdgeInsets.only(left: padding / 2, right: padding / 2, bottom: padding),
          child: Row(
            textDirection: ViewerBottomOverlay.actionsDirection,
            children: [
              const Spacer(),
              ...widget.quickActions.map((action) => _buildOverlayButton(context, action, videoController)),
              if (hasOverflowMenu)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: padding / 2),
                  child: OverlayButton(
                    scale: widget.scale,
                    child: FontSizeIconTheme(
                      child: PopupMenuButton<EntryAction>(
                        key: const Key('entry-menu-button'),
                        itemBuilder: (context) {
                          final exportInternalActions = exportActions.whereNot(EntryActions.exportExternal.contains).toList();
                          final exportExternalActions = exportActions.where(EntryActions.exportExternal.contains).toList();
                          return [
                            if (showOrientationActions) _buildRotateAndFlipMenuItems(context),
                            ...topLevelActions.map((action) => _buildPopupMenuItem(context, action, videoController)),
                            if (exportActions.isNotEmpty)
                              PopupMenuExpansionPanel<EntryAction>(
                                enabled: !availability.isLocked,
                                value: 'export',
                                expandedNotifier: _popupExpandedNotifier,
                                icon: AIcons.export,
                                title: context.l10n.entryActionExport,
                                items: [
                                  ...exportInternalActions.map((action) => _buildPopupMenuItem(context, action, videoController)),
                                  if (exportInternalActions.isNotEmpty && exportExternalActions.isNotEmpty) const PopupMenuDivider(height: 0),
                                  ...exportExternalActions.map((action) => _buildPopupMenuItem(context, action, videoController)),
                                ],
                              ),
                            if (videoActions.isNotEmpty)
                              PopupMenuExpansionPanel<EntryAction>(
                                value: 'video',
                                expandedNotifier: _popupExpandedNotifier,
                                icon: AIcons.video,
                                title: context.l10n.settingsVideoSectionTitle,
                                items: [
                                  ...videoActions.map((action) => _buildPopupMenuItem(context, action, videoController)),
                                ],
                              ),
                            if (isVisible(EntryAction.debug)) ...[
                              const PopupMenuDivider(),
                              _buildPopupMenuItem(context, EntryAction.debug, videoController),
                            ],
                          ];
                        },
                        onOpened: () => PopupMenuOpenedNotification().dispatch(context),
                        onSelected: (action) async {
                          _popupExpandedNotifier.value = null;
                          // wait for the popup menu to hide before proceeding with the action
                          await Future.pause(animations.popUpAnimationDelay * timeDilation);
                          actionDelegate.onActionSelected(context, action);
                        },
                        onCanceled: () {
                          _popupExpandedNotifier.value = null;
                        },
                        iconSize: IconTheme.of(context).size,
                        popUpAnimationStyle: animations.popUpAnimationStyle,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildOverlayButton(BuildContext context, EntryAction action, GalleryVideoController? videoController) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: padding / 2),
      child: OverlayButton(
        scale: widget.scale,
        child: _buildButtonIcon(
          context: context,
          action: action,
          mainEntry: mainEntry,
          pageEntry: pageEntry,
          videoController: videoController,
          actionDelegate: actionDelegate,
        ),
      ),
    );
  }

  PopupMenuItem<EntryAction> _buildPopupMenuItem(BuildContext context, EntryAction action, GalleryVideoController? videoController) {
    var enabled = actionDelegate.canApply(action);
    switch (action) {
      case .videoCaptureFrame:
        enabled &= videoController?.canCaptureFrameNotifier.value ?? false;
      case .videoToggleMute:
        enabled &= videoController?.canMuteNotifier.value ?? false;
      case .videoSelectTracks:
        enabled &= videoController?.canSelectTrackNotifier.value ?? false;
      case .videoSetSpeed:
        enabled &= videoController?.canSetSpeedNotifier.value ?? false;
      default:
        break;
    }

    Widget? child;
    switch (action) {
      case .toggleFavourite:
        child = FavouriteToggler(
          entries: {favouriteTargetEntry},
          isMenuItem: true,
        );
      case .videoToggleMute:
        child = MuteToggler(
          controller: videoController,
          isMenuItem: true,
        );
      case .videoTogglePlay:
        child = PlayToggler(
          controller: videoController,
          isMenuItem: true,
        );
      default:
        child = MenuRow(text: action.getText(context), icon: action.getIcon());
    }
    return PopupMenuItem(
      value: action,
      enabled: enabled,
      child: child,
    );
  }

  PopupMenuEntry<EntryAction> _buildRotateAndFlipMenuItems(BuildContext context) {
    Widget buildDivider() => const SizedBox(
      height: 16,
      child: VerticalDivider(
        width: 1,
        thickness: 1,
      ),
    );

    Widget buildItem(EntryAction action) => Expanded(
      child: Material(
        color: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(8)),
        ),
        clipBehavior: Clip.antiAlias,
        child: PopupMenuItem(
          value: action,
          enabled: actionDelegate.canApply(action),
          child: Tooltip(
            message: action.getText(context),
            child: Center(child: action.getIcon()),
          ),
        ),
      ),
    );

    return PopupMenuItemContainer(
      child: Row(
        children: [
          buildDivider(),
          buildItem(EntryAction.rotateCCW),
          buildDivider(),
          buildItem(EntryAction.rotateCW),
          buildDivider(),
          buildItem(EntryAction.flip),
          buildDivider(),
        ],
      ),
    );
  }

  static Widget _buildButtonIcon({
    required BuildContext context,
    required EntryAction action,
    required GalleryEntry mainEntry,
    required GalleryEntry pageEntry,
    required GalleryVideoController? videoController,
    required EntryActionDelegate actionDelegate,
    FocusNode? focusNode,
  }) {
    void onPressed() => actionDelegate.onActionSelected(context, action);

    Widget _buildFromListenable(ValueListenable<bool>? enabledNotifier) {
      return NullableValueListenableBuilder<bool>(
        valueListenable: enabledNotifier,
        builder: (context, value, child) {
          final canDo = value ?? false;
          return IconButton(
            icon: child!,
            onPressed: canDo ? onPressed : null,
            focusNode: focusNode,
            tooltip: action.getText(context),
          );
        },
        child: action.getIcon(),
      );
    }

    final blurred = settings.enableBlurEffect;
    switch (action) {
      case .copy:
        return MoveButton(
          copy: true,
          blurred: blurred,
          onChooserValues: (v) => actionDelegate.quickMove(context, v.first, copy: true),
          onPressed: onPressed,
        );
      case .move:
        return MoveButton(
          copy: false,
          blurred: blurred,
          onChooserValues: (v) => actionDelegate.quickMove(context, v.first, copy: false),
          onPressed: onPressed,
        );
      case .share:
        return ShareButton(
          blurred: blurred,
          entries: {mainEntry},
          onChooserValues: (v) => actionDelegate.quickShare(context, v.first),
          focusNode: focusNode,
          onPressed: onPressed,
        );
      case .toggleFavourite:
        final GalleryEntry favouriteTargetEntry;
        if (mainEntry.isStack) {
          favouriteTargetEntry = pageEntry;
        } else {
          favouriteTargetEntry = mainEntry;
        }
        return FavouriteToggler(
          entries: {favouriteTargetEntry},
          focusNode: focusNode,
          onPressed: onPressed,
        );
      case .videoToggleMute:
        return MuteToggler(
          controller: videoController,
          focusNode: focusNode,
          onPressed: onPressed,
        );
      case .videoTogglePlay:
        return PlayToggler(
          controller: videoController,
          focusNode: focusNode,
          onPressed: onPressed,
        );
      case .videoCaptureFrame:
        return _buildFromListenable(videoController?.canCaptureFrameNotifier);
      case .videoSelectTracks:
        return _buildFromListenable(videoController?.canSelectTrackNotifier);
      case .videoSetSpeed:
        return _buildFromListenable(videoController?.canSetSpeedNotifier);
      case .editRating:
        return RateButton(
          blurred: blurred,
          onChooserValues: (v) => actionDelegate.quickRate(context, v.first),
          focusNode: focusNode,
          onPressed: onPressed,
        );
      case .editTags:
        return TagButton(
          blurred: blurred,
          onChooserValues: (v) => actionDelegate.quickTag(context, v),
          focusNode: focusNode,
          onPressed: onPressed,
        );
      case .settings:
        return IconButton(
          icon: action.getIcon(),
          onPressed: onPressed,
          onLongPress: () => _goToSettingsSearch(context),
          focusNode: focusNode,
          tooltip: action.getText(context),
        );
      default:
        return IconButton(
          icon: action.getIcon(),
          onPressed: onPressed,
          focusNode: focusNode,
          tooltip: action.getText(context),
        );
    }
  }

  static void _goToSettingsSearch(BuildContext context) {
    Navigator.maybeOf(context)?.push(
      SettingsSearchPageRoute(
        context: context,
        background: Theme.of(context).scaffoldBackgroundColor,
      ),
    );
  }
}
