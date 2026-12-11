import 'package:gallery/app/helpers/locale_helper.dart';
import 'package:gallery/app/utils/locale/app_locale.dart';
import 'package:gallery/app/models/settings/settings.dart';
import 'package:gallery/views/components/common/extensions/build_context.dart';
import 'package:model/model.dart';
import 'package:flutter/widgets.dart';
import 'package:latlong2/latlong.dart';

extension ExtraCoordinateFormat on CoordinateFormat {
  static const _separator = ', ';

  String format(BuildContext context, LatLng latLng, {bool minuteSecondPadding = false, int? dmsSecondDecimals}) {
    final text = formatWithoutDirectionality(settings.galleryLocale, context.l10n, latLng, minuteSecondPadding: minuteSecondPadding, dmsSecondDecimals: dmsSecondDecimals);
    return context.applyDirectionality(text);
  }

  String formatWithoutDirectionality(GalleryLocale locale, AppLocalizations l10n, LatLng latLng, {bool minuteSecondPadding = false, int? dmsSecondDecimals}) {
    switch (this) {
      case .dms:
        return toDMS(locale, l10n, latLng, minuteSecondPadding: minuteSecondPadding, secondDecimals: dmsSecondDecimals ?? 2).join(_separator);
      case .ddm:
        return toDDM(locale, l10n, latLng, minutePadding: minuteSecondPadding, minuteDecimals: dmsSecondDecimals ?? 4).join(_separator);
      case .decimal:
        return _toDecimal(locale, latLng).join(_separator);
    }
  }

  // returns coordinates formatted as DMS, e.g. ['41° 24′ 12.2″ N', '2° 10′ 26.5″ E']
  static List<String> toDMS(GalleryLocale locale, AppLocalizations l10n, LatLng latLng, {bool minuteSecondPadding = false, int secondDecimals = 2}) {
    final lat = latLng.latitude;
    final lng = latLng.longitude;
    final latSexa = _decimal2sexagesimal(lat, minuteSecondPadding, secondDecimals, locale);
    final lngSexa = _decimal2sexagesimal(lng, minuteSecondPadding, secondDecimals, locale);
    final String conditionalValue;
    if (lat < 0) {
      conditionalValue = l10n.coordinateDmsSouth;
    } else {
      conditionalValue = l10n.coordinateDmsNorth;
    }
    final String conditionalValue6;
    if (lng < 0) {
      conditionalValue6 = l10n.coordinateDmsWest;
    } else {
      conditionalValue6 = l10n.coordinateDmsEast;
    }
    return [
      l10n.coordinateDms(latSexa, conditionalValue),
      l10n.coordinateDms(lngSexa, conditionalValue6),
    ];
  }

  // returns coordinates formatted as DDM, e.g. ['41° 24.2028′ N', '2° 10.4418′ E']
  static List<String> toDDM(GalleryLocale locale, AppLocalizations l10n, LatLng latLng, {bool minutePadding = false, int minuteDecimals = 4}) {
    final lat = latLng.latitude;
    final lng = latLng.longitude;
    final latSexa = _decimal2ddm(lat, minutePadding, minuteDecimals, locale);
    final lngSexa = _decimal2ddm(lng, minutePadding, minuteDecimals, locale);
    final String conditionalValue2;
    if (lat < 0) {
      conditionalValue2 = l10n.coordinateDmsSouth;
    } else {
      conditionalValue2 = l10n.coordinateDmsNorth;
    }
    final String conditionalValue7;
    if (lng < 0) {
      conditionalValue7 = l10n.coordinateDmsWest;
    } else {
      conditionalValue7 = l10n.coordinateDmsEast;
    }
    return [
      l10n.coordinateDms(latSexa, conditionalValue2),
      l10n.coordinateDms(lngSexa, conditionalValue7),
    ];
  }

  static String _decimal2sexagesimal(
    double degDecimal,
    bool minuteSecondPadding,
    int secondDecimals,
    GalleryLocale locale,
  ) {
    final degAbs = degDecimal.abs();
    final deg = degAbs.toInt();
    final minDecimal = (degAbs - deg) * 60;
    final min = minDecimal.toInt();
    final sec = (minDecimal - min) * 60;

    final degText = locale.numberFormat('0').format(deg);
    final int conditionalValue3;
    if (minuteSecondPadding) {
      conditionalValue3 = 2;
    } else {
      conditionalValue3 = 1;
    }
    final minText = locale.numberFormat('0' * (conditionalValue3)).format(min);
    final int conditionalValue4;
    if (minuteSecondPadding) {
      conditionalValue4 = 2;
    } else {
      conditionalValue4 = 1;
    }
    final String conditionalValue8;
    if (secondDecimals > 0) {
      conditionalValue8 = '.${'0' * secondDecimals}';
    } else {
      conditionalValue8 = '';
    }
    final secText = locale.numberFormat('${'0' * (conditionalValue4)}${conditionalValue8}').format(sec);

    return '$degText° $minText′ $secText″';
  }

  static String _decimal2ddm(
    double degDecimal,
    bool minutePadding,
    int minuteDecimals,
    GalleryLocale locale,
  ) {
    final degAbs = degDecimal.abs();
    final deg = degAbs.toInt();
    final min = (degAbs - deg) * 60;

    final degText = locale.numberFormat('0').format(deg);
    final int conditionalValue5;
    if (minutePadding) {
      conditionalValue5 = 2;
    } else {
      conditionalValue5 = 1;
    }
    final String conditionalValue9;
    if (minuteDecimals > 0) {
      conditionalValue9 = '.${'0' * minuteDecimals}';
    } else {
      conditionalValue9 = '';
    }
    final minText = locale.numberFormat('${'0' * (conditionalValue5)}${conditionalValue9}').format(min);

    return '$degText° $minText′';
  }

  static List<String> _toDecimal(GalleryLocale locale, LatLng latLng) {
    final coordinateFormatter = locale.numberFormat('0.000000°');
    return [
      coordinateFormatter.format(latLng.latitude),
      coordinateFormatter.format(latLng.longitude),
    ];
  }
}
