import 'package:gallery/app/models/settings/settings.dart';
import 'package:gallery/config/ref/bursts.dart';
import 'package:gallery/config/theme/colors.dart';
import 'package:gallery/config/theme/icons.dart';
import 'package:gallery/views/components/common/extensions/build_context.dart';
import 'package:gallery/views/pages/settings/common/tile_leading.dart';
import 'package:gallery/views/pages/settings/common/tiles/multi_selection.dart';
import 'package:gallery/views/pages/settings/common/tiles/sub_page.dart';
import 'package:gallery/views/pages/settings/settings_definition.dart';
import 'package:gallery/views/pages/settings/thumbnails/collection_actions_editor_page.dart';
import 'package:gallery/views/pages/settings/thumbnails/overlay_page.dart';
import 'package:model/model.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class ThumbnailsSection extends SettingsSection {
  @override
  String get key => 'thumbnails';

  @override
  Widget icon(BuildContext context) => SettingsTileLeading(
    icon: AIcons.thumbnails,
    color: context.select<GalleryColorsData, Color>((v) => v.thumbnails),
  );

  @override
  String title(BuildContext context) => context.l10n.settingsThumbnailSectionTitle;

  @override
  Future<List<SettingsTile>> tiles(BuildContext context) => Future.value([
    if (!settings.useTvLayout) SettingsTileCollectionQuickActions(),
    SettingsTileThumbnailOverlay(),
    SettingsTileBurstPatterns(),
  ]);
}

class SettingsTileCollectionQuickActions extends SettingsTile {
  @override
  List<String> get settingKeys => CollectionActionEditorPage.settingKeys;

  @override
  String title(BuildContext context) => context.l10n.settingsCollectionQuickActionsTile;

  @override
  Widget build(BuildContext context) => SettingsSubPageTile(
    title: title,
    routeName: CollectionActionEditorPage.routeName,
    builder: (context) => const CollectionActionEditorPage(),
  );
}

class SettingsTileThumbnailOverlay extends SettingsTile {
  @override
  List<String> get settingKeys => ThumbnailOverlayPage.settingKeys;

  @override
  String title(BuildContext context) => context.l10n.settingsThumbnailOverlayTile;

  @override
  Widget build(BuildContext context) => SettingsSubPageTile(
    title: title,
    routeName: ThumbnailOverlayPage.routeName,
    builder: (context) => const ThumbnailOverlayPage(),
  );
}

class SettingsTileBurstPatterns extends SettingsTile {
  @override
  List<String> get settingKeys => [SettingKeys.collectionBurstPatternsKey];

  @override
  String title(BuildContext context) => context.l10n.settingsCollectionBurstPatternsTile;

  @override
  Widget build(BuildContext context) => SettingsMultiSelectionListTile<String>(
    values: BurstPatterns.options,
    getName: (context, v) => BurstPatterns.getName(v),
    selector: (context, s) => s.collectionBurstPatterns,
    onSelection: (v) => settings.collectionBurstPatterns = v,
    tileTitle: title,
    noneSubtitle: context.l10n.settingsCollectionBurstPatternsNone,
    optionSubtitleBuilder: (value) => '${Unicode.FSI}${BurstPatterns.getExample(value)}${Unicode.PDI}',
  );
}
