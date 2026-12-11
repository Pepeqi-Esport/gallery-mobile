import 'package:gallery/app/helpers/locale_helper.dart';
import 'package:gallery/app/utils/locale/app_locale.dart';
import 'package:gallery/app/models/entry/extensions/location.dart';
import 'package:gallery/app/models/filters/filters.dart';
import 'package:gallery/app/models/settings/enums/coordinate_format.dart';
import 'package:gallery/app/models/settings/settings.dart';
import 'package:gallery/config/theme/icons.dart';
import 'package:map/map.dart';
import 'package:model/model.dart';
import 'package:flutter/widgets.dart';
import 'package:latlong2/latlong.dart';

class const CoordinateFilter(
  final LatLng sw,
  final LatLng ne, {
  final bool minuteSecondPadding = false,
  super.reversed = false,
}) extends CollectionFilter {
  static const type = 'coordinate';

  @override
  List<Object?> get props => [sw, ne, reversed];

  factory fromMap(Map<String, Object?> json) {
    return CoordinateFilter(
      LatLng.fromJson(json['sw'] as Map<String, Object?>),
      LatLng.fromJson(json['ne'] as Map<String, Object?>),
      reversed: json['reversed'] as bool? ?? false,
    );
  }

  @override
  Map<String, Object?> toJsonMap() => {
    'type': type,
    'sw': sw.toJson(),
    'ne': ne.toJson(),
    if (reversed) 'reversed': reversed,
  };

  @override
  EntryPredicate get positiveTest =>
      (entry) => GeoUtils.contains(sw, ne, entry.latLng);

  String _formatBounds(String Function(LatLng latLng) s) => '${s(ne)}\n${s(sw)}';

  @override
  bool get exclusiveProp => false;

  @override
  String get universalLabel {
    return _formatBounds(
      (latLng) => CoordinateFormat.decimal.formatWithoutDirectionality(
        GalleryLocale.ascii,
        lookupAppLocalizations(AppLocalizations.supportedLocales.first),
        latLng,
        minuteSecondPadding: minuteSecondPadding,
        dmsSecondDecimals: 0,
      ),
    );
  }

  @override
  String getLabel(BuildContext context) {
    return _formatBounds((latLng) {
      final format = settings.coordinateFormat;
      final int dmsSecondDecimalsValue;
      if (format == CoordinateFormat.ddm) {
        dmsSecondDecimalsValue = 2;
      } else {
        dmsSecondDecimalsValue = 0;
      }
      return format.format(
        context,
        latLng,
        minuteSecondPadding: minuteSecondPadding,
        dmsSecondDecimals: dmsSecondDecimalsValue,
      );
    });
  }

  @override
  Widget? iconBuilder(BuildContext context, double size, {bool allowGenericIcon = true}) => Icon(AIcons.geoBounds, size: size);

  @override
  String get category => type;

  @override
  String get key => '$type-$reversed-$sw-$ne';
}
