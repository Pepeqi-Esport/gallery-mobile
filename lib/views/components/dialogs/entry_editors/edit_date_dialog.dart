import 'package:gallery/app/utils/locale/calendar/delegate/hijri.dart';
import 'package:gallery/app/utils/locale/calendar/delegate/persian.dart';
import 'package:gallery/app/models/entry/entry.dart';
import 'package:gallery/app/models/metadata/date_modifier.dart';
import 'package:gallery/app/models/settings/settings.dart';
import 'package:gallery/app/models/source/collection_lens.dart';
import 'package:gallery/config/theme/durations.dart';
import 'package:gallery/config/theme/format.dart';
import 'package:gallery/config/theme/icons.dart';
import 'package:gallery/config/theme/text.dart';
import 'package:gallery/config/theme/themes.dart';
import 'package:gallery/app/helpers/view/view.dart';
import 'package:gallery/views/components/common/basic/text_dropdown_button.dart';
import 'package:gallery/views/components/common/basic/time_shift_selector.dart';
import 'package:gallery/views/components/common/extensions/build_context.dart';
import 'package:gallery/views/components/common/fx/transitions.dart';
import 'package:gallery/app/providers/media_query_data_provider.dart';
import 'package:gallery/views/components/dialogs/app_dialog.dart';
import 'package:gallery/views/components/dialogs/item_picker.dart';
import 'package:gallery/views/components/dialogs/pick_dialogs/item_pick_page.dart';
import 'package:model/model.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class const EditEntryDateDialog({
  super.key,
  required final GalleryEntry entry,
  final CollectionLens? collection,
}) extends StatefulWidget {
  static const routeName = '/dialog/edit_entry_date';

  @override
  State<EditEntryDateDialog> createState() => _EditEntryDateDialogState();
}

class _EditEntryDateDialogState extends State<EditEntryDateDialog> {
  DateEditAction _action = .setCustom;
  DateFieldSource _copyFieldSource = .fileModifiedDate;
  late GalleryEntry _copyItemSource;
  late DateTime _customDateTime;
  late TimeShiftController _timeShiftController;
  bool _showOptions = false;
  final Set<MetadataField> _fields = {...DateModifier.writableFields};
  final ValueNotifier<bool> _isValidNotifier = ValueNotifier(false);

  @override
  void initState() {
    super.initState();
    _initCustom();
    _initCopyItem();
    _initShift();
    _validate();
  }

  @override
  void dispose() {
    _isValidNotifier.dispose();
    super.dispose();
  }

  void _initCustom() {
    _customDateTime = widget.entry.bestDate ?? DateTime.now();
  }

  void _initCopyItem() {
    _copyItemSource = widget.entry;
  }

  void _initShift() {
    _timeShiftController = TimeShiftController(
      initialValue: const Duration(hours: 1),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MediaQueryDataProvider(
      child: TooltipTheme(
        data: TooltipTheme.of(context).copyWith(
          preferBelow: false,
        ),
        child: Builder(
          builder: (context) {
            final l10n = context.l10n;

            final Widget conditionalValue;
            if ((_action == .shift || _action == .remove)) {
              conditionalValue = _buildDestinationFields(context);
            } else {
              conditionalValue = const SizedBox(height: 8);
            }
            return GalleryDialog(
              title: l10n.editEntryDateDialogTitle,
              scrollableContent: [
                Padding(
                  padding: const EdgeInsets.only(left: 16, top: 8, right: 16),
                  child: TextDropdownButton<DateEditAction>(
                    values: DateEditAction.values,
                    valueText: (v) => v.getText(context),
                    value: _action,
                    onChanged: (v) {
                      _action = v!;
                      _validate();
                      setState(() {});
                    },
                    isExpanded: true,
                    dropdownColor: Themes.thirdLayerColor(context),
                  ),
                ),
                AnimatedSwitcher(
                  duration: context.read<DurationsData>().formTransition,
                  switchInCurve: Curves.easeInOutCubic,
                  switchOutCurve: Curves.easeInOutCubic,
                  transitionBuilder: GalleryTransitions.formTransitionBuilder,
                  child: Column(
                    key: ValueKey(_action),
                    mainAxisSize: .min,
                    children: [
                      if (_action == .setCustom) _buildSetCustomContent(context),
                      if (_action == .copyField) _buildCopyFieldContent(context),
                      if (_action == .copyItem) _buildCopyItemContent(context),
                      if (_action == .shift) _buildShiftContent(context),
                      conditionalValue,
                    ],
                  ),
                ),
              ],
              actions: [
                const CancelButton(),
                ValueListenableBuilder<bool>(
                  valueListenable: _isValidNotifier,
                  builder: (context, isValid, child) {
                    return TextButton(
                      onPressed: isValid ? () => _submit(context) : null,
                      child: Text(l10n.applyButtonLabel),
                    );
                  },
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildSetCustomContent(BuildContext context) {
    final use24hour = MediaQuery.alwaysUse24HourFormatOf(context);

    return Padding(
      padding: const EdgeInsetsDirectional.only(start: 16, end: 8),
      child: Row(
        children: [
          Expanded(child: Text(formatDateTime(_customDateTime, settings.galleryLocale, use24hour))),
          IconButton(
            icon: const Icon(AIcons.edit),
            onPressed: _editDate,
            tooltip: context.l10n.changeTooltip,
          ),
        ],
      ),
    );
  }

  Widget _buildCopyFieldContent(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 16, top: 0, right: 16),
      child: TextDropdownButton<DateFieldSource>(
        values: DateFieldSource.values,
        valueText: (v) => v.getText(context),
        value: _copyFieldSource,
        onChanged: (v) => setState(() => _copyFieldSource = v!),
        isExpanded: true,
        dropdownColor: Themes.thirdLayerColor(context),
      ),
    );
  }

  Widget _buildCopyItemContent(BuildContext context) {
    final use24hour = MediaQuery.alwaysUse24HourFormatOf(context);

    final copyItemDate = _copyItemSource.bestDate;
    final String conditionalValue2;
    if (copyItemDate != null) {
      conditionalValue2 = formatDateTime(copyItemDate, settings.galleryLocale, use24hour);
    } else {
      conditionalValue2 = AText.valueNotAvailable;
    }
    return Padding(
      padding: const EdgeInsetsDirectional.only(start: 16, end: 8),
      child: Row(
        children: [
          Expanded(child: Text(conditionalValue2)),
          const SizedBox(width: 8),
          ItemPicker(
            extent: 48,
            entry: _copyItemSource,
            onTap: _pickCopyItemSource,
          ),
        ],
      ),
    );
  }

  Widget _buildShiftContent(BuildContext context) {
    return TimeShiftSelector(controller: _timeShiftController);
  }

  Widget _buildDestinationFields(BuildContext context) {
    return Padding(
      // small padding as a workaround to show dialog action divider
      padding: const EdgeInsets.only(bottom: 1),
      child: ExpansionPanelList(
        expansionCallback: (index, isExpanded) {
          setState(() => _showOptions = isExpanded);
        },
        animationDuration: context.read<DurationsData>().expansionTileAnimation,
        expandedHeaderPadding: EdgeInsets.zero,
        elevation: 0,
        children: [
          ExpansionPanel(
            headerBuilder: (context, isExpanded) => ListTile(
              title: Text(context.l10n.editEntryDialogTargetFieldsHeader),
            ),
            body: Column(
              children: DateModifier.writableFields
                  .map(
                    (field) => SwitchListTile(
                      value: _fields.contains(field),
                      onChanged: (selected) {
                        final bool conditionalValue3;
                        if (selected) {
                          conditionalValue3 = _fields.add(field);
                        } else {
                          conditionalValue3 = _fields.remove(field);
                        }
                        conditionalValue3;
                        _validate();
                        setState(() {});
                      },
                      title: Text(field.title),
                    ),
                  )
                  .toList(),
            ),
            isExpanded: _showOptions,
            canTapOnHeader: true,
            backgroundColor: Colors.transparent,
          ),
        ],
      ),
    );
  }

  Future<void> _editDate() async {
    final l10n = context.l10n;
    final cancelText = Themes.asButtonLabel(l10n.cancelTooltip);

    final locale = settings.galleryLocale;
    final calendarDelegate = locale.getDatePickerDelegate();
    DateTime initialDate = _customDateTime;
    DateTime firstDate = DateTime(1900);
    DateTime lastDate = DateTime(2100);

    switch (calendarDelegate) {
      case HijriCalendarDelegate d:
        final calendarType = d.calendarType;
        initialDate = HijriDateTime.fromGregorian(calendarType, _customDateTime);
        firstDate = HijriDateTime.fromGregorian(calendarType, firstDate);
        lastDate = HijriDateTime.fromGregorian(calendarType, lastDate);
      case PersianCalendarDelegate _:
        initialDate = PersianDateTime.fromGregorian(_customDateTime);
        firstDate = PersianDateTime.fromGregorian(firstDate);
        lastDate = PersianDateTime.fromGregorian(lastDate);
    }

    var _date = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: lastDate,
      cancelText: cancelText,
      confirmText: l10n.nextButtonLabel,
      calendarDelegate: calendarDelegate,
    );
    if (_date == null) return;

    switch (calendarDelegate) {
      case HijriCalendarDelegate d:
        _date = HijriDateTime(d.calendarType, _date.year, _date.month, _date.day).toGregorian();
      case PersianCalendarDelegate _:
        _date = PersianDateTime(_date.year, _date.month, _date.day).toGregorian();
    }

    final _time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_customDateTime),
      cancelText: cancelText,
    );
    if (_time == null) return;

    _customDateTime = DateTime(
      _date.year,
      _date.month,
      _date.day,
      _time.hour,
      _time.minute,
    );
    setState(() {});
  }

  CollectionLens? _createPickCollection() {
    final baseCollection = widget.collection;
    if (baseCollection != null) {
      return CollectionLens(source: baseCollection.source, filters: baseCollection.filters);
    } else {
      return null;
    }
  }

  Future<void> _pickCopyItemSource() async {
    final pickCollection = _createPickCollection();
    if (pickCollection == null) return;

    final entry = await Navigator.maybeOf(context)?.push<GalleryEntry>(
      MaterialPageRoute(
        settings: const RouteSettings(name: ItemPickPage.routeName),
        builder: (context) => ItemPickPage(
          collection: pickCollection,
          canRemoveFilters: true,
        ),
        fullscreenDialog: true,
      ),
    );
    if (entry != null) {
      setState(() => _copyItemSource = entry);
    }
  }

  DateModifier _getModifier() {
    // fields to modify are only set for the `shift` and `remove` actions,
    // as the effective fields for the other actions will depend on
    // whether each item supports Exif edition
    switch (_action) {
      case .setCustom:
        return DateModifier.setCustom(
          fields: const {},
          date: _customDateTime,
          timeZoneOffsetMinutes: _customDateTime.isUtc ? _customDateTime.timeZoneOffset.inMinutes : null,
        );
      case .copyField:
        return DateModifier.copyField(_copyFieldSource);
      case .copyItem:
        final copyDate = _copyItemSource.bestDate;
        if (copyDate == null) throw Exception('failed to copy date from entry=$_copyItemSource');
        return DateModifier.setCustom(
          fields: const {},
          date: copyDate,
          timeZoneOffsetMinutes: copyDate.isUtc ? _copyItemSource.catalogTimeZoneOffsetMinutes : null,
        );
      case .extractFromFileName:
        return DateModifier.extractFromFileName();
      case .shift:
        return DateModifier.shift(_fields, _timeShiftController.value.inSeconds);
      case .remove:
        return DateModifier.remove(_fields);
    }
  }

  void _validate() {
    switch (_action) {
      case .setCustom:
      case .copyField:
      case .extractFromFileName:
        _isValidNotifier.value = true;
      case .copyItem:
        _isValidNotifier.value = _copyItemSource.bestDate != null;
      case .shift:
      case .remove:
        _isValidNotifier.value = _fields.isNotEmpty;
    }
  }

  void _submit(BuildContext context) {
    if (_isValidNotifier.value) {
      Navigator.maybeOf(context)?.pop<DateModifier>(_getModifier());
    }
  }
}
