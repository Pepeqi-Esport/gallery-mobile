import 'package:gallery/app/helpers/locale_helper.dart';
import 'package:gallery/views/components/common/extensions/build_context.dart';
import 'package:gallery/views/pages/settings/language/locales.dart';
import 'package:flutter/widgets.dart';

class AStyles {
  static TextStyle _baseTitleStyle(KnownLocale? locale) {
    final supportSmallCaps = locale?.supportSmallCaps ?? true;
    final supportLetterSpacing = locale?.supportLetterSpacing ?? true;
    final FontWeight fontWeightValue;
    if (supportSmallCaps) {
      fontWeightValue = .w300;
    } else {
      fontWeightValue = .normal;
    }
    final double letterSpacingValue;
    if (supportSmallCaps && supportLetterSpacing) {
      letterSpacingValue = 1;
    } else {
      letterSpacingValue = 0;
    }
    return TextStyle(
      fontWeight: fontWeightValue,
      letterSpacing: letterSpacingValue,
      fontFeatures: supportSmallCaps ? const [FontFeature.enable('smcp')] : [],
    );
  }

  static final String _originalAppName = AppLocalizationsEn().appName;

  static TextStyle appNameStyle(BuildContext context, String appName) {
    final KnownLocale? locale;
    if (appName != _originalAppName) {
      locale = context.knownLocale;
    } else {
      locale = KnownLocale.english;
    }
    return _baseTitleStyle(locale);
  }

  static TextStyle pageTitleTextStyle(KnownLocale locale) {
    return _baseTitleStyle(locale).copyWith(
      fontSize: 20,
      fontWeight: .normal,
    );
  }

  static TextStyle sectionTitleStyle(KnownLocale? locale) {
    return _baseTitleStyle(locale).copyWith(
      fontSize: 20,
    );
  }

  static const embossShadows = [
    Shadow(
      color: Color(0xFF000000),
      offset: Offset(0.5, 1.0),
    ),
  ];
}
