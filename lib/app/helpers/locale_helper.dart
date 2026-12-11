import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

class AppLocalizations {
  final String localeName;
  final Map<String, String> _strings;
  final Map<String, String> _fallbackStrings;

  new(String locale, this._strings, this._fallbackStrings) : localeName = intl.Intl.canonicalizedLocale(locale);

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('id'),
  ];

  String _raw(String key) {
    final value = _strings[key];
    if (value != null) {
      return value;
    }
    final fallback = _fallbackStrings[key];
    if (fallback != null) {
      return fallback;
    }
    return key;
  }

  String _format(String key, Map<String, Object> args) {
    var text = _raw(key);
    for (final entry in args.entries) {
      text = text.replaceAll('{${entry.key}}', '${entry.value}');
    }
    return text;
  }

  String _plural(String key, num count, {Map<String, Object> extraArgs = const {}}) {
    final template = _raw(key);
    final countStr = intl.NumberFormat.decimalPattern(localeName).format(count);
    final bodyMatch = RegExp(r'\{[^,]+,\s*plural,\s*(.*)\}\s*$', dotAll: true).firstMatch(template);
    if (bodyMatch == null) {
      return _format(key, {'count': countStr, ...extraArgs});
    }
    final body = bodyMatch.group(1)!;
    final forms = <String, String>{};
    var i = 0;
    while (i < body.length) {
      while (i < body.length && body[i].trim().isEmpty) {
        i++;
      }
      if (i >= body.length) {
        break;
      }
      final start = i;
      while (i < body.length && body[i] != '{') {
        i++;
      }
      final formKey = body.substring(start, i).trim();
      if (i >= body.length) {
        break;
      }
      i++; // skip '{'
      var depth = 1;
      final valStart = i;
      while (i < body.length && depth > 0) {
        if (body[i] == '{') {
          depth++;
        } else if (body[i] == '}') {
          depth--;
        }
        if (depth > 0) {
          i++;
        }
      }
      forms[formKey] = body.substring(valStart, i);
      i++; // skip closing '}'
    }
    final chosen = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      zero: forms['=0'] ?? forms['zero'],
      one: forms['=1'] ?? forms['one'],
      two: forms['=2'] ?? forms['two'],
      few: forms['few'],
      many: forms['many'],
      other: forms['other'] ?? template,
    );
    var result = chosen.replaceAll('{count}', countStr);
    for (final entry in extraArgs.entries) {
      result = result.replaceAll('{${entry.key}}', '${entry.value}');
    }
    return result;
  }

  String get appName => _raw('appName');
  String get welcomeMessage => _raw('welcomeMessage');
  String get welcomeOptional => _raw('welcomeOptional');
  String get welcomeTermsToggle => _raw('welcomeTermsToggle');
  String itemCount(int count) => _plural('itemCount', count);
  String columnCount(int count) => _plural('columnCount', count);
  String timeSeconds(int count) => _plural('timeSeconds', count);
  String timeMinutes(int count) => _plural('timeMinutes', count);
  String timeDays(int count) => _plural('timeDays', count);
  String focalLength(String length) => _format('focalLength', {'length': length});
  String get applyButtonLabel => _raw('applyButtonLabel');
  String get createButtonLabel => _raw('createButtonLabel');
  String get deleteButtonLabel => _raw('deleteButtonLabel');
  String get nextButtonLabel => _raw('nextButtonLabel');
  String get showButtonLabel => _raw('showButtonLabel');
  String get hideButtonLabel => _raw('hideButtonLabel');
  String get continueButtonLabel => _raw('continueButtonLabel');
  String get saveCopyButtonLabel => _raw('saveCopyButtonLabel');
  String get applyTooltip => _raw('applyTooltip');
  String get cancelTooltip => _raw('cancelTooltip');
  String get changeTooltip => _raw('changeTooltip');
  String get clearTooltip => _raw('clearTooltip');
  String get previousTooltip => _raw('previousTooltip');
  String get nextTooltip => _raw('nextTooltip');
  String get showTooltip => _raw('showTooltip');
  String get hideTooltip => _raw('hideTooltip');
  String get actionRemove => _raw('actionRemove');
  String get resetTooltip => _raw('resetTooltip');
  String get saveTooltip => _raw('saveTooltip');
  String get stopTooltip => _raw('stopTooltip');
  String get pickTooltip => _raw('pickTooltip');
  String get doubleBackExitMessage => _raw('doubleBackExitMessage');
  String get doNotAskAgain => _raw('doNotAskAgain');
  String get sourceStateLoading => _raw('sourceStateLoading');
  String get sourceStateCataloguing => _raw('sourceStateCataloguing');
  String get sourceStateLocatingCountries => _raw('sourceStateLocatingCountries');
  String get sourceStateLocatingPlaces => _raw('sourceStateLocatingPlaces');
  String get chipActionDelete => _raw('chipActionDelete');
  String get chipActionRemove => _raw('chipActionRemove');
  String get chipActionShowCollection => _raw('chipActionShowCollection');
  String get chipActionGoToAlbumPage => _raw('chipActionGoToAlbumPage');
  String get chipActionGoToCountryPage => _raw('chipActionGoToCountryPage');
  String get chipActionGoToPlacePage => _raw('chipActionGoToPlacePage');
  String get chipActionGoToTagPage => _raw('chipActionGoToTagPage');
  String get chipActionGoToExplorerPage => _raw('chipActionGoToExplorerPage');
  String get chipActionCopyCenterCoordinates => _raw('chipActionCopyCenterCoordinates');
  String get chipActionDecompose => _raw('chipActionDecompose');
  String get chipActionFilterOut => _raw('chipActionFilterOut');
  String get chipActionFilterIn => _raw('chipActionFilterIn');
  String get chipActionHide => _raw('chipActionHide');
  String get chipActionLock => _raw('chipActionLock');
  String get chipActionPin => _raw('chipActionPin');
  String get chipActionUnpin => _raw('chipActionUnpin');
  String get chipActionGroup => _raw('chipActionGroup');
  String get chipActionRename => _raw('chipActionRename');
  String get chipActionSetCover => _raw('chipActionSetCover');
  String get chipActionShowCountryStates => _raw('chipActionShowCountryStates');
  String get chipActionCreateGroup => _raw('chipActionCreateGroup');
  String get chipActionCreateAlbum => _raw('chipActionCreateAlbum');
  String get chipActionCreateVault => _raw('chipActionCreateVault');
  String get chipActionConfigureVault => _raw('chipActionConfigureVault');
  String get entryActionCopyToClipboard => _raw('entryActionCopyToClipboard');
  String get entryActionDelete => _raw('entryActionDelete');
  String get entryActionConvert => _raw('entryActionConvert');
  String get entryActionExport => _raw('entryActionExport');
  String get entryActionInfo => _raw('entryActionInfo');
  String get entryActionRename => _raw('entryActionRename');
  String get entryActionRestore => _raw('entryActionRestore');
  String get entryActionRotateCCW => _raw('entryActionRotateCCW');
  String get entryActionRotateCW => _raw('entryActionRotateCW');
  String get entryActionFlip => _raw('entryActionFlip');
  String get entryActionPrint => _raw('entryActionPrint');
  String get entryActionShare => _raw('entryActionShare');
  String get entryActionShareImageOnly => _raw('entryActionShareImageOnly');
  String get entryActionShareVideoOnly => _raw('entryActionShareVideoOnly');
  String get entryActionViewSource => _raw('entryActionViewSource');
  String get entryActionShowGeoTiffOnMap => _raw('entryActionShowGeoTiffOnMap');
  String get entryActionConvertMotionPhotoToStillImage => _raw('entryActionConvertMotionPhotoToStillImage');
  String get entryActionViewMotionPhotoVideo => _raw('entryActionViewMotionPhotoVideo');
  String get entryActionEdit => _raw('entryActionEdit');
  String get entryActionOpen => _raw('entryActionOpen');
  String get entryActionSetAs => _raw('entryActionSetAs');
  String get entryActionCast => _raw('entryActionCast');
  String get entryActionOpenMap => _raw('entryActionOpenMap');
  String get entryActionRotateScreen => _raw('entryActionRotateScreen');
  String get entryActionAddFavourite => _raw('entryActionAddFavourite');
  String get entryActionRemoveFavourite => _raw('entryActionRemoveFavourite');
  String get videoActionCaptureFrame => _raw('videoActionCaptureFrame');
  String get videoActionMute => _raw('videoActionMute');
  String get videoActionUnmute => _raw('videoActionUnmute');
  String get videoActionPause => _raw('videoActionPause');
  String get videoActionPlay => _raw('videoActionPlay');
  String get videoActionReplay10 => _raw('videoActionReplay10');
  String get videoActionSkip10 => _raw('videoActionSkip10');
  String get videoActionShowPreviousFrame => _raw('videoActionShowPreviousFrame');
  String get videoActionShowNextFrame => _raw('videoActionShowNextFrame');
  String get videoActionSelectStreams => _raw('videoActionSelectStreams');
  String get videoActionSetSpeed => _raw('videoActionSetSpeed');
  String get videoActionABRepeat => _raw('videoActionABRepeat');
  String get videoRepeatActionSetStart => _raw('videoRepeatActionSetStart');
  String get videoRepeatActionSetEnd => _raw('videoRepeatActionSetEnd');
  String get viewerActionSettings => _raw('viewerActionSettings');
  String get viewerActionLock => _raw('viewerActionLock');
  String get viewerActionUnlock => _raw('viewerActionUnlock');
  String get slideshowActionResume => _raw('slideshowActionResume');
  String get slideshowActionShowInCollection => _raw('slideshowActionShowInCollection');
  String get entryInfoActionEditDate => _raw('entryInfoActionEditDate');
  String get entryInfoActionEditLocation => _raw('entryInfoActionEditLocation');
  String get entryInfoActionEditTitleDescription => _raw('entryInfoActionEditTitleDescription');
  String get entryInfoActionEditRating => _raw('entryInfoActionEditRating');
  String get entryInfoActionEditTags => _raw('entryInfoActionEditTags');
  String get entryInfoActionRemoveMetadata => _raw('entryInfoActionRemoveMetadata');
  String get entryInfoActionExportMetadata => _raw('entryInfoActionExportMetadata');
  String get entryInfoActionRemoveLocation => _raw('entryInfoActionRemoveLocation');
  String get editorActionTransform => _raw('editorActionTransform');
  String get editorTransformCrop => _raw('editorTransformCrop');
  String get editorTransformRotate => _raw('editorTransformRotate');
  String get cropAspectRatioFree => _raw('cropAspectRatioFree');
  String get cropAspectRatioOriginal => _raw('cropAspectRatioOriginal');
  String get cropAspectRatioSquare => _raw('cropAspectRatioSquare');
  String get filterAspectRatioLandscapeLabel => _raw('filterAspectRatioLandscapeLabel');
  String get filterAspectRatioPortraitLabel => _raw('filterAspectRatioPortraitLabel');
  String get filterBinLabel => _raw('filterBinLabel');
  String get filterCredentialsValidityUnknownLabel => _raw('filterCredentialsValidityUnknownLabel');
  String get filterCredentialsValidityInvalidLabel => _raw('filterCredentialsValidityInvalidLabel');
  String get filterCredentialsValidityValidLabel => _raw('filterCredentialsValidityValidLabel');
  String get filterCredentialsValidityTrustedLabel => _raw('filterCredentialsValidityTrustedLabel');
  String get filterFavouriteLabel => _raw('filterFavouriteLabel');
  String get filterNoDateLabel => _raw('filterNoDateLabel');
  String get filterNoAddressLabel => _raw('filterNoAddressLabel');
  String get filterLocatedLabel => _raw('filterLocatedLabel');
  String get filterNoLocationLabel => _raw('filterNoLocationLabel');
  String get filterNoRatingLabel => _raw('filterNoRatingLabel');
  String get filterTaggedLabel => _raw('filterTaggedLabel');
  String get filterNoTagLabel => _raw('filterNoTagLabel');
  String get filterNoTitleLabel => _raw('filterNoTitleLabel');
  String get filterOnThisDayLabel => _raw('filterOnThisDayLabel');
  String get filterRecentlyAddedLabel => _raw('filterRecentlyAddedLabel');
  String get filterRatingRejectedLabel => _raw('filterRatingRejectedLabel');
  String get filterTypeAnimatedLabel => _raw('filterTypeAnimatedLabel');
  String get filterTypeMotionPhotoLabel => _raw('filterTypeMotionPhotoLabel');
  String get filterTypePanoramaLabel => _raw('filterTypePanoramaLabel');
  String get filterTypeRawLabel => _raw('filterTypeRawLabel');
  String get filterTypeSlowMotionVideoLabel => _raw('filterTypeSlowMotionVideoLabel');
  String get filterTypeSphericalVideoLabel => _raw('filterTypeSphericalVideoLabel');
  String get filterTypeGeotiffLabel => _raw('filterTypeGeotiffLabel');
  String get filterMimeImageLabel => _raw('filterMimeImageLabel');
  String get filterMimeVideoLabel => _raw('filterMimeVideoLabel');
  String get accessibilityAnimationsRemove => _raw('accessibilityAnimationsRemove');
  String get accessibilityAnimationsKeep => _raw('accessibilityAnimationsKeep');
  String get albumTierNew => _raw('albumTierNew');
  String get albumTierPinned => _raw('albumTierPinned');
  String get albumTierGroups => _raw('albumTierGroups');
  String get albumTierSpecial => _raw('albumTierSpecial');
  String get albumTierApps => _raw('albumTierApps');
  String get albumTierVaults => _raw('albumTierVaults');
  String get albumTierDynamic => _raw('albumTierDynamic');
  String get albumTierRegular => _raw('albumTierRegular');
  String get calendarGregorian => _raw('calendarGregorian');
  String get calendarHijriTabular => _raw('calendarHijriTabular');
  String get calendarHijriUmalqura => _raw('calendarHijriUmalqura');
  String get calendarPersian => _raw('calendarPersian');
  String get coordinateFormatDms => _raw('coordinateFormatDms');
  String get coordinateFormatDdm => _raw('coordinateFormatDdm');
  String get coordinateFormatDecimal => _raw('coordinateFormatDecimal');
  String coordinateDms(String coordinate, String direction) => _format('coordinateDms', {'coordinate': coordinate, 'direction': direction});
  String get coordinateDmsNorth => _raw('coordinateDmsNorth');
  String get coordinateDmsSouth => _raw('coordinateDmsSouth');
  String get coordinateDmsEast => _raw('coordinateDmsEast');
  String get coordinateDmsWest => _raw('coordinateDmsWest');
  String get displayRefreshRatePreferHighest => _raw('displayRefreshRatePreferHighest');
  String get displayRefreshRatePreferLowest => _raw('displayRefreshRatePreferLowest');
  String get keepScreenOnNever => _raw('keepScreenOnNever');
  String get keepScreenOnVideoPlayback => _raw('keepScreenOnVideoPlayback');
  String get keepScreenOnViewerOnly => _raw('keepScreenOnViewerOnly');
  String get keepScreenOnAlways => _raw('keepScreenOnAlways');
  String get lengthUnitPixel => _raw('lengthUnitPixel');
  String get lengthUnitPercent => _raw('lengthUnitPercent');
  String get mapStyleGoogleNormal => _raw('mapStyleGoogleNormal');
  String get mapStyleGoogleHybrid => _raw('mapStyleGoogleHybrid');
  String get mapStyleGoogleTerrain => _raw('mapStyleGoogleTerrain');
  String get mapStyleOsmLiberty => _raw('mapStyleOsmLiberty');
  String get mapStyleOpenTopoMap => _raw('mapStyleOpenTopoMap');
  String get mapStyleOsmHot => _raw('mapStyleOsmHot');
  String get mapStyleStamenWatercolor => _raw('mapStyleStamenWatercolor');
  String get maxBrightnessNever => _raw('maxBrightnessNever');
  String get maxBrightnessAlways => _raw('maxBrightnessAlways');
  String get nameConflictStrategyRename => _raw('nameConflictStrategyRename');
  String get nameConflictStrategyReplace => _raw('nameConflictStrategyReplace');
  String get nameConflictStrategySkip => _raw('nameConflictStrategySkip');
  String get overlayHistogramNone => _raw('overlayHistogramNone');
  String get overlayHistogramRGB => _raw('overlayHistogramRGB');
  String get overlayHistogramLuminance => _raw('overlayHistogramLuminance');
  String get subtitlePositionTop => _raw('subtitlePositionTop');
  String get subtitlePositionBottom => _raw('subtitlePositionBottom');
  String get themeBrightnessLight => _raw('themeBrightnessLight');
  String get themeBrightnessDark => _raw('themeBrightnessDark');
  String get themeBrightnessBlack => _raw('themeBrightnessBlack');
  String get unitSystemMetric => _raw('unitSystemMetric');
  String get unitSystemImperial => _raw('unitSystemImperial');
  String get vaultLockTypePattern => _raw('vaultLockTypePattern');
  String get vaultLockTypePin => _raw('vaultLockTypePin');
  String get vaultLockTypePassword => _raw('vaultLockTypePassword');
  String get settingsVideoEnablePip => _raw('settingsVideoEnablePip');
  String get videoControlsPlayOutside => _raw('videoControlsPlayOutside');
  String get videoLoopModeNever => _raw('videoLoopModeNever');
  String get videoLoopModeShortOnly => _raw('videoLoopModeShortOnly');
  String get videoLoopModeAlways => _raw('videoLoopModeAlways');
  String get videoPlaybackSkip => _raw('videoPlaybackSkip');
  String get videoPlaybackMuted => _raw('videoPlaybackMuted');
  String get videoPlaybackWithSound => _raw('videoPlaybackWithSound');
  String get videoResumptionModeNever => _raw('videoResumptionModeNever');
  String get videoResumptionModeAlways => _raw('videoResumptionModeAlways');
  String get videoThumbnailMethodEmbeddedImage => _raw('videoThumbnailMethodEmbeddedImage');
  String get videoThumbnailMethodPreviewFrame => _raw('videoThumbnailMethodPreviewFrame');
  String get videoThumbnailMethodFirstFrame => _raw('videoThumbnailMethodFirstFrame');
  String get viewerTransitionSlide => _raw('viewerTransitionSlide');
  String get viewerTransitionParallax => _raw('viewerTransitionParallax');
  String get viewerTransitionFade => _raw('viewerTransitionFade');
  String get viewerTransitionZoomIn => _raw('viewerTransitionZoomIn');
  String get viewerTransitionNone => _raw('viewerTransitionNone');
  String get wallpaperTargetHome => _raw('wallpaperTargetHome');
  String get wallpaperTargetLock => _raw('wallpaperTargetLock');
  String get wallpaperTargetHomeLock => _raw('wallpaperTargetHomeLock');
  String get widgetDisplayedItemRandom => _raw('widgetDisplayedItemRandom');
  String get widgetDisplayedItemMostRecent => _raw('widgetDisplayedItemMostRecent');
  String get widgetOpenPageHome => _raw('widgetOpenPageHome');
  String get widgetOpenPageCollection => _raw('widgetOpenPageCollection');
  String get widgetOpenPageViewer => _raw('widgetOpenPageViewer');
  String get widgetTapUpdateWidget => _raw('widgetTapUpdateWidget');
  String get storageVolumeDescriptionFallbackPrimary => _raw('storageVolumeDescriptionFallbackPrimary');
  String get storageVolumeDescriptionFallbackNonPrimary => _raw('storageVolumeDescriptionFallbackNonPrimary');
  String get rootDirectoryDescription => _raw('rootDirectoryDescription');
  String otherDirectoryDescription(String name) => _format('otherDirectoryDescription', {'name': name});
  String storageAccessDialogMessage(String directory, String volume) => _format('storageAccessDialogMessage', {'directory': directory, 'volume': volume});
  String restrictedAccessDialogMessage(String directory, String volume) => _format('restrictedAccessDialogMessage', {'directory': directory, 'volume': volume});
  String notEnoughSpaceDialogMessage(String neededSize, String freeSize, String volume) => _format('notEnoughSpaceDialogMessage', {'neededSize': neededSize, 'freeSize': freeSize, 'volume': volume});
  String get missingSystemFilePickerDialogMessage => _raw('missingSystemFilePickerDialogMessage');
  String unsupportedTypeDialogMessage(int count, String types) => _plural('unsupportedTypeDialogMessage', count, extraArgs: {'types': types});
  String get nameConflictDialogSingleSourceMessage => _raw('nameConflictDialogSingleSourceMessage');
  String get nameConflictDialogMultipleSourceMessage => _raw('nameConflictDialogMultipleSourceMessage');
  String get addShortcutDialogLabel => _raw('addShortcutDialogLabel');
  String get addShortcutButtonLabel => _raw('addShortcutButtonLabel');
  String get noMatchingAppDialogMessage => _raw('noMatchingAppDialogMessage');
  String binEntriesConfirmationDialogMessage(int count) => _plural('binEntriesConfirmationDialogMessage', count);
  String deleteEntriesConfirmationDialogMessage(int count) => _plural('deleteEntriesConfirmationDialogMessage', count);
  String videoResumeDialogMessage(String time) => _format('videoResumeDialogMessage', {'time': time});
  String get videoStartOverButtonLabel => _raw('videoStartOverButtonLabel');
  String get videoResumeButtonLabel => _raw('videoResumeButtonLabel');
  String get setCoverDialogLatest => _raw('setCoverDialogLatest');
  String get setCoverDialogAuto => _raw('setCoverDialogAuto');
  String get setCoverDialogCustom => _raw('setCoverDialogCustom');
  String get hideFilterConfirmationDialogMessage => _raw('hideFilterConfirmationDialogMessage');
  String get newAlbumDialogTitle => _raw('newAlbumDialogTitle');
  String get newAlbumDialogNameLabel => _raw('newAlbumDialogNameLabel');
  String get newAlbumDialogAlbumAlreadyExistsHelper => _raw('newAlbumDialogAlbumAlreadyExistsHelper');
  String get newAlbumDialogNameLabelAlreadyExistsHelper => _raw('newAlbumDialogNameLabelAlreadyExistsHelper');
  String get newAlbumDialogStorageLabel => _raw('newAlbumDialogStorageLabel');
  String get newDynamicAlbumDialogTitle => _raw('newDynamicAlbumDialogTitle');
  String get dynamicAlbumAlreadyExists => _raw('dynamicAlbumAlreadyExists');
  String get newGroupDialogTitle => _raw('newGroupDialogTitle');
  String get newGroupDialogNameLabel => _raw('newGroupDialogNameLabel');
  String get groupAlreadyExists => _raw('groupAlreadyExists');
  String get groupEmpty => _raw('groupEmpty');
  String get ungrouped => _raw('ungrouped');
  String get groupPickerTitle => _raw('groupPickerTitle');
  String get groupPickerUseThisGroupButton => _raw('groupPickerUseThisGroupButton');
  String get newVaultWarningDialogMessage => _raw('newVaultWarningDialogMessage');
  String get newVaultDialogTitle => _raw('newVaultDialogTitle');
  String get configureVaultDialogTitle => _raw('configureVaultDialogTitle');
  String get vaultDialogLockModeWhenScreenOff => _raw('vaultDialogLockModeWhenScreenOff');
  String get vaultDialogLockTypeLabel => _raw('vaultDialogLockTypeLabel');
  String get patternDialogEnter => _raw('patternDialogEnter');
  String get patternDialogConfirm => _raw('patternDialogConfirm');
  String get pinDialogEnter => _raw('pinDialogEnter');
  String get pinDialogConfirm => _raw('pinDialogConfirm');
  String get passwordDialogEnter => _raw('passwordDialogEnter');
  String get passwordDialogConfirm => _raw('passwordDialogConfirm');
  String get authenticateToConfigureVault => _raw('authenticateToConfigureVault');
  String get authenticateToUnlockVault => _raw('authenticateToUnlockVault');
  String get vaultBinUsageDialogMessage => _raw('vaultBinUsageDialogMessage');
  String get renameAlbumDialogLabel => _raw('renameAlbumDialogLabel');
  String get renameAlbumDialogLabelAlreadyExistsHelper => _raw('renameAlbumDialogLabelAlreadyExistsHelper');
  String get renameTagDialogLabelAlreadyExistsHelper => _raw('renameTagDialogLabelAlreadyExistsHelper');
  String get renameEntrySetPageTitle => _raw('renameEntrySetPageTitle');
  String get renameEntrySetPagePatternFieldLabel => _raw('renameEntrySetPagePatternFieldLabel');
  String get renameEntrySetPageInsertTooltip => _raw('renameEntrySetPageInsertTooltip');
  String get renameEntrySetPagePreviewSectionTitle => _raw('renameEntrySetPagePreviewSectionTitle');
  String get renameProcessorCounter => _raw('renameProcessorCounter');
  String get renameProcessorHash => _raw('renameProcessorHash');
  String get renameProcessorName => _raw('renameProcessorName');
  String deleteSingleAlbumConfirmationDialogMessage(int count) => _plural('deleteSingleAlbumConfirmationDialogMessage', count);
  String deleteMultiAlbumConfirmationDialogMessage(int count) => _plural('deleteMultiAlbumConfirmationDialogMessage', count);
  String get exportEntryDialogFormat => _raw('exportEntryDialogFormat');
  String get exportEntryDialogDimension => _raw('exportEntryDialogDimension');
  String get exportEntryDialogWidth => _raw('exportEntryDialogWidth');
  String get exportEntryDialogHeight => _raw('exportEntryDialogHeight');
  String get exportEntryDialogQuality => _raw('exportEntryDialogQuality');
  String get exportEntryDialogWriteMetadata => _raw('exportEntryDialogWriteMetadata');
  String get renameEntryDialogLabel => _raw('renameEntryDialogLabel');
  String get editEntryDialogCopyFromItem => _raw('editEntryDialogCopyFromItem');
  String get editEntryDialogTargetFieldsHeader => _raw('editEntryDialogTargetFieldsHeader');
  String get editEntryDateDialogTitle => _raw('editEntryDateDialogTitle');
  String get editEntryDateDialogSetCustom => _raw('editEntryDateDialogSetCustom');
  String get editEntryDateDialogCopyField => _raw('editEntryDateDialogCopyField');
  String get editEntryDateDialogExtractFromTitle => _raw('editEntryDateDialogExtractFromTitle');
  String get editEntryDateDialogShift => _raw('editEntryDateDialogShift');
  String get editEntryDateDialogSourceFileModifiedDate => _raw('editEntryDateDialogSourceFileModifiedDate');
  String get durationDialogHours => _raw('durationDialogHours');
  String get durationDialogMinutes => _raw('durationDialogMinutes');
  String get durationDialogSeconds => _raw('durationDialogSeconds');
  String get editEntryLocationDialogTitle => _raw('editEntryLocationDialogTitle');
  String get editEntryLocationDialogSetCustom => _raw('editEntryLocationDialogSetCustom');
  String get editEntryLocationDialogChooseOnMap => _raw('editEntryLocationDialogChooseOnMap');
  String get editEntryLocationDialogImportGpx => _raw('editEntryLocationDialogImportGpx');
  String get editEntryLocationDialogLatitude => _raw('editEntryLocationDialogLatitude');
  String get editEntryLocationDialogLongitude => _raw('editEntryLocationDialogLongitude');
  String get editEntryLocationDialogTimeShift => _raw('editEntryLocationDialogTimeShift');
  String get locationPickerUseThisLocationButton => _raw('locationPickerUseThisLocationButton');
  String get editEntryRatingDialogTitle => _raw('editEntryRatingDialogTitle');
  String get removeEntryMetadataDialogTitle => _raw('removeEntryMetadataDialogTitle');
  String get removeEntryMetadataDialogAll => _raw('removeEntryMetadataDialogAll');
  String get removeEntryMetadataDialogMore => _raw('removeEntryMetadataDialogMore');
  String get removeEntryMetadataMotionPhotoXmpWarningDialogMessage => _raw('removeEntryMetadataMotionPhotoXmpWarningDialogMessage');
  String get videoSpeedDialogLabel => _raw('videoSpeedDialogLabel');
  String get videoStreamSelectionDialogVideo => _raw('videoStreamSelectionDialogVideo');
  String get videoStreamSelectionDialogAudio => _raw('videoStreamSelectionDialogAudio');
  String get videoStreamSelectionDialogText => _raw('videoStreamSelectionDialogText');
  String get videoStreamSelectionDialogOff => _raw('videoStreamSelectionDialogOff');
  String get videoStreamSelectionDialogTrack => _raw('videoStreamSelectionDialogTrack');
  String get videoStreamSelectionDialogNoSelection => _raw('videoStreamSelectionDialogNoSelection');
  String get genericSuccessFeedback => _raw('genericSuccessFeedback');
  String get genericFailureFeedback => _raw('genericFailureFeedback');
  String get genericDangerWarningDialogMessage => _raw('genericDangerWarningDialogMessage');
  String get tooManyItemsErrorDialogMessage => _raw('tooManyItemsErrorDialogMessage');
  String get menuActionConfigureView => _raw('menuActionConfigureView');
  String get menuActionSelect => _raw('menuActionSelect');
  String get menuActionSelectAll => _raw('menuActionSelectAll');
  String get menuActionSelectNone => _raw('menuActionSelectNone');
  String get menuActionMap => _raw('menuActionMap');
  String get menuActionSlideshow => _raw('menuActionSlideshow');
  String get menuActionStats => _raw('menuActionStats');
  String get viewDialogSortSectionTitle => _raw('viewDialogSortSectionTitle');
  String get viewDialogGroupSectionTitle => _raw('viewDialogGroupSectionTitle');
  String get viewDialogLayoutSectionTitle => _raw('viewDialogLayoutSectionTitle');
  String get viewDialogReverseSortOrder => _raw('viewDialogReverseSortOrder');
  String get tileLayoutMosaic => _raw('tileLayoutMosaic');
  String get tileLayoutGrid => _raw('tileLayoutGrid');
  String get tileLayoutList => _raw('tileLayoutList');
  String get tileLayoutCalendar => _raw('tileLayoutCalendar');
  String get castDialogTitle => _raw('castDialogTitle');
  String get coverDialogTabCover => _raw('coverDialogTabCover');
  String get coverDialogTabApp => _raw('coverDialogTabApp');
  String get coverDialogTabColor => _raw('coverDialogTabColor');
  String get appPickDialogTitle => _raw('appPickDialogTitle');
  String get appPickDialogNone => _raw('appPickDialogNone');
  String get aboutPageTitle => _raw('aboutPageTitle');
  String get aboutLinkLicense => _raw('aboutLinkLicense');
  String get aboutLinkPolicy => _raw('aboutLinkPolicy');
  String get aboutBugSectionTitle => _raw('aboutBugSectionTitle');
  String get aboutBugSaveLogInstruction => _raw('aboutBugSaveLogInstruction');
  String get aboutBugReportInstruction => _raw('aboutBugReportInstruction');
  String get aboutBugReportButton => _raw('aboutBugReportButton');
  String get aboutDataUsageSectionTitle => _raw('aboutDataUsageSectionTitle');
  String get aboutDataUsageData => _raw('aboutDataUsageData');
  String get aboutDataUsageCache => _raw('aboutDataUsageCache');
  String get aboutDataUsageDatabase => _raw('aboutDataUsageDatabase');
  String get aboutDataUsageMisc => _raw('aboutDataUsageMisc');
  String get aboutDataUsageInternal => _raw('aboutDataUsageInternal');
  String get aboutDataUsageExternal => _raw('aboutDataUsageExternal');
  String get aboutDataUsageClearCache => _raw('aboutDataUsageClearCache');
  String get aboutCreditsSectionTitle => _raw('aboutCreditsSectionTitle');
  String aboutCreditsWorldAtlas(String link) => _format('aboutCreditsWorldAtlas', {'link': link});
  String get aboutCreditsStateFlags => _raw('aboutCreditsStateFlags');
  String get aboutTranslatorsSectionTitle => _raw('aboutTranslatorsSectionTitle');
  String get aboutLicensesSectionTitle => _raw('aboutLicensesSectionTitle');
  String get aboutLicensesBanner => _raw('aboutLicensesBanner');
  String get aboutLicensesAndroidLibrariesSectionTitle => _raw('aboutLicensesAndroidLibrariesSectionTitle');
  String get aboutLicensesFlutterPluginsSectionTitle => _raw('aboutLicensesFlutterPluginsSectionTitle');
  String get aboutLicensesFlutterPackagesSectionTitle => _raw('aboutLicensesFlutterPackagesSectionTitle');
  String get aboutLicensesDartPackagesSectionTitle => _raw('aboutLicensesDartPackagesSectionTitle');
  String get aboutLicensesShowAllButtonLabel => _raw('aboutLicensesShowAllButtonLabel');
  String get policyPageTitle => _raw('policyPageTitle');
  String get collectionPageTitle => _raw('collectionPageTitle');
  String get collectionPickPageTitle => _raw('collectionPickPageTitle');
  String get collectionSelectPageTitle => _raw('collectionSelectPageTitle');
  String get collectionActionShowLayoutBar => _raw('collectionActionShowLayoutBar');
  String get collectionActionHideLayoutBar => _raw('collectionActionHideLayoutBar');
  String get collectionActionShowTitleSearch => _raw('collectionActionShowTitleSearch');
  String get collectionActionHideTitleSearch => _raw('collectionActionHideTitleSearch');
  String get collectionActionAddDynamicAlbum => _raw('collectionActionAddDynamicAlbum');
  String get collectionActionAddShortcut => _raw('collectionActionAddShortcut');
  String get collectionActionSetHome => _raw('collectionActionSetHome');
  String get collectionActionEmptyBin => _raw('collectionActionEmptyBin');
  String get collectionActionCopy => _raw('collectionActionCopy');
  String get collectionActionMove => _raw('collectionActionMove');
  String get collectionActionRescan => _raw('collectionActionRescan');
  String get collectionActionEdit => _raw('collectionActionEdit');
  String get collectionActionExportGpx => _raw('collectionActionExportGpx');
  String get collectionSearchTitlesHintText => _raw('collectionSearchTitlesHintText');
  String get collectionGroupAlbum => _raw('collectionGroupAlbum');
  String get collectionGroupMonth => _raw('collectionGroupMonth');
  String get collectionGroupDay => _raw('collectionGroupDay');
  String get sectionNone => _raw('sectionNone');
  String get sectionUnknown => _raw('sectionUnknown');
  String get dateToday => _raw('dateToday');
  String get dateYesterday => _raw('dateYesterday');
  String get dateThisMonth => _raw('dateThisMonth');
  String collectionDeleteFailureFeedback(int count) => _plural('collectionDeleteFailureFeedback', count);
  String collectionCopyFailureFeedback(int count) => _plural('collectionCopyFailureFeedback', count);
  String collectionMoveFailureFeedback(int count) => _plural('collectionMoveFailureFeedback', count);
  String collectionRenameFailureFeedback(int count) => _plural('collectionRenameFailureFeedback', count);
  String collectionEditFailureFeedback(int count) => _plural('collectionEditFailureFeedback', count);
  String collectionExportFailureFeedback(int count) => _plural('collectionExportFailureFeedback', count);
  String collectionCopySuccessFeedback(int count) => _plural('collectionCopySuccessFeedback', count);
  String collectionMoveSuccessFeedback(int count) => _plural('collectionMoveSuccessFeedback', count);
  String collectionRenameSuccessFeedback(int count) => _plural('collectionRenameSuccessFeedback', count);
  String collectionEditSuccessFeedback(int count) => _plural('collectionEditSuccessFeedback', count);
  String get collectionEmptyFavourites => _raw('collectionEmptyFavourites');
  String get collectionEmptyVideos => _raw('collectionEmptyVideos');
  String get collectionEmptyImages => _raw('collectionEmptyImages');
  String get collectionEmptyGrantAccessButtonLabel => _raw('collectionEmptyGrantAccessButtonLabel');
  String get collectionSelectSectionTooltip => _raw('collectionSelectSectionTooltip');
  String get collectionDeselectSectionTooltip => _raw('collectionDeselectSectionTooltip');
  String get drawerAboutButton => _raw('drawerAboutButton');
  String get drawerSettingsButton => _raw('drawerSettingsButton');
  String get drawerCollectionAll => _raw('drawerCollectionAll');
  String get drawerCollectionFavourites => _raw('drawerCollectionFavourites');
  String get drawerCollectionImages => _raw('drawerCollectionImages');
  String get drawerCollectionVideos => _raw('drawerCollectionVideos');
  String get drawerCollectionAnimated => _raw('drawerCollectionAnimated');
  String get drawerCollectionMotionPhotos => _raw('drawerCollectionMotionPhotos');
  String get drawerCollectionPanoramas => _raw('drawerCollectionPanoramas');
  String get drawerCollectionRaws => _raw('drawerCollectionRaws');
  String get drawerCollectionSlowMotionVideos => _raw('drawerCollectionSlowMotionVideos');
  String get drawerCollectionSphericalVideos => _raw('drawerCollectionSphericalVideos');
  String get drawerAlbumPage => _raw('drawerAlbumPage');
  String get drawerCountryPage => _raw('drawerCountryPage');
  String get drawerPlacePage => _raw('drawerPlacePage');
  String get drawerTagPage => _raw('drawerTagPage');
  String get sortByDate => _raw('sortByDate');
  String get sortByName => _raw('sortByName');
  String get sortByItemCount => _raw('sortByItemCount');
  String get sortBySize => _raw('sortBySize');
  String get sortByAlbumFileName => _raw('sortByAlbumFileName');
  String get sortByRating => _raw('sortByRating');
  String get sortByDuration => _raw('sortByDuration');
  String get sortByPath => _raw('sortByPath');
  String get sortRandomly => _raw('sortRandomly');
  String get sortOrderNewestFirst => _raw('sortOrderNewestFirst');
  String get sortOrderOldestFirst => _raw('sortOrderOldestFirst');
  String get sortOrderAtoZ => _raw('sortOrderAtoZ');
  String get sortOrderZtoA => _raw('sortOrderZtoA');
  String get sortOrderHighestFirst => _raw('sortOrderHighestFirst');
  String get sortOrderLowestFirst => _raw('sortOrderLowestFirst');
  String get sortOrderLargestFirst => _raw('sortOrderLargestFirst');
  String get sortOrderSmallestFirst => _raw('sortOrderSmallestFirst');
  String get sortOrderShortestFirst => _raw('sortOrderShortestFirst');
  String get sortOrderLongestFirst => _raw('sortOrderLongestFirst');
  String get albumGroupTier => _raw('albumGroupTier');
  String get albumGroupType => _raw('albumGroupType');
  String get albumGroupVolume => _raw('albumGroupVolume');
  String get albumMimeTypeMixed => _raw('albumMimeTypeMixed');
  String get albumPickPageTitleCopy => _raw('albumPickPageTitleCopy');
  String get albumPickPageTitleExport => _raw('albumPickPageTitleExport');
  String get albumPickPageTitleMove => _raw('albumPickPageTitleMove');
  String get albumPickPageTitlePick => _raw('albumPickPageTitlePick');
  String get albumCamera => _raw('albumCamera');
  String get albumDownload => _raw('albumDownload');
  String get albumScreenshots => _raw('albumScreenshots');
  String get albumScreenRecordings => _raw('albumScreenRecordings');
  String get albumVideoCaptures => _raw('albumVideoCaptures');
  String get albumPageTitle => _raw('albumPageTitle');
  String get albumEmpty => _raw('albumEmpty');
  String get createAlbumButtonLabel => _raw('createAlbumButtonLabel');
  String get newFilterBanner => _raw('newFilterBanner');
  String get countryPageTitle => _raw('countryPageTitle');
  String get countryEmpty => _raw('countryEmpty');
  String get statePageTitle => _raw('statePageTitle');
  String get stateEmpty => _raw('stateEmpty');
  String get placePageTitle => _raw('placePageTitle');
  String get placeEmpty => _raw('placeEmpty');
  String get tagPageTitle => _raw('tagPageTitle');
  String get tagEmpty => _raw('tagEmpty');
  String get tagPickPageTitle => _raw('tagPickPageTitle');
  String get binPageTitle => _raw('binPageTitle');
  String get explorerPageTitle => _raw('explorerPageTitle');
  String get explorerActionSelectStorageVolume => _raw('explorerActionSelectStorageVolume');
  String get selectStorageVolumeDialogTitle => _raw('selectStorageVolumeDialogTitle');
  String get searchCollectionFieldHint => _raw('searchCollectionFieldHint');
  String get searchRecentSectionTitle => _raw('searchRecentSectionTitle');
  String get searchDateSectionTitle => _raw('searchDateSectionTitle');
  String get searchFormatSectionTitle => _raw('searchFormatSectionTitle');
  String get searchAlbumsSectionTitle => _raw('searchAlbumsSectionTitle');
  String get searchCountriesSectionTitle => _raw('searchCountriesSectionTitle');
  String get searchStatesSectionTitle => _raw('searchStatesSectionTitle');
  String get searchPlacesSectionTitle => _raw('searchPlacesSectionTitle');
  String get searchTagsSectionTitle => _raw('searchTagsSectionTitle');
  String get searchRatingSectionTitle => _raw('searchRatingSectionTitle');
  String get searchMetadataSectionTitle => _raw('searchMetadataSectionTitle');
  String get searchCredentialsSectionTitle => _raw('searchCredentialsSectionTitle');
  String get settingsPageTitle => _raw('settingsPageTitle');
  String get settingsSystemDefault => _raw('settingsSystemDefault');
  String get settingsDefault => _raw('settingsDefault');
  String get settingsDisabled => _raw('settingsDisabled');
  String get settingsEnabled => _raw('settingsEnabled');
  String get settingsForced => _raw('settingsForced');
  String get settingsAskEverytime => _raw('settingsAskEverytime');
  String get settingsModificationWarningDialogMessage => _raw('settingsModificationWarningDialogMessage');
  String get settingsSearchFieldLabel => _raw('settingsSearchFieldLabel');
  String get settingsSearchEmpty => _raw('settingsSearchEmpty');
  String get settingsActionExport => _raw('settingsActionExport');
  String get settingsActionExportDialogTitle => _raw('settingsActionExportDialogTitle');
  String get settingsActionImport => _raw('settingsActionImport');
  String get settingsActionImportDialogTitle => _raw('settingsActionImportDialogTitle');
  String get appExportCovers => _raw('appExportCovers');
  String get appExportDynamicAlbums => _raw('appExportDynamicAlbums');
  String get appExportFavourites => _raw('appExportFavourites');
  String get appExportSettings => _raw('appExportSettings');
  String get settingsNavigationSectionTitle => _raw('settingsNavigationSectionTitle');
  String get settingsHomeTile => _raw('settingsHomeTile');
  String get settingsHomeDialogTitle => _raw('settingsHomeDialogTitle');
  String get setHomeCustom => _raw('setHomeCustom');
  String get settingsKeepScreenOnTile => _raw('settingsKeepScreenOnTile');
  String get settingsKeepScreenOnDialogTitle => _raw('settingsKeepScreenOnDialogTitle');
  String get settingsDoubleBackExit => _raw('settingsDoubleBackExit');
  String get settingsConfirmationTile => _raw('settingsConfirmationTile');
  String get settingsConfirmationDialogTitle => _raw('settingsConfirmationDialogTitle');
  String get settingsConfirmationBeforeDeleteItems => _raw('settingsConfirmationBeforeDeleteItems');
  String get settingsConfirmationBeforeMoveToBinItems => _raw('settingsConfirmationBeforeMoveToBinItems');
  String get settingsConfirmationAfterMoveToBinItems => _raw('settingsConfirmationAfterMoveToBinItems');
  String get settingsConfirmationVaultDataLoss => _raw('settingsConfirmationVaultDataLoss');
  String get settingsNavigationDrawerTile => _raw('settingsNavigationDrawerTile');
  String get settingsNavigationDrawerEditorPageTitle => _raw('settingsNavigationDrawerEditorPageTitle');
  String get settingsNavigationDrawerBanner => _raw('settingsNavigationDrawerBanner');
  String get settingsNavigationDrawerTabTypes => _raw('settingsNavigationDrawerTabTypes');
  String get settingsNavigationDrawerTabAlbums => _raw('settingsNavigationDrawerTabAlbums');
  String get settingsNavigationDrawerTabPages => _raw('settingsNavigationDrawerTabPages');
  String get settingsNavigationDrawerAddAlbum => _raw('settingsNavigationDrawerAddAlbum');
  String get settingsNavigationBottomActionsTile => _raw('settingsNavigationBottomActionsTile');
  String get settingsNavigationBottomActionEditorPageTitle => _raw('settingsNavigationBottomActionEditorPageTitle');
  String get settingsNavigationBottomActionEditorBanner => _raw('settingsNavigationBottomActionEditorBanner');
  String get settingsThumbnailSectionTitle => _raw('settingsThumbnailSectionTitle');
  String get settingsThumbnailOverlayTile => _raw('settingsThumbnailOverlayTile');
  String get settingsThumbnailOverlayPageTitle => _raw('settingsThumbnailOverlayPageTitle');
  String get settingsThumbnailShowCredentialValidity => _raw('settingsThumbnailShowCredentialValidity');
  String get settingsThumbnailShowHdrIcon => _raw('settingsThumbnailShowHdrIcon');
  String get settingsThumbnailShowFavouriteIcon => _raw('settingsThumbnailShowFavouriteIcon');
  String get settingsThumbnailShowTagIcon => _raw('settingsThumbnailShowTagIcon');
  String get settingsThumbnailShowLocationIcon => _raw('settingsThumbnailShowLocationIcon');
  String get settingsThumbnailShowMotionPhotoIcon => _raw('settingsThumbnailShowMotionPhotoIcon');
  String get settingsThumbnailShowRating => _raw('settingsThumbnailShowRating');
  String get settingsThumbnailShowRawIcon => _raw('settingsThumbnailShowRawIcon');
  String get settingsThumbnailShowFormat => _raw('settingsThumbnailShowFormat');
  String get settingsThumbnailShowVideoDuration => _raw('settingsThumbnailShowVideoDuration');
  String get settingsCollectionQuickActionsTile => _raw('settingsCollectionQuickActionsTile');
  String get settingsCollectionQuickActionEditorPageTitle => _raw('settingsCollectionQuickActionEditorPageTitle');
  String get settingsCollectionQuickActionTabBrowsing => _raw('settingsCollectionQuickActionTabBrowsing');
  String get settingsCollectionQuickActionTabSelecting => _raw('settingsCollectionQuickActionTabSelecting');
  String get settingsCollectionBrowsingQuickActionEditorBanner => _raw('settingsCollectionBrowsingQuickActionEditorBanner');
  String get settingsCollectionSelectionQuickActionEditorBanner => _raw('settingsCollectionSelectionQuickActionEditorBanner');
  String get settingsCollectionBurstPatternsTile => _raw('settingsCollectionBurstPatternsTile');
  String get settingsCollectionBurstPatternsNone => _raw('settingsCollectionBurstPatternsNone');
  String get settingsViewerSectionTitle => _raw('settingsViewerSectionTitle');
  String get settingsViewerGestureSideTapNext => _raw('settingsViewerGestureSideTapNext');
  String get settingsViewerUseCutout => _raw('settingsViewerUseCutout');
  String get settingsViewerMaximumBrightness => _raw('settingsViewerMaximumBrightness');
  String get settingsMotionPhotoAutoPlay => _raw('settingsMotionPhotoAutoPlay');
  String get settingsImageBackground => _raw('settingsImageBackground');
  String get settingsViewerQuickActionsTile => _raw('settingsViewerQuickActionsTile');
  String get settingsViewerQuickActionEditorPageTitle => _raw('settingsViewerQuickActionEditorPageTitle');
  String get settingsViewerQuickActionEditorBanner => _raw('settingsViewerQuickActionEditorBanner');
  String get settingsViewerQuickActionEditorDisplayedButtonsSectionTitle => _raw('settingsViewerQuickActionEditorDisplayedButtonsSectionTitle');
  String get settingsViewerQuickActionEditorAvailableButtonsSectionTitle => _raw('settingsViewerQuickActionEditorAvailableButtonsSectionTitle');
  String get settingsViewerQuickActionEmpty => _raw('settingsViewerQuickActionEmpty');
  String get settingsViewerOverlayTile => _raw('settingsViewerOverlayTile');
  String get settingsViewerOverlayPageTitle => _raw('settingsViewerOverlayPageTitle');
  String get settingsViewerShowOverlayOnOpening => _raw('settingsViewerShowOverlayOnOpening');
  String get settingsViewerShowHistogram => _raw('settingsViewerShowHistogram');
  String get settingsViewerShowMinimap => _raw('settingsViewerShowMinimap');
  String get settingsViewerShowZoomLevel => _raw('settingsViewerShowZoomLevel');
  String get settingsViewerShowInformation => _raw('settingsViewerShowInformation');
  String get settingsViewerShowInformationSubtitle => _raw('settingsViewerShowInformationSubtitle');
  String get settingsViewerShowRatingTags => _raw('settingsViewerShowRatingTags');
  String get settingsViewerShowShootingDetails => _raw('settingsViewerShowShootingDetails');
  String get settingsViewerShowDescription => _raw('settingsViewerShowDescription');
  String get settingsViewerShowOverlayThumbnails => _raw('settingsViewerShowOverlayThumbnails');
  String get settingsViewerEnableOverlayBlurEffect => _raw('settingsViewerEnableOverlayBlurEffect');
  String get settingsViewerSlideshowTile => _raw('settingsViewerSlideshowTile');
  String get settingsViewerSlideshowPageTitle => _raw('settingsViewerSlideshowPageTitle');
  String get settingsSlideshowRepeat => _raw('settingsSlideshowRepeat');
  String get settingsSlideshowShuffle => _raw('settingsSlideshowShuffle');
  String get settingsSlideshowFillScreen => _raw('settingsSlideshowFillScreen');
  String get settingsSlideshowAnimatedZoomEffect => _raw('settingsSlideshowAnimatedZoomEffect');
  String get settingsSlideshowTransitionTile => _raw('settingsSlideshowTransitionTile');
  String get settingsSlideshowIntervalTile => _raw('settingsSlideshowIntervalTile');
  String get settingsSlideshowVideoPlaybackTile => _raw('settingsSlideshowVideoPlaybackTile');
  String get settingsSlideshowVideoPlaybackDialogTitle => _raw('settingsSlideshowVideoPlaybackDialogTitle');
  String get settingsVideoPageTitle => _raw('settingsVideoPageTitle');
  String get settingsVideoSectionTitle => _raw('settingsVideoSectionTitle');
  String get settingsVideoShowVideos => _raw('settingsVideoShowVideos');
  String get settingsVideoPlaybackTile => _raw('settingsVideoPlaybackTile');
  String get settingsVideoPlaybackPageTitle => _raw('settingsVideoPlaybackPageTitle');
  String get settingsVideoEnableHardwareAcceleration => _raw('settingsVideoEnableHardwareAcceleration');
  String get settingsVideoAutoPlay => _raw('settingsVideoAutoPlay');
  String get settingsVideoLoopModeTile => _raw('settingsVideoLoopModeTile');
  String get settingsVideoLoopModeDialogTitle => _raw('settingsVideoLoopModeDialogTitle');
  String get settingsVideoResumptionModeTile => _raw('settingsVideoResumptionModeTile');
  String get settingsVideoResumptionModeDialogTitle => _raw('settingsVideoResumptionModeDialogTitle');
  String get settingsVideoBackgroundMode => _raw('settingsVideoBackgroundMode');
  String get settingsVideoBackgroundModeDialogTitle => _raw('settingsVideoBackgroundModeDialogTitle');
  String get settingsVideoThumbnailMethods => _raw('settingsVideoThumbnailMethods');
  String get settingsVideoControlsTile => _raw('settingsVideoControlsTile');
  String get settingsVideoControlsPageTitle => _raw('settingsVideoControlsPageTitle');
  String get settingsVideoButtonsTile => _raw('settingsVideoButtonsTile');
  String get settingsVideoGestureDoubleTapTogglePlay => _raw('settingsVideoGestureDoubleTapTogglePlay');
  String get settingsVideoGestureSideDoubleTapSeek => _raw('settingsVideoGestureSideDoubleTapSeek');
  String get settingsVideoGestureVerticalDragBrightnessVolume => _raw('settingsVideoGestureVerticalDragBrightnessVolume');
  String get settingsSubtitleThemeTile => _raw('settingsSubtitleThemeTile');
  String get settingsSubtitleThemePageTitle => _raw('settingsSubtitleThemePageTitle');
  String get settingsSubtitleThemeSample => _raw('settingsSubtitleThemeSample');
  String get settingsSubtitleThemeTextAlignmentTile => _raw('settingsSubtitleThemeTextAlignmentTile');
  String get settingsSubtitleThemeTextAlignmentDialogTitle => _raw('settingsSubtitleThemeTextAlignmentDialogTitle');
  String get settingsSubtitleThemeTextPositionTile => _raw('settingsSubtitleThemeTextPositionTile');
  String get settingsSubtitleThemeTextPositionDialogTitle => _raw('settingsSubtitleThemeTextPositionDialogTitle');
  String get settingsSubtitleThemeTextSize => _raw('settingsSubtitleThemeTextSize');
  String get settingsSubtitleThemeShowOutline => _raw('settingsSubtitleThemeShowOutline');
  String get settingsSubtitleThemeTextColor => _raw('settingsSubtitleThemeTextColor');
  String get settingsSubtitleThemeTextOpacity => _raw('settingsSubtitleThemeTextOpacity');
  String get settingsSubtitleThemeBackgroundColor => _raw('settingsSubtitleThemeBackgroundColor');
  String get settingsSubtitleThemeBackgroundOpacity => _raw('settingsSubtitleThemeBackgroundOpacity');
  String get settingsSubtitleThemeTextAlignmentLeft => _raw('settingsSubtitleThemeTextAlignmentLeft');
  String get settingsSubtitleThemeTextAlignmentCenter => _raw('settingsSubtitleThemeTextAlignmentCenter');
  String get settingsSubtitleThemeTextAlignmentRight => _raw('settingsSubtitleThemeTextAlignmentRight');
  String get settingsPrivacySectionTitle => _raw('settingsPrivacySectionTitle');
  String get settingsAllowInstalledAppAccess => _raw('settingsAllowInstalledAppAccess');
  String get settingsAllowInstalledAppAccessSubtitle => _raw('settingsAllowInstalledAppAccessSubtitle');
  String get settingsAllowErrorReporting => _raw('settingsAllowErrorReporting');
  String get settingsAutoExportSettings => _raw('settingsAutoExportSettings');
  String get settingsSaveSearchHistory => _raw('settingsSaveSearchHistory');
  String get settingsEnableBin => _raw('settingsEnableBin');
  String get settingsEnableBinSubtitle => _raw('settingsEnableBinSubtitle');
  String get settingsDisablingBinWarningDialogMessage => _raw('settingsDisablingBinWarningDialogMessage');
  String get settingsAllowMediaManagement => _raw('settingsAllowMediaManagement');
  String get settingsAllowNotifications => _raw('settingsAllowNotifications');
  String get settingsPermissionsTile => _raw('settingsPermissionsTile');
  String get settingsPermissionsPageTitle => _raw('settingsPermissionsPageTitle');
  String get settingsHiddenItemsTile => _raw('settingsHiddenItemsTile');
  String get settingsHiddenItemsPageTitle => _raw('settingsHiddenItemsPageTitle');
  String get settingsHiddenFiltersBanner => _raw('settingsHiddenFiltersBanner');
  String get settingsHiddenFiltersEmpty => _raw('settingsHiddenFiltersEmpty');
  String get settingsStorageAccessTile => _raw('settingsStorageAccessTile');
  String get settingsStorageAccessPageTitle => _raw('settingsStorageAccessPageTitle');
  String get settingsStorageAccessBanner => _raw('settingsStorageAccessBanner');
  String get settingsStorageAccessEmpty => _raw('settingsStorageAccessEmpty');
  String get settingsStorageAccessRevokeTooltip => _raw('settingsStorageAccessRevokeTooltip');
  String get settingsAccessibilitySectionTitle => _raw('settingsAccessibilitySectionTitle');
  String get settingsRemoveAnimationsTile => _raw('settingsRemoveAnimationsTile');
  String get settingsRemoveAnimationsDialogTitle => _raw('settingsRemoveAnimationsDialogTitle');
  String get settingsTimeToTakeActionTile => _raw('settingsTimeToTakeActionTile');
  String get settingsAccessibilityShowPinchGestureAlternatives => _raw('settingsAccessibilityShowPinchGestureAlternatives');
  String get settingsDisplaySectionTitle => _raw('settingsDisplaySectionTitle');
  String get settingsThemeBrightnessTile => _raw('settingsThemeBrightnessTile');
  String get settingsThemeBrightnessDialogTitle => _raw('settingsThemeBrightnessDialogTitle');
  String get settingsThemeColorHighlights => _raw('settingsThemeColorHighlights');
  String get settingsThemeEnableDynamicColor => _raw('settingsThemeEnableDynamicColor');
  String get settingsDisplayRefreshRateModeTile => _raw('settingsDisplayRefreshRateModeTile');
  String get settingsDisplayRefreshRateModeDialogTitle => _raw('settingsDisplayRefreshRateModeDialogTitle');
  String get settingsDisplayUseTvInterface => _raw('settingsDisplayUseTvInterface');
  String get settingsLanguageSectionTitle => _raw('settingsLanguageSectionTitle');
  String get settingsLanguageTile => _raw('settingsLanguageTile');
  String get settingsLanguagePageTitle => _raw('settingsLanguagePageTitle');
  String get settingsCalendarTile => _raw('settingsCalendarTile');
  String get settingsCoordinateFormatTile => _raw('settingsCoordinateFormatTile');
  String get settingsCoordinateFormatDialogTitle => _raw('settingsCoordinateFormatDialogTitle');
  String get settingsUnitSystemTile => _raw('settingsUnitSystemTile');
  String get settingsUnitSystemDialogTitle => _raw('settingsUnitSystemDialogTitle');
  String get settingsForceWesternArabicNumeralsTile => _raw('settingsForceWesternArabicNumeralsTile');
  String get settingsScreenSaverPageTitle => _raw('settingsScreenSaverPageTitle');
  String get settingsWidgetPageTitle => _raw('settingsWidgetPageTitle');
  String get settingsWidgetShowOutline => _raw('settingsWidgetShowOutline');
  String get settingsWidgetOpenPage => _raw('settingsWidgetOpenPage');
  String get settingsWidgetDisplayedItem => _raw('settingsWidgetDisplayedItem');
  String get settingsCollectionTile => _raw('settingsCollectionTile');
  String get statsPageTitle => _raw('statsPageTitle');
  String statsWithGps(int count) => _plural('statsWithGps', count);
  String get statsTopCountriesSectionTitle => _raw('statsTopCountriesSectionTitle');
  String get statsTopStatesSectionTitle => _raw('statsTopStatesSectionTitle');
  String get statsTopPlacesSectionTitle => _raw('statsTopPlacesSectionTitle');
  String get statsTopTagsSectionTitle => _raw('statsTopTagsSectionTitle');
  String get statsTopAlbumsSectionTitle => _raw('statsTopAlbumsSectionTitle');
  String get viewerOpenPanoramaButtonLabel => _raw('viewerOpenPanoramaButtonLabel');
  String get viewerSetWallpaperButtonLabel => _raw('viewerSetWallpaperButtonLabel');
  String get viewerErrorUnknown => _raw('viewerErrorUnknown');
  String get viewerErrorDoesNotExist => _raw('viewerErrorDoesNotExist');
  String get viewerInfoPageTitle => _raw('viewerInfoPageTitle');
  String get viewerInfoBackToViewerTooltip => _raw('viewerInfoBackToViewerTooltip');
  String get viewerInfoUnknown => _raw('viewerInfoUnknown');
  String get viewerInfoLabelDescription => _raw('viewerInfoLabelDescription');
  String get viewerInfoLabelTitle => _raw('viewerInfoLabelTitle');
  String get viewerInfoLabelDate => _raw('viewerInfoLabelDate');
  String get viewerInfoLabelResolution => _raw('viewerInfoLabelResolution');
  String get viewerInfoLabelSize => _raw('viewerInfoLabelSize');
  String get viewerInfoLabelUri => _raw('viewerInfoLabelUri');
  String get viewerInfoLabelPath => _raw('viewerInfoLabelPath');
  String get viewerInfoLabelDuration => _raw('viewerInfoLabelDuration');
  String get viewerInfoLabelOwner => _raw('viewerInfoLabelOwner');
  String get viewerInfoLabelCoordinates => _raw('viewerInfoLabelCoordinates');
  String get viewerInfoLabelAddress => _raw('viewerInfoLabelAddress');
  String get mapStyleDialogTitle => _raw('mapStyleDialogTitle');
  String get mapStyleDialogAddStyle => _raw('mapStyleDialogAddStyle');
  String get mapStyleTooltip => _raw('mapStyleTooltip');
  String get mapStyleEditorDialogName => _raw('mapStyleEditorDialogName');
  String get mapStyleEditorDialogUrl => _raw('mapStyleEditorDialogUrl');
  String get mapStyleEditorDialogSubdomains => _raw('mapStyleEditorDialogSubdomains');
  String get mapStyleEditorDialogUserAgent => _raw('mapStyleEditorDialogUserAgent');
  String get mapZoomInTooltip => _raw('mapZoomInTooltip');
  String get mapZoomOutTooltip => _raw('mapZoomOutTooltip');
  String get mapShowItemTracks => _raw('mapShowItemTracks');
  String get mapHideItemTracks => _raw('mapHideItemTracks');
  String get mapPointNorthUpTooltip => _raw('mapPointNorthUpTooltip');
  String get mapAttributionOsmData => _raw('mapAttributionOsmData');
  String get mapAttributionOsmLiberty => _raw('mapAttributionOsmLiberty');
  String get mapAttributionOpenTopoMap => _raw('mapAttributionOpenTopoMap');
  String get mapAttributionOsmHot => _raw('mapAttributionOsmHot');
  String get mapAttributionStamen => _raw('mapAttributionStamen');
  String get openMapPageTooltip => _raw('openMapPageTooltip');
  String get mapEmptyRegion => _raw('mapEmptyRegion');
  String get viewerInfoOpenEmbeddedFailureFeedback => _raw('viewerInfoOpenEmbeddedFailureFeedback');
  String get viewerInfoOpenLinkText => _raw('viewerInfoOpenLinkText');
  String get viewerInfoViewXmlLinkText => _raw('viewerInfoViewXmlLinkText');
  String get viewerInfoSearchFieldLabel => _raw('viewerInfoSearchFieldLabel');
  String get viewerInfoSearchEmpty => _raw('viewerInfoSearchEmpty');
  String get viewerInfoSearchSuggestionDate => _raw('viewerInfoSearchSuggestionDate');
  String get viewerInfoSearchSuggestionDescription => _raw('viewerInfoSearchSuggestionDescription');
  String get viewerInfoSearchSuggestionDimensions => _raw('viewerInfoSearchSuggestionDimensions');
  String get viewerInfoSearchSuggestionResolution => _raw('viewerInfoSearchSuggestionResolution');
  String get viewerInfoSearchSuggestionRights => _raw('viewerInfoSearchSuggestionRights');
  String get wallpaperUseScrollEffect => _raw('wallpaperUseScrollEffect');
  String get tagEditorPageTitle => _raw('tagEditorPageTitle');
  String get tagEditorPageNewTagFieldLabel => _raw('tagEditorPageNewTagFieldLabel');
  String get tagEditorPageAddTagTooltip => _raw('tagEditorPageAddTagTooltip');
  String get tagEditorSectionRecent => _raw('tagEditorSectionRecent');
  String get tagEditorSectionPlaceholders => _raw('tagEditorSectionPlaceholders');
  String get tagEditorDiscardDialogMessage => _raw('tagEditorDiscardDialogMessage');
  String get tagPlaceholderCountry => _raw('tagPlaceholderCountry');
  String get tagPlaceholderState => _raw('tagPlaceholderState');
  String get tagPlaceholderPlace => _raw('tagPlaceholderPlace');
  String get panoramaEnableSensorControl => _raw('panoramaEnableSensorControl');
  String get panoramaDisableSensorControl => _raw('panoramaDisableSensorControl');
  String get sourceViewerPageTitle => _raw('sourceViewerPageTitle');
  String get settingsAppPermissionsSectionTitle => _raw('settingsAppPermissionsSectionTitle');
  String get settingsPermissionGranted => _raw('settingsPermissionGranted');
  String get settingsPermissionDenied => _raw('settingsPermissionDenied');
  String get settingsPermissionManageFilesTitle => _raw('settingsPermissionManageFilesTitle');
  String get settingsPermissionManageFilesSubtitle => _raw('settingsPermissionManageFilesSubtitle');
  String get settingsPermissionManageMediaTitle => _raw('settingsPermissionManageMediaTitle');
  String get settingsPermissionManageMediaSubtitle => _raw('settingsPermissionManageMediaSubtitle');
  String get settingsPermissionMediaAccessTitle => _raw('settingsPermissionMediaAccessTitle');
  String get settingsPermissionMediaAccessSubtitle => _raw('settingsPermissionMediaAccessSubtitle');
  String get settingsPermissionMediaLocationTitle => _raw('settingsPermissionMediaLocationTitle');
  String get settingsPermissionMediaLocationSubtitle => _raw('settingsPermissionMediaLocationSubtitle');
  String get settingsPermissionNotificationsTitle => _raw('settingsPermissionNotificationsTitle');
  String get settingsPermissionNotificationsSubtitle => _raw('settingsPermissionNotificationsSubtitle');
}

class AppLocalizationsEn extends AppLocalizations {
  new() : super('en', _defaultEnStrings, _defaultEnStrings);

  static const Map<String, String> _defaultEnStrings = <String, String>{
    'appName': 'Gallery',
    'coordinateDms': '{coordinate} {direction}',
    'coordinateDmsNorth': 'N',
    'coordinateDmsSouth': 'S',
    'coordinateDmsEast': 'E',
    'coordinateDmsWest': 'W',
  };
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  if (locale.languageCode == 'id') {
    return AppLocalizations('id', AppLocalizationsEn._defaultEnStrings, AppLocalizationsEn._defaultEnStrings);
  }
  return AppLocalizationsEn();
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const new();

  static Map<String, String>? _cachedEn;

  Future<Map<String, String>> _loadJson(String code) async {
    final raw = await rootBundle.loadString('lib/locale/$code.json');
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    final result = <String, String>{};
    for (final entry in decoded.entries) {
      result[entry.key] = '${entry.value}';
    }
    return result;
  }

  @override
  Future<AppLocalizations> load(Locale locale) async {
    final enStrings = _cachedEn ??= await _loadJson('en');
    if (locale.languageCode == 'id') {
      final idStrings = await _loadJson('id');
      return AppLocalizations('id', idStrings, enStrings);
    }
    return AppLocalizations('en', enStrings, enStrings);
  }

  @override
  bool isSupported(Locale locale) {
    if (locale.languageCode == 'en') {
      return true;
    }
    if (locale.languageCode == 'id') {
      return true;
    }
    return false;
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}
