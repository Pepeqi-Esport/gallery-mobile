import 'dart:math';

import 'package:gallery/app/models/app_inventory.dart';
import 'package:gallery/app/models/covers.dart';
import 'package:gallery/app/models/entry/entry.dart';
import 'package:gallery/app/models/filters/container/album_group.dart';
import 'package:gallery/app/models/filters/container/dynamic_album.dart';
import 'package:gallery/app/models/filters/container/tag_group.dart';
import 'package:gallery/app/models/filters/covered/location.dart';
import 'package:gallery/app/models/filters/covered/stored_album.dart';
import 'package:gallery/app/models/filters/covered/tag.dart';
import 'package:gallery/app/models/filters/filters.dart';
import 'package:gallery/app/models/grouping/common.dart';
import 'package:gallery/app/models/settings/settings.dart';
import 'package:gallery/app/models/source/album.dart';
import 'package:gallery/app/models/source/collection_source.dart';
import 'package:gallery/app/models/source/location/country.dart';
import 'package:gallery/app/models/source/tag.dart';
import 'package:gallery/app/models/vaults/vaults.dart';
import 'package:gallery/config/theme/durations.dart';
import 'package:gallery/config/theme/icons.dart';
import 'package:gallery/config/theme/text.dart';
import 'package:gallery/app/utils/android_file_utils.dart';
import 'package:gallery/views/components/common/basic/text/fading_line.dart';
import 'package:gallery/views/components/common/identity/filter_chip.dart';
import 'package:gallery/views/components/common/thumbnail/image.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class CoveredFilterChip<T extends CollectionFilter> extends StatelessWidget {
  final T filter;
  final double extent, thumbnailExtent;
  final bool showText, pinned, locked;
  final String? banner;
  final AFilterCallback? onTap;
  final HeroType heroType;

  const new({
    super.key,
    required this.filter,
    required this.extent,
    double? thumbnailExtent,
    this.showText = true,
    this.pinned = false,
    required this.locked,
    this.banner,
    this.onTap,
    this.heroType = HeroType.onTap,
  }) : thumbnailExtent = thumbnailExtent ?? extent;

  static double tileHeight({required double extent, required TextScaler textScaler, required bool showText}) {
    return extent + infoHeight(extent: extent, textScaler: textScaler, showText: showText);
  }

  // info includes title and content details
  static double infoHeight({required double extent, required TextScaler textScaler, required bool showText}) {
    if (!showText) return 0;

    // height can actually be a little larger or smaller, when info includes icons or non-latin scripts
    // but it's not worth measuring text metrics, as the widget is flexible enough to absorb the difference
    return textScaler.scale(GalleryFilterChip.fontSize + detailFontSize(extent) + 4) + GalleryFilterChip.decoratedContentVerticalPadding * 2;
  }

  static Radius radius(double extent) => Radius.circular(min<double>(GalleryFilterChip.defaultRadius, extent / 4));

  static double detailIconSize(double extent) => min<double>(GalleryFilterChip.fontSize, extent / 7);

  static double detailFontSize(double extent) => min<double>(GalleryFilterChip.fontSize, extent / 7);

  static double detailIconPadding(double extent) => min<double>(8.0, extent / 16);

  static double detailIconTextPadding(double extent) => detailIconPadding(extent) / 2;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Set<CollectionFilter>?>(
      stream: covers.entryChangeStream.where((event) => event == null || event.contains(filter)),
      builder: (context, _) => Consumer<CollectionSource>(
        builder: (context, source, child) {
          switch (filter) {
            case StoredAlbumFilter filter:
              {
                final album = filter.album;
                return StreamBuilder<StoredAlbumSummaryInvalidatedEvent>(
                  stream: source.eventBus.on<StoredAlbumSummaryInvalidatedEvent>().where((event) => event.directories == null || event.directories!.contains(album)),
                  builder: (context, _) => _buildChip(context, source),
                );
              }
            case DynamicAlbumFilter _:
              {
                return StreamBuilder<DynamicAlbumSummaryInvalidatedEvent>(
                  stream: source.eventBus.on<DynamicAlbumSummaryInvalidatedEvent>(),
                  builder: (context, _) => _buildChip(context, source),
                );
              }
            case AlbumGroupFilter _:
              {
                return StreamBuilder<AlbumGroupSummaryInvalidatedEvent>(
                  stream: source.eventBus.on<AlbumGroupSummaryInvalidatedEvent>(),
                  builder: (context, _) => _buildChip(context, source),
                );
              }
            case TagGroupFilter _:
              {
                return StreamBuilder<TagGroupSummaryInvalidatedEvent>(
                  stream: source.eventBus.on<TagGroupSummaryInvalidatedEvent>(),
                  builder: (context, _) => _buildChip(context, source),
                );
              }
            case LocationFilter filter:
              {
                final countryCode = filter.code;
                return StreamBuilder<CountrySummaryInvalidatedEvent>(
                  stream: source.eventBus.on<CountrySummaryInvalidatedEvent>().where((event) => event.countryCodes == null || event.countryCodes!.contains(countryCode)),
                  builder: (context, _) => _buildChip(context, source),
                );
              }
            case TagFilter filter:
              {
                final tag = filter.tag;
                return StreamBuilder<TagSummaryInvalidatedEvent>(
                  stream: source.eventBus.on<TagSummaryInvalidatedEvent>().where((event) => event.tags == null || event.tags!.contains(tag)),
                  builder: (context, _) => _buildChip(context, source),
                );
              }
            default:
              return const SizedBox();
          }
        },
      ),
    );
  }

  Widget _buildChip(BuildContext context, CollectionSource source) {
    final _filter = filter;
    final GalleryEntry? entry;
    if (_filter is StoredAlbumFilter && vaults.isLocked(_filter.album)) {
      entry = null;
    } else {
      entry = source.coverEntry(_filter);
    }
    final titlePadding = min<double>(4.0, extent / 32);
    Key? chipKey;
    if (_filter is StoredAlbumFilter) {
      // when we asynchronously fetch installed app names,
      // album filters themselves do not change, but decoration derived from it does
      chipKey = ValueKey(appInventory.areAppNamesReadyNotifier.value);
    }
    final textScaler = MediaQuery.textScalerOf(context);
    final StatefulWidget childValue;
    if (entry == null) {
      childValue = StreamBuilder<Set<CollectionFilter>?>(stream: covers.colorChangeStream.where((event) => event == null || event.contains(_filter)), builder: (context, _) {return FutureBuilder<Color>(future: _filter.color(context), builder: (context, snapshot) {const neutral = Colors.white; final color = snapshot.data ?? neutral; return Container(decoration: BoxDecoration(gradient: LinearGradient(begin: .topLeft, end: .bottomRight, colors: [neutral, color])));});});
    } else {
      childValue = ThumbnailImage(entry: entry, extent: thumbnailExtent, devicePixelRatio: MediaQuery.devicePixelRatioOf(context));
    }
    final Widget? detailsValue;
    if (showText) {
      detailsValue = _buildDetails(context, source, _filter);
    } else {
      detailsValue = null;
    }
    return GalleryFilterChip(
      key: chipKey,
      filter: _filter,
      showLeading: showText,
      showText: showText,
      allowGenericIcon: false,
      decoration: GalleryFilterDecoration(
        radius: radius(extent),
        widget: Padding(
          padding: EdgeInsets.only(
            bottom: infoHeight(
              extent: extent,
              textScaler: textScaler,
              showText: showText,
            ),
          ),
          child: childValue,
        ),
      ),
      banner: banner,
      details: detailsValue,
      padding: titlePadding,
      heroType: heroType,
      onTap: onTap,
      onLongPress: null,
    );
  }

  Color _detailColor(BuildContext context) => Theme.of(context).colorScheme.onSurfaceVariant;

  Widget _buildDetails(BuildContext context, CollectionSource source, T filter) {
    final textStyle = TextStyle(
      color: _detailColor(context),
      fontSize: detailFontSize(extent),
    );
    final itemCountFormatter = settings.galleryLocale.decimalNumberFormat();
    final String conditionalValue;
    if (locked) {
      conditionalValue = AText.valueNotAvailable;
    } else {
      conditionalValue = itemCountFormatter.format(source.count(filter));
    }
    return Row(
      mainAxisSize: .min,
      children: [
        if (pinned) _buildDetailIcon(context, AIcons.pin),
        if (filter is StoredAlbumFilter && androidFileUtils.isOnRemovableStorage(filter.album)) _buildDetailIcon(context, AIcons.storageCard),
        if (filter is StoredAlbumFilter && vaults.isVault(filter.album)) _buildDetailIcon(context, AIcons.locked),
        if (filter is DynamicAlbumFilter) _buildDetailIcon(context, AIcons.dynamicAlbum),
        if (filter is AlbumGroupFilter) ...[
          _buildDetailIcon(context, AIcons.album, padding: detailIconTextPadding(extent)),
          Text(
            '${itemCountFormatter.format(albumGrouping.countLeaves(filter.uri))}${AText.separator}',
            style: textStyle,
          ),
        ],
        if (filter is TagGroupFilter) ...[
          _buildDetailIcon(context, AIcons.tag, padding: detailIconTextPadding(extent)),
          Text(
            '${itemCountFormatter.format(tagGrouping.countLeaves(filter.uri))}${AText.separator}',
            style: textStyle,
          ),
        ],
        Flexible(
          child: FadingLine(
            conditionalValue,
            style: textStyle,
          ),
        ),
      ],
    );
  }

  Widget _buildDetailIcon(BuildContext context, IconData icon, {double? padding}) {
    return AnimatedPadding(
      padding: EdgeInsetsDirectional.only(end: padding ?? detailIconPadding(extent)),
      duration: ADurations.chipDecorationAnimation,
      child: Icon(
        icon,
        color: _detailColor(context),
        size: detailIconSize(extent),
      ),
    );
  }
}
