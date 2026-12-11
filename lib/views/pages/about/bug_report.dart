import 'dart:convert';
import 'dart:io';

import 'package:gallery/config/app_flavor.dart';
import 'package:gallery/app/utils/locale/app_locale.dart';
import 'package:gallery/app/utils/locale/intl.dart';
import 'package:gallery/app/models/device.dart';
import 'package:gallery/app/models/settings/settings.dart';
import 'package:gallery/app/models/source/collection_source.dart';
import 'package:gallery/config/ref/mime_types.dart';
import 'package:gallery/app/services/common/services.dart';
import 'package:gallery/app/services/device_service.dart';
import 'package:gallery/config/theme/colors.dart';
import 'package:gallery/config/theme/durations.dart';
import 'package:gallery/config/theme/format.dart';
import 'package:gallery/config/theme/styles.dart';
import 'package:gallery/app/utils/file_utils.dart';
import 'package:gallery/views/pages/about/app_ref.dart';
import 'package:gallery/views/layouts/main_layout.dart';
import 'package:gallery/views/components/common/action_mixins/feedback.dart';
import 'package:gallery/views/components/common/extensions/build_context.dart';
import 'package:gallery/views/components/common/identity/filter_chip.dart';
import 'package:gallery/views/components/common/identity/buttons/outlined_button.dart';
import 'package:gallery/views/pages/settings/app_export/items.dart';
import 'package:model/model.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/services.dart';
import 'package:flutter_displaymode/flutter_displaymode.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class const BugReport({super.key}) extends StatefulWidget {
  @override
  State<BugReport> createState() => _BugReportState();
}

class _BugReportState extends State<BugReport> {
  bool _showInstructions = false;

  @override
  Widget build(BuildContext context) {
    final animationDuration = context.select<DurationsData, Duration>((v) => v.expansionTileAnimation);
    return ExpansionPanelList(
      expansionCallback: (index, isExpanded) {
        setState(() => _showInstructions = isExpanded);
      },
      animationDuration: animationDuration,
      expandedHeaderPadding: EdgeInsets.zero,
      elevation: 0,
      children: [
        ExpansionPanel(
          headerBuilder: (context, isExpanded) => ConstrainedBox(
            constraints: const BoxConstraints(minHeight: kMinInteractiveDimension),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              alignment: .centerStart,
              child: Text(
                context.l10n.aboutBugSectionTitle,
                style: AStyles.sectionTitleStyle(context.knownLocale),
              ),
            ),
          ),
          body: const BugReportContent(),
          isExpanded: _showInstructions,
          canTapOnHeader: true,
          backgroundColor: Colors.transparent,
        ),
      ],
    );
  }
}

class const BugReportContent({super.key}) extends StatefulWidget {
  @override
  State<BugReportContent> createState() => _BugReportContentState();
}

class _BugReportContentState extends State<BugReportContent> with FeedbackMixin {
  late Future<String> _infoLoader;
  static String get bugReportUrl => '${AppReference.docsBase}/issues/new?labels=type%3Abug&template=bug_report.yml';

  @override
  void initState() {
    super.initState();
    _infoLoader = _getEnvironmentInfo(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: .start,
        children: [
          _buildStep(1, l10n.aboutBugSaveLogInstruction, l10n.saveTooltip, _saveLogs),
          _buildStep(2, l10n.aboutBugReportInstruction, l10n.aboutBugReportButton, _goToGithub),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Widget _buildStep(int step, String text, String buttonText, VoidCallback onPressed) {
    final isMonochrome = settings.themeColorMode == GalleryThemeColorMode.monochrome;
    final stepCountFormatter = settings.galleryLocale.decimalNumberFormat();
    final Color colorValue;
    if (isMonochrome) {
      colorValue = context.select<GalleryColorsData, Color>((v) => v.neutral);
    } else {
      colorValue = Theme.of(context).colorScheme.primary;
    }
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              border: Border.fromBorderSide(
                BorderSide(
                  color: colorValue,
                  width: GalleryFilterChip.outlineWidth,
                ),
              ),
              shape: BoxShape.circle,
            ),
            child: Text(stepCountFormatter.format(step)),
          ),
          const SizedBox(width: 8),
          Expanded(child: Text(text)),
          const SizedBox(width: 8),
          GalleryOutlinedButton(
            label: buttonText,
            onPressed: onPressed,
          ),
        ],
      ),
    );
  }

  static Future<String> _getEnvironmentInfo(BuildContext context) async {
    final flavor = context.read<AppFlavor>().toString().split('.')[1];
    final packageInfo = await deviceService.getPackageInfo();
    final androidInfo = await deviceService.getAndroidInfo();
    final mpc = await deviceService.getMediaPerformanceClass();
    final viewPhysicalSize = View.of(context).physicalSize;
    final activeDisplayMode = await FlutterDisplayMode.active;
    final supportedDisplayModes = await FlutterDisplayMode.supported;

    final ram = await deviceService.getRamSizes(<MemorySizeType>{.total});
    final heap = await deviceService.getHeapSizes(<MemorySizeType>{.max});
    final ramTotal = formatFileSize(GalleryLocale.ascii, ram[MemorySizeType.total] ?? 0);
    final heapMax = formatFileSize(GalleryLocale.ascii, heap[MemorySizeType.max] ?? 0);
    final memoryClasses = await deviceService.getMemoryClasses();
    final normalMemoryClass = memoryClasses['normal'];
    final largeMemoryClass = memoryClasses['large'];

    final supportsHdr = await windowService.supportsHdr();
    final supportsWideGamut = await windowService.supportsWideGamut();
    final crossWindowBlurEnabled = await windowService.isCrossWindowBlurEnabled();

    final connections = await Connectivity().checkConnectivity();
    final storageVolumes = await storageService.getStorageVolumes();
    final safGrants = await storagePermissionService.getSafGrantedDirectories();

    final source = context.read<CollectionSource>();
    final entryCount = source.allEntries.length;
    final albumCount = source.rawAlbums.length;
    final tagCount = source.sortedTags.length;

    final nowLocal = DateTime.now();
    final String conditionalValue;
    if (mobileServices.isServiceAvailable) {
      conditionalValue = 'ready';
    } else {
      conditionalValue = 'not available';
    }
    return [
      'Gallery: ${device.packageVersion}-$flavor, build ${packageInfo.buildNumber}, package=${device.packageName}, installer=${packageInfo.installerStore}',
      'Flutter: ${FlutterVersion.channel} ${FlutterVersion.version}',
      'Android: ${androidInfo.version.release}, API ${androidInfo.version.sdkInt}, MPC $mpc, build: ${androidInfo.display}',
      'Device: ${androidInfo.manufacturer} ${androidInfo.model}',
      'CPU: processors=${device.availableProcessors}',
      'Memory: ram.total=$ramTotal, heap.max=$heapMax, class.normal=$normalMemoryClass, class.large=$largeMemoryClass',
      'Screen: size.physical=${viewPhysicalSize.width.round()}x${viewPhysicalSize.height.round()}, HDR=$supportsHdr, wide gamut=$supportsWideGamut',
      'Graphics: size.logical=${MediaQuery.widthOf(context)}x${MediaQuery.heightOf(context)}, pixel ratio=${MediaQuery.devicePixelRatioOf(context)}, cross window blur=$crossWindowBlurEnabled',
      'Display modes: active=$activeDisplayMode, supported=$supportedDisplayModes',
      'Mobile services: ${conditionalValue}, geocoder=${device.hasGeocoder}',
      'Connectivity: ${connections.map((v) => v.name).join(', ')}',
      'System locales: ${WidgetsBinding.instance.platformDispatcher.locales.join(', ')}',
      'Time zone: ${formatTimeZoneOffset(nowLocal.timeZoneOffset)} (${nowLocal.timeZoneName})',
      'Storage volumes: ${storageVolumes.map((v) => v.path).join(', ')}',
      'SAF grants: ${safGrants.join(', ')}',
      'Error reporting: ${settings.isErrorReportingAllowed}',
      'Collection: $entryCount items, $albumCount albums, $tagCount tags',
    ].join('\n');
  }

  Future<void> _saveLogs() async {
    final contentInfo = await _infoLoader;
    final contentSettings = const JsonEncoder.withIndent('  ').convert(AppExportItem.settings.export(context.read<CollectionSource>()));
    final contentLog = (await Process.run('logcat', ['-d'])).stdout as String;

    final mixedContent = [
      contentInfo,
      contentSettings,
      contentLog,
    ].join('\n--------------------------------------------------------------------------------\n');

    final date = DateFormat('yyyyMMdd_HHmmss', IntlUtils.rootLocaleName).format(DateTime.now());
    final success = await storageService.createFile(
      basename: 'aves-logs-$date',
      mimeType: MimeTypes.plainText,
      bytes: utf8.encode(mixedContent),
    );
    if (success != null) {
      if (success) {
        showFeedback(context, FeedbackType.info, context.l10n.genericSuccessFeedback);
      } else {
        showFeedback(context, FeedbackType.warn, context.l10n.genericFailureFeedback);
      }
    }
  }

  Future<void> _goToGithub() => GalleryApp.launchUrl(bugReportUrl);
}
