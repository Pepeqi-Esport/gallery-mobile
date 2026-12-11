import 'dart:ui' as ui;

import 'package:gallery/app/utils/locale/app_locale.dart';
import 'package:gallery/app/models/settings/defaults.dart';
import 'package:gallery/views/layouts/main_layout.dart';
import 'package:model/model.dart';
import 'package:flutter/widgets.dart';

mixin AppSettings on SettingsAccess {
  bool get hasAcceptedTerms => getBool(SettingKeys.hasAcceptedTermsKey) ?? SettingsDefaults.hasAcceptedTerms;

  set hasAcceptedTerms(bool newValue) => set(SettingKeys.hasAcceptedTermsKey, newValue);

  bool get canUseAnalysisService => getBool(SettingKeys.canUseAnalysisServiceKey) ?? SettingsDefaults.canUseAnalysisService;

  set canUseAnalysisService(bool newValue) => set(SettingKeys.canUseAnalysisServiceKey, newValue);

  bool get isInstalledAppAccessAllowed => getBool(SettingKeys.isInstalledAppAccessAllowedKey) ?? SettingsDefaults.isInstalledAppAccessAllowed;

  set isInstalledAppAccessAllowed(bool newValue) => set(SettingKeys.isInstalledAppAccessAllowedKey, newValue);

  bool get isErrorReportingAllowed => getBool(SettingKeys.isErrorReportingAllowedKey) ?? SettingsDefaults.isErrorReportingAllowed;

  set isErrorReportingAllowed(bool newValue) => set(SettingKeys.isErrorReportingAllowedKey, newValue);

  String? get autoExportPath => getString(SettingKeys.autoExportPathKey);

  set autoExportPath(String? newValue) => set(SettingKeys.autoExportPathKey, newValue);

  static const localeSeparator = '-';

  // basic identifier, without extensions, used for language setup
  // may be null to pick up system locale
  ui.Locale? get basicLocale {
    // exceptionally allow getting locale before settings are initialized
    final String? tag;
    if (initialized) {
      tag = getString(SettingKeys.localeKey);
    } else {
      tag = null;
    }
    if (tag != null) {
      final codes = tag.split(localeSeparator);
      final String? scriptCodeValue;
      if (codes[1] == '') {
        scriptCodeValue = null;
      } else {
        scriptCodeValue = codes[1];
      }
      final String? countryCodeValue;
      if (codes[2] == '') {
        countryCodeValue = null;
      } else {
        countryCodeValue = codes[2];
      }
      return ui.Locale.fromSubtags(
        languageCode: codes[0],
        scriptCode: scriptCodeValue,
        countryCode: countryCodeValue,
      );
    }
    return null;
  }

  set basicLocale(ui.Locale? newValue) {
    String? tag;
    if (newValue != null) {
      tag = [
        newValue.languageCode,
        newValue.scriptCode ?? '',
        newValue.countryCode ?? '',
      ].join(localeSeparator);
    }
    set(SettingKeys.localeKey, tag);
    resetResolvedLocale();
  }

  List<ui.Locale> _systemLocalesFallback = [];

  set systemLocalesFallback(List<ui.Locale> locales) => _systemLocalesFallback = locales;

  ui.Locale? _resolvedLocale;

  void resetResolvedLocale() {
    _resolvedLocale = null;
    _resetGalleryLocale();
  }

  // basic identifier, without extensions, resolved to match user settings
  ui.Locale get resolvedLocale {
    if (_resolvedLocale == null) {
      final preferredLocales = <ui.Locale>[
        ?basicLocale,
      ];
      if (preferredLocales.isEmpty) {
        preferredLocales.addAll(WidgetsBinding.instance.platformDispatcher.locales);
      }
      if (preferredLocales.isEmpty) {
        // the `window` locales may be empty in a window-less service context
        preferredLocales.addAll(_systemLocalesFallback);
      }
      _resolvedLocale = basicLocaleListResolution(preferredLocales, GalleryApp.supportedLocales);
    }
    return _resolvedLocale!;
  }

  GalleryLocale? _galleryLocale;

  void _resetGalleryLocale() {
    _galleryLocale = null;
  }

  // advanced identifier, resolved to match user settings
  GalleryLocale get galleryLocale {
    _galleryLocale ??= GalleryLocale(
      languageBcp47: resolvedLocale.toLanguageTag(),
      calendar: calendar,
      forceWesternArabicNumerals: forceWesternArabicNumerals,
    );
    return _galleryLocale!;
  }

  ACalendar get calendar => getEnumOrDefault(SettingKeys.calendarKey, SettingsDefaults.calendar, ACalendar.values);

  set calendar(ACalendar newValue) {
    _resetGalleryLocale();
    set(SettingKeys.calendarKey, newValue.name);
  }

  bool get forceWesternArabicNumerals => getBool(SettingKeys.forceWesternArabicNumeralsKey) ?? false;

  set forceWesternArabicNumerals(bool newValue) {
    _resetGalleryLocale();
    set(SettingKeys.forceWesternArabicNumeralsKey, newValue);
  }

  int get catalogTimeZoneOffsetMillis => getInt(SettingKeys.catalogTimeZoneOffsetMillisKey) ?? 0;

  set catalogTimeZoneOffsetMillis(int newValue) => set(SettingKeys.catalogTimeZoneOffsetMillisKey, newValue);

  String get entryRenamingPattern => getString(SettingKeys.entryRenamingPatternKey) ?? SettingsDefaults.entryRenamingPattern;

  set entryRenamingPattern(String newValue) => set(SettingKeys.entryRenamingPatternKey, newValue);

  List<int>? get topEntryIds => getStringList(SettingKeys.topEntryIdsKey)?.map(int.tryParse).nonNulls.toList();

  set topEntryIds(List<int>? newValue) => set(SettingKeys.topEntryIdsKey, newValue?.map((id) => id.toString()).nonNulls.toList());
}
