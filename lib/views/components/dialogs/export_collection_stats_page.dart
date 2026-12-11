import 'dart:async';
import 'dart:convert';

import 'package:gallery/app/utils/locale/app_locale.dart';
import 'package:gallery/app/utils/locale/intl.dart';
import 'package:gallery/app/models/entry/entry.dart';
import 'package:gallery/app/models/entry/extensions/location.dart';
import 'package:gallery/app/models/entry/extensions/props.dart';
import 'package:gallery/config/ref/mime_types.dart';
import 'package:gallery/app/services/app_service.dart';
import 'package:gallery/app/services/common/services.dart';
import 'package:gallery/config/theme/themes.dart';
import 'package:gallery/app/utils/mime_utils.dart';
import 'package:gallery/app/helpers/view/view.dart';
import 'package:gallery/views/components/common/action_mixins/feedback.dart';
import 'package:gallery/views/components/common/basic/divider.dart';
import 'package:gallery/views/components/common/basic/scaffold.dart';
import 'package:gallery/views/components/common/basic/text/outlined.dart';
import 'package:gallery/views/components/common/basic/text_dropdown_button.dart';
import 'package:gallery/views/components/common/extensions/build_context.dart';
import 'package:gallery/views/components/common/identity/buttons/outlined_button.dart';
import 'package:gallery/views/components/common/identity/highlight_title.dart';
import 'package:gallery/views/components/dialogs/app_dialog.dart';
import 'package:model/model.dart';
import 'package:collection/collection.dart';
import 'package:csv/csv.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

class const ExportCollectionStatsPage({
  super.key,
  required final Set<GalleryEntry> entries,
}) extends StatefulWidget {
  static const routeName = '/collection/stats/export';

  @override
  State<ExportCollectionStatsPage> createState() => _ExportCollectionStatsPageState();
}

class _ExportCollectionStatsPageState extends State<ExportCollectionStatsPage> with FeedbackMixin {
  static const List<ExportableEntryField> _entryFieldOptions = ExportableEntryField.values;
  final Set<ExportableEntryField> _selectedFields = {};
  static const List<String> _exportMimeTypeOptions = [MimeTypes.csv, MimeTypes.json];
  late String _exportMimeType;
  final ValueNotifier<bool> _isValidNotifier = ValueNotifier(false);

  Set<GalleryEntry> get entries => widget.entries;

  @override
  void initState() {
    super.initState();
    _exportMimeType = MimeTypes.csv;
    _validate();
  }

  @override
  void dispose() {
    _isValidNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return GalleryScaffold(
      appBar: AppBar(
        title: Text(l10n.settingsActionExport),
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: .stretch,
          children: [
            Expanded(
              child: ListView(
                children: _entryFieldOptions.map(_toTile).toList(),
              ),
            ),
            const ThinDivider(),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
              child: Row(
                mainAxisSize: .min,
                children: [
                  Text(l10n.exportEntryDialogFormat),
                  const SizedBox(width: 16),
                  TextDropdownButton<String>(
                    values: _exportMimeTypeOptions,
                    valueText: MimeUtils.displayType,
                    value: _exportMimeType,
                    onChanged: (v) {
                      _exportMimeType = v!;
                      setState(() {});
                    },
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
              child: ValueListenableBuilder<bool>(
                valueListenable: _isValidNotifier,
                builder: (context, isValid, child) {
                  return Wrap(
                    alignment: .end,
                    spacing: 16,
                    children: [
                      GalleryOutlinedButton(
                        label: context.l10n.entryActionCopyToClipboard,
                        onPressed: isValid ? () => _submit(context, ExportTarget.clipboard) : null,
                      ),
                      GalleryOutlinedButton(
                        label: context.l10n.saveTooltip,
                        onPressed: isValid ? () => _submit(context, ExportTarget.file) : null,
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _toTile(ExportableEntryField field) {
    final sample = entries.firstOrNull;
    final String preview;
    if (sample != null) {
      preview = _exportEntryField(field, sample)?.toString() ?? '';
    } else {
      preview = '';
    }
    final Text? subtitleValue;
    if (preview.isNotEmpty) {
      subtitleValue = Text(preview);
    } else {
      subtitleValue = null;
    }
    return SwitchListTile(
      value: _selectedFields.contains(field),
      subtitle: subtitleValue,
      onChanged: (selected) {
        final bool conditionalValue;
        if (selected) {
          conditionalValue = _selectedFields.add(field);
        } else {
          conditionalValue = _selectedFields.remove(field);
        }
        conditionalValue;
        setState(_validate);
      },
      title: Align(
        alignment: .centerLeft,
        child: OutlinedText(
          textSpans: [
            TextSpan(
              text: field.getText(context),
              style: TextStyle(
                shadows: HighlightTitle.shadows(context),
              ),
            ),
          ],
          outlineColor: Themes.firstLayerColor(context),
        ),
      ),
    );
  }

  void _validate() => _isValidNotifier.value = _selectedFields.isNotEmpty;

  Future<void> _submit(BuildContext context, ExportTarget target) async {
    final mimeType = _exportMimeType;
    final fieldSet = _selectedFields;
    final index = ExportableEntryField.values.indexOf;
    final fieldList = fieldSet.sorted((a, b) => index(a).compareTo(index(b)));

    String content = '';
    switch (mimeType) {
      case MimeTypes.csv:
        content = _exportToCsv(fieldList, context);
      case MimeTypes.json:
        content = _exportToJson(fieldList);
    }

    final bool? success;
    switch (target) {
      case .clipboard:
        try {
          success = await appService.copyToClipboard(text: content);
        } on TooManyItemsException catch (_) {
          await showWarningDialog(
            context: context,
            message: context.l10n.tooManyItemsErrorDialogMessage,
          );
          return;
        }
      case .file:
        final date = DateFormat('yyyyMMdd_HHmmss', IntlUtils.rootLocaleName).format(DateTime.now());
        success = await storageService.createFile(
          basename: 'aves-stats-$date',
          mimeType: mimeType,
          bytes: utf8.encode(content),
        );
    }
    if (success != null) {
      if (success) {
        showFeedback(context, FeedbackType.info, context.l10n.genericSuccessFeedback);
        Navigator.maybeOf(context)?.pop();
      } else {
        showFeedback(context, FeedbackType.warn, context.l10n.genericFailureFeedback);
      }
    }
  }

  String _exportToCsv(List<ExportableEntryField> fields, BuildContext context) {
    final headers = fields.map((v) => v.getText(context)).toList();
    List<String> toCsvValues(GalleryEntry entry) => fields.map((field) {
      return _exportEntryField(field, entry)?.toString() ?? '';
    }).toList();
    return csv.encode([headers, ...entries.map(toCsvValues)]);
  }

  String _exportToJson(List<ExportableEntryField> fields) {
    Map<String, Object?> toJsonMap(GalleryEntry entry) => Map.fromEntries(
      fields.map((field) => MapEntry(field.name, _exportEntryField(field, entry))),
    );
    return jsonEncode(entries.map(toJsonMap).toList());
  }

  static Object? _exportEntryField(ExportableEntryField field, GalleryEntry entry) {
    switch (field) {
      case .uri:
        return entry.uri;
      case .path:
        return entry.path;
      case .title:
        return entry.bestTitle;
      case .date:
        return entry.bestDate?.toIso8601String();
      case .size:
        return entry.sizeBytes;
      case .resolution:
        return entry.getResolutionText(GalleryLocale.ascii);
      case .width:
        return entry.displaySize.width.toInt();
      case .height:
        return entry.displaySize.height.toInt();
      case .duration:
        final durationMillis = entry.durationMillis ?? 0;
        if (durationMillis > 0) {
          return durationMillis;
        } else {
          return null;
        }
      case .coordinates:
        final latLng = entry.latLng;
        if (latLng != null) {
          return '${latLng.latitude},${latLng.longitude}';
        } else {
          return null;
        }
      case .address:
        final shortAddress = entry.shortAddress;
        if (shortAddress.isNotEmpty) {
          return shortAddress;
        } else {
          return null;
        }
      case .tags:
        return entry.tags.join(';');
    }
  }
}

enum ExportTarget { clipboard, file }
