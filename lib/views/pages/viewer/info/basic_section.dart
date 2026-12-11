import 'package:gallery/config/app_mode.dart';
import 'package:gallery/app/providers/image/app_icon_image_provider.dart';
import 'package:gallery/app/utils/locale/app_locale.dart';
import 'package:gallery/app/utils/locale/calendar/calendar_utils.dart';
import 'package:gallery/app/models/app_inventory.dart';
import 'package:gallery/app/models/dynamic_albums.dart';
import 'package:gallery/app/models/entry/entry.dart';
import 'package:gallery/app/models/entry/extensions/favourites.dart';
import 'package:gallery/app/models/entry/extensions/multipage.dart';
import 'package:gallery/app/models/entry/extensions/props.dart';
import 'package:gallery/app/models/favourites.dart';
import 'package:gallery/app/models/filters/covered/stored_album.dart';
import 'package:gallery/app/models/filters/covered/tag.dart';
import 'package:gallery/app/models/filters/date.dart';
import 'package:gallery/app/models/filters/favourite.dart';
import 'package:gallery/app/models/filters/mime.dart';
import 'package:gallery/app/models/filters/rating.dart';
import 'package:gallery/app/models/filters/type.dart';
import 'package:gallery/app/models/filters/weekday.dart';
import 'package:gallery/app/models/settings/settings.dart';
import 'package:gallery/app/models/source/collection_lens.dart';
import 'package:gallery/config/ref/mime_types.dart';
import 'package:gallery/app/services/common/services.dart';
import 'package:gallery/config/theme/colors.dart';
import 'package:gallery/config/theme/format.dart';
import 'package:gallery/config/theme/text.dart';
import 'package:gallery/app/utils/file_utils.dart';
import 'package:gallery/app/helpers/view/view.dart';
import 'package:gallery/views/components/common/action_controls/quick_choosers/rate_button.dart';
import 'package:gallery/views/components/common/action_controls/quick_choosers/tag_button.dart';
import 'package:gallery/views/components/common/extensions/build_context.dart';
import 'package:gallery/views/components/common/identity/filter_chip.dart';
import 'package:gallery/views/pages/viewer/action/entry_info_action_delegate.dart';
import 'package:gallery/views/pages/viewer/info/common.dart';
import 'package:model/model.dart';
import 'package:collection/collection.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class const BasicSection({
  super.key,
  required final GalleryEntry entry,
  final CollectionLens? collection,
  required final EntryInfoActionDelegate actionDelegate,
  required final ValueNotifier<bool> isScrollingNotifier,
  required final ValueNotifier<EntryAction?> isEditingMetadataNotifier,
  required final AFilterCallback onFilterSelection,
}) extends StatefulWidget {
  @override
  State<BasicSection> createState() => _BasicSectionState();
}

class _BasicSectionState extends State<BasicSection> with AutomaticKeepAliveClientMixin {
  final FocusNode _chipFocusNode = FocusNode();

  CollectionLens? get collection => widget.collection;

  EntryInfoActionDelegate get actionDelegate => widget.actionDelegate;

  @override
  void initState() {
    super.initState();
    _registerWidget(widget);
    _onScrollingChanged();
  }

  @override
  void didUpdateWidget(covariant BasicSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    _unregisterWidget(oldWidget);
    _registerWidget(widget);
  }

  @override
  void dispose() {
    _unregisterWidget(widget);
    _chipFocusNode.dispose();
    super.dispose();
  }

  void _registerWidget(BasicSection widget) {
    widget.entry.metadataChangeNotifier.addListener(_onMetadataChanged);
    widget.isScrollingNotifier.addListener(_onScrollingChanged);
  }

  void _unregisterWidget(BasicSection widget) {
    widget.entry.metadataChangeNotifier.removeListener(_onMetadataChanged);
    widget.isScrollingNotifier.removeListener(_onScrollingChanged);
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Column(
      crossAxisAlignment: .start,
      children: [
        _BasicInfo(entry: widget.entry),
        Focus(
          focusNode: _chipFocusNode,
          skipTraversal: true,
          canRequestFocus: false,
          child: _buildChips(context),
        ),
        _buildEditButtons(context),
      ],
    );
  }

  Widget _buildChips(BuildContext context) {
    final locale = settings.galleryLocale;
    final calendar = locale.calendar;
    final calOps = calendar.ops;

    final entry = widget.entry;
    final dateTime = entry.bestDate;
    final album = entry.directory;
    final tags = entry.tags.toList()..sort(compareAsciiUpperCaseNatural);

    final filters = {
      if (entry.mimeType != MimeTypes.any) MimeFilter(entry.mimeType),
      if (entry.isAnimated) TypeFilter.animated,
      if (entry.isGeotiff) TypeFilter.geotiff,
      if (entry.isHdr) TypeFilter.hdr,
      if (entry.isMotionPhoto) TypeFilter.motionPhoto,
      if (entry.isRaw) TypeFilter.raw,
      if (entry.isImage && entry.is360) TypeFilter.panorama,
      if (entry.isPureVideo && entry.is360) TypeFilter.sphericalVideo,
      if (entry.isPureVideo && !entry.is360) MimeFilter.video,
      if (entry.isSlowMotion) TypeFilter.slowMotion,
      if (dateTime != null) ...[DateFilter(calendar, DateLevel.ymd, calOps.dateOnly(dateTime)), WeekDayFilter(dateTime.weekday)],
      if (album != null) StoredAlbumFilter(album, collection?.source.getStoredAlbumDisplayName(context, album)),
      ...dynamicAlbums.all.where((v) => v.test(entry)).toSet(),
      if (entry.rating != 0) RatingFilter(entry.rating),
      ...tags.map(TagFilter.new),
    };
    return ListenableBuilder(
      listenable: favourites,
      builder: (context, child) {
        final effectiveFilters = [
          ...filters,
          if (entry.isFavourite) FavouriteFilter.instance,
        ]..sort();

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: GalleryFilterChip.outlineWidth / 2) + const EdgeInsets.only(top: 8),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: effectiveFilters
                .map(
                  (filter) => GalleryFilterChip(
                    filter: filter,
                    onTap: widget.onFilterSelection,
                  ),
                )
                .toList(),
          ),
        );
      },
    );
  }

  Widget _buildEditButtons(BuildContext context) {
    final appMode = context.watch<ValueNotifier<AppMode>>().value;
    final entry = widget.entry;
    final children =
        [
              EntryAction.editRating,
              EntryAction.editTags,
            ]
            .where(
              (v) => actionDelegate.isVisible(
                appMode: appMode,
                targetEntry: entry,
                action: v,
              ),
            )
            .where((v) => actionDelegate.canApply(entry, v))
            .map((v) => _buildEditMetadataButton(context, v))
            .toList();

    if (children.isEmpty) {
      return const SizedBox();
    } else {
      return TooltipTheme(data: TooltipTheme.of(context).copyWith(preferBelow: false), child: Padding(padding: const EdgeInsets.symmetric(horizontal: GalleryFilterChip.outlineWidth / 2) + const EdgeInsets.only(top: 8), child: Wrap(spacing: 8, runSpacing: 8, children: children)));
    }
  }

  Widget _buildEditMetadataButton(BuildContext context, EntryAction action) {
    final entry = widget.entry;
    return ValueListenableBuilder<EntryAction?>(
      valueListenable: widget.isEditingMetadataNotifier,
      builder: (context, editingAction, child) {
        final isEditing = editingAction != null;
        final onPressed = isEditing ? null : () => actionDelegate.onActionSelected(context, entry, collection, action);
        Widget button;
        switch (action) {
          case .editRating:
            button = RateButton(
              blurred: false,
              onChooserValues: (v) => actionDelegate.quickRate(context, entry, v.first),
              onPressed: onPressed,
            );
          case .editTags:
            button = TagButton(
              blurred: false,
              onChooserValues: (v) => actionDelegate.quickTag(context, entry, v),
              onPressed: onPressed,
            );
          default:
            button = IconButton(
              icon: action.getIcon(),
              onPressed: onPressed,
              tooltip: action.getText(context),
            );
        }
        final Color colorValue;
        if (isEditing) {
          colorValue = Theme.of(context).disabledColor;
        } else {
          colorValue = context.select<GalleryColorsData, Color>((v) => v.neutral);
        }
        return Stack(
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                border: Border.fromBorderSide(
                  BorderSide(
                    color: colorValue,
                    width: GalleryFilterChip.outlineWidth,
                  ),
                ),
                borderRadius: const BorderRadius.all(Radius.circular(GalleryFilterChip.defaultRadius)),
              ),
              child: button,
            ),
            Positioned.fill(
              child: Visibility(
                visible: editingAction == action,
                child: const Padding(
                  padding: EdgeInsets.all(1.0),
                  child: CircularProgressIndicator(
                    strokeWidth: GalleryFilterChip.outlineWidth,
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  void _onMetadataChanged() => setState(() {});

  void _onScrollingChanged() {
    if (!widget.isScrollingNotifier.value) {
      if (settings.useTvLayout) {
        // using `autofocus` while scrolling seems to fail for widget built offscreen
        // so we give focus to this page when the screen is no longer scrolling
        _chipFocusNode.children.firstOrNull?.requestFocus();
      }
    }
  }

  @override
  bool get wantKeepAlive => true;
}

class const _BasicInfo({
  required final GalleryEntry entry,
}) extends StatefulWidget {
  @override
  State<_BasicInfo> createState() => _BasicInfoState();
}

class _BasicInfoState extends State<_BasicInfo> {
  Future<String?> _ownerPackageLoader = SynchronousFuture(null);
  Future<void> _appNameLoader = SynchronousFuture(null);

  GalleryEntry get entry => widget.entry;

  static const ownerPackageNamePropKey = 'owner_package_name';
  static const iconSize = 20.0;

  @override
  void initState() {
    super.initState();
    if (!entry.trashed && entry.isMediaStoreMediaContent) {
      _ownerPackageLoader = metadataFetchService.hasContentResolverProp(ownerPackageNamePropKey).then((exists) {
        if (exists) {
          return metadataFetchService.getContentResolverProp(entry, ownerPackageNamePropKey);
        } else {
          return SynchronousFuture(null);
        }
      });
      final isViewerMode = context.read<ValueNotifier<AppMode>>().value == .view;
      if (isViewerMode && settings.isInstalledAppAccessAllowed) {
        _appNameLoader = appInventory.initAppNames();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final infoUnknown = l10n.viewerInfoUnknown;
    final locale = settings.galleryLocale;
    final use24hour = MediaQuery.alwaysUse24HourFormatOf(context);

    // TODO TLAD line break on all characters for the following fields when this is fixed: https://github.com/flutter/flutter/issues/61081
    // inserting ZWSP (\u200B) between characters does help, but it messes with width and height computation (another Flutter issue)
    final title = entry.bestTitle ?? infoUnknown;
    final date = entry.bestDate;
    final String dateText;
    if (date != null) {
      dateText = formatDateTime(date, locale, use24hour);
    } else {
      dateText = infoUnknown;
    }
    final showResolution = !entry.isSvg && entry.isSized;
    final String sizeText;
    if (entry.sizeBytes != null) {
      sizeText = formatFileSize(locale, entry.sizeBytes!);
    } else {
      sizeText = infoUnknown;
    }
    final path = entry.path;

    return FutureBuilder<String?>(
      future: _ownerPackageLoader,
      builder: (context, snapshot) {
        final ownerPackage = snapshot.data;
        return FutureBuilder<void>(
          future: _appNameLoader,
          builder: (context, snapshot) {
            return InfoRowGroup(
              info: {
                l10n.viewerInfoLabelTitle: title,
                l10n.viewerInfoLabelDate: dateText,
                if (entry.isVideo) ..._buildVideoRows(context),
                if (showResolution) l10n.viewerInfoLabelResolution: context.applyDirectionality(getRasterResolutionText(locale)),
                l10n.viewerInfoLabelSize: context.applyDirectionality(sizeText),
                if (!entry.trashed) l10n.viewerInfoLabelUri: entry.uri,
                l10n.viewerInfoLabelPath: ?path,
                l10n.viewerInfoLabelOwner: ?ownerPackage,
              },
              spanBuilders: {
                l10n.viewerInfoLabelTitle: _pathHandler(),
                l10n.viewerInfoLabelPath: _pathHandler(),
                l10n.viewerInfoLabelOwner: _ownerHandler(ownerPackage),
              },
            );
          },
        );
      },
    );
  }

  Map<String, String> _buildVideoRows(BuildContext context) {
    return {
      context.l10n.viewerInfoLabelDuration: entry.durationText,
    };
  }

  InfoValueSpanBuilder _pathHandler() {
    return (context, key, value) => AText.buildInvisibleCodeAwareTextSpans(
      context: context,
      text: value,
      style: InfoRowGroup.valueStyle,
    );
  }

  InfoValueSpanBuilder _ownerHandler(String? ownerPackage) {
    if (ownerPackage == null) return (context, key, value) => [];

    final appName = appInventory.getCurrentAppName(ownerPackage) ?? ownerPackage;
    return (context, key, value) => [
      WidgetSpan(
        alignment: .middle,
        child: Padding(
          padding: const EdgeInsetsDirectional.only(start: 2, end: 4),
          child: ConstrainedBox(
            // use constraints instead of sizing `Image`,
            // so that it can collapse when handling an empty image
            constraints: const BoxConstraints(
              maxWidth: iconSize,
              maxHeight: iconSize,
            ),
            child: Image(
              image: AppIconImage(
                packageName: ownerPackage,
                size: iconSize,
              ),
            ),
          ),
        ),
      ),
      TextSpan(
        text: appName,
        style: InfoRowGroup.valueStyle,
      ),
    ];
  }

  String getRasterResolutionText(GalleryLocale locale) {
    var s = entry.getResolutionText(locale);

    // guess whether this is a photo, according to file type
    final isPhoto =
        [
          ...MimeTypes.heicTypes,
          MimeTypes.jpeg,
          MimeTypes.tiff,
        ].contains(entry.mimeType) ||
        entry.isRaw;
    if (isPhoto) {
      final megaPixels = (entry.width * entry.height / 1000000).round();
      if (megaPixels > 0) {
        s += '${AText.separator}${locale.numberFormat('0').format(megaPixels)} MP';
      }
    }

    return s;
  }
}
