import 'package:gallery/app/models/covers.dart';
import 'package:gallery/app/models/filters/container/album_group.dart';
import 'package:gallery/app/models/filters/covered/covered.dart';
import 'package:gallery/app/models/filters/filters.dart';
import 'package:gallery/app/models/vaults/vaults.dart';
import 'package:gallery/app/services/common/services.dart';
import 'package:gallery/config/theme/colors.dart';
import 'package:gallery/config/theme/icons.dart';
import 'package:gallery/app/utils/android_file_utils.dart';
import 'package:gallery/views/components/common/identity/icons/album.dart';
import 'package:model/model.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

class StoredAlbumFilter extends CollectionFilter with CoveredFilter, AlbumBaseFilter {
  static const type = 'album';

  // album directory path, without the trailing separator
  final String album;

  // contextual album name, possibly translated,
  // possibly including parent name for disambiguation
  final String? displayName;

  late final EntryPredicate _test;

  // do not include contextual `displayName` to `props`
  @override
  List<Object?> get props => [album, reversed];

  new(this.album, this.displayName, {super.reversed = false}) {
    _test = (entry) => entry.directory == album;
  }

  factory fromMap(Map<String, Object?> json) {
    return StoredAlbumFilter(
      json['album'] as String,
      json['uniqueName'] as String?,
      reversed: json['reversed'] as bool? ?? false,
    );
  }

  @override
  Map<String, Object?> toJsonMap() => {
    'type': type,
    'album': album,
    if (displayName != null) 'uniqueName': displayName,
    if (reversed) 'reversed': reversed,
  };

  @override
  EntryPredicate get positiveTest => _test;

  @override
  bool get exclusiveProp => true;

  @override
  String get universalLabel => displayName ?? pContext.split(album).last;

  @override
  String getTooltip(BuildContext context) {
    if (isVault) {
      return super.getTooltip(context);
    } else {
      return album;
    }
  }

  @override
  Widget? iconBuilder(BuildContext context, double size, {bool allowGenericIcon = true}) {
    return IconUtils.getAlbumIcon(
          context: context,
          albumPath: album,
          size: size,
        ) ??
        (allowGenericIcon ? Icon(AIcons.album, size: size) : null);
  }

  @override
  Future<Color> color(BuildContext context) {
    // custom color has precedence over others, even custom app color
    final customColor = covers.of(this)?.color;
    if (customColor != null) return SynchronousFuture(customColor);

    final colors = context.read<GalleryColorsData>();
    // do not use async/await and rely on `SynchronousFuture`
    // to prevent rebuilding of the `FutureBuilder` listening on this future
    final albumType = covers.effectiveAlbumType(album);
    switch (albumType) {
      case .regular:
      case .vault:
        break;
      case .app:
        final appColor = colors.appColor(album);
        if (appColor != null) return appColor;
      case .camera:
        return SynchronousFuture(colors.albumCamera);
      case .download:
        return SynchronousFuture(colors.albumDownload);
      case .screenRecordings:
        return SynchronousFuture(colors.albumScreenRecordings);
      case .screenshots:
        return SynchronousFuture(colors.albumScreenshots);
      case .videoCaptures:
        return SynchronousFuture(colors.albumVideoCaptures);
    }
    return super.color(context);
  }

  @override
  String get category => type;

  // key is expected by test driver
  @override
  String get key => '$type-$reversed-$album';

  StorageVolume? get storageVolume => androidFileUtils.getStorageVolume(album);

  bool get canRename {
    if (isVault) return true;

    // do not allow renaming volume root
    final dir = androidFileUtils.relativeDirectoryFromPath(album);
    return dir != null && dir.relativeDir.isNotEmpty;
  }

  bool get isVault => vaults.isVault(album);
}
