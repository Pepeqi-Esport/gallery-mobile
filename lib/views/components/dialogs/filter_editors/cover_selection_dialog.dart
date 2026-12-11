import 'dart:math';

import 'package:gallery/app/providers/image/app_icon_image_provider.dart';
import 'package:gallery/app/models/entry/entry.dart';
import 'package:gallery/app/models/filters/covered/stored_album.dart';
import 'package:gallery/app/models/filters/filters.dart';
import 'package:gallery/app/models/settings/settings.dart';
import 'package:gallery/app/models/source/collection_lens.dart';
import 'package:gallery/app/models/source/collection_source.dart';
import 'package:gallery/config/theme/icons.dart';
import 'package:gallery/views/components/common/basic/color_indicator.dart';
import 'package:gallery/views/components/common/basic/list_tiles/color.dart';
import 'package:gallery/views/components/common/basic/text/fading_line.dart';
import 'package:gallery/views/components/common/extensions/build_context.dart';
import 'package:gallery/views/components/common/fx/borders.dart';
import 'package:gallery/views/components/dialogs/app_dialog.dart';
import 'package:gallery/views/components/dialogs/item_picker.dart';
import 'package:gallery/views/components/dialogs/pick_dialogs/app_pick_page.dart';
import 'package:gallery/views/components/dialogs/pick_dialogs/item_pick_page.dart';
import 'package:model/model.dart';
import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class const CoverSelectionDialog({
  super.key,
  required final CollectionFilter filter,
  required final GalleryEntry? customEntry,
  required final String? customPackage,
  required final Color? customColor,
}) extends StatefulWidget {
  static const routeName = '/dialog/select_cover';

  @override
  State<CoverSelectionDialog> createState() => _CoverSelectionDialogState();
}

class _CoverSelectionDialogState extends State<CoverSelectionDialog> {
  late bool _isCustomEntry, _isCustomPackage, _isCustomColor;
  GalleryEntry? _customEntry;
  String? _customPackage;
  Color? _customColor;

  CollectionFilter get filter => widget.filter;

  bool get showAppTab => filter is StoredAlbumFilter && settings.isInstalledAppAccessAllowed;

  bool get showColorTab => settings.themeColorMode == GalleryThemeColorMode.polychrome;

  static const double itemPickerExtent = 46;
  static const double appPickerExtent = 32;

  double tabBarHeight(BuildContext context) {
    return MediaQuery.textScalerOf(context).clamp(minScaleFactor: 1).scale(64);
  }

  static const double tabIndicatorWeight = 2;

  @override
  void initState() {
    super.initState();

    _customEntry = widget.customEntry;
    _isCustomEntry = _customEntry != null;

    _customPackage = widget.customPackage;
    _isCustomPackage = _customPackage != null;

    _customColor = widget.customColor;
    _isCustomColor = _customColor != null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tabs = <(Tab, Widget)>[
      (
        _buildTab(
          context,
          const Key('tab-entry'),
          AIcons.image,
          l10n.coverDialogTabCover,
        ),
        RadioGroup(
          groupValue: _isCustomEntry,
          onChanged: (v) {
            if (v == null) return;
            if (v && _customEntry == null) {
              _pickEntry();
              return;
            }
            _isCustomEntry = v;
            setState(() {});
          },
          child: Column(children: _buildEntryOptions()),
        ),
      ),
      if (showAppTab)
        (
          _buildTab(
            context,
            const Key('tab-package'),
            AIcons.app,
            l10n.coverDialogTabApp,
          ),
          RadioGroup(
            groupValue: _isCustomPackage,
            onChanged: (v) {
              if (v == null) return;
              if (v && _customPackage == null) {
                _pickPackage();
                return;
              }
              _isCustomPackage = v;
              setState(() {});
            },
            child: Column(children: _buildAppOptions()),
          ),
        ),
      if (showColorTab)
        (
          _buildTab(
            context,
            const Key('tab-color'),
            AIcons.palette,
            l10n.coverDialogTabColor,
          ),
          RadioGroup(
            groupValue: _isCustomColor,
            onChanged: (v) {
              if (v == null) return;
              if (v && _customColor == null) {
                _pickColor();
                return;
              }
              _isCustomColor = v;
              setState(() {});
            },
            child: Column(children: _buildColorOptions()),
          ),
        ),
    ];

    final contentWidget = DecoratedBox(
      decoration: GalleryDialog.contentDecoration(context),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final availableBodyHeight = constraints.maxHeight - tabBarHeight(context) - tabIndicatorWeight;
          final maxHeight = min(availableBodyHeight, tabBodyMaxHeight(context));
          final int conditionalValue;
          if (showAppTab) {
            conditionalValue = 1;
          } else {
            conditionalValue = 0;
          }
          final int conditionalValue5;
          if (showColorTab) {
            conditionalValue5 = 1;
          } else {
            conditionalValue5 = 0;
          }
          return DefaultTabController(
            length: 1 + (conditionalValue) + (conditionalValue5),
            child: Column(
              mainAxisSize: .min,
              children: [
                Material(
                  borderRadius: const BorderRadius.vertical(
                    top: GalleryDialog.cornerRadius,
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: TabBar(
                    indicatorWeight: tabIndicatorWeight,
                    tabs: tabs.map((t) => t.$1).toList(),
                  ),
                ),
                ConstrainedBox(
                  constraints: BoxConstraints(maxHeight: maxHeight),
                  child: TabBarView(
                    physics: const NeverScrollableScrollPhysics(),
                    children: tabs
                        .map(
                          (t) => SingleChildScrollView(
                            child: t.$2,
                          ),
                        )
                        .toList(),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );

    final actionsWidget = Padding(
      padding: GalleryDialog.actionsPadding,
      child: OverflowBar(
        alignment: .end,
        spacing: GalleryDialog.buttonPadding.horizontal / 2,
        overflowAlignment: OverflowBarAlignment.end,
        children: [
          const CancelButton(),
          TextButton(
            onPressed: () {
              final GalleryEntry? entry;
              if (_isCustomEntry) {
                entry = _customEntry;
              } else {
                entry = null;
              }
              final String? package;
              if (_isCustomPackage) {
                package = _customPackage;
              } else {
                package = null;
              }
              final Color? color;
              if (_isCustomColor) {
                color = _customColor;
              } else {
                color = null;
              }
              return Navigator.maybeOf(context)?.pop<(GalleryEntry?, String?, Color?)>((entry, package, color));
            },
            child: Text(l10n.applyButtonLabel),
          ),
        ],
      ),
    );

    Widget dialogChild = LayoutBuilder(
      builder: (context, constraints) {
        final availableBodyWidth = constraints.maxWidth;
        final maxWidth = min(availableBodyWidth, tabBodyMaxWidth(context));
        return ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: Column(
            mainAxisSize: .min,
            crossAxisAlignment: .stretch,
            children: [
              Flexible(child: contentWidget),
              actionsWidget,
            ],
          ),
        );
      },
    );

    return Dialog(
      shape: GalleryDialog.shape(context),
      child: dialogChild,
    );
  }

  List<Widget> _buildEntryOptions() {
    final l10n = context.l10n;
    return [false, true].map(
      (isCustom) {
        final String conditionalValue2;
        if (isCustom) {
          conditionalValue2 = l10n.setCoverDialogCustom;
        } else {
          conditionalValue2 = l10n.setCoverDialogLatest;
        }
        final title = FadingLine(conditionalValue2);
        final double? minVerticalPaddingValue;
        if (isCustom && _customEntry != null) {
          minVerticalPaddingValue = 0;
        } else {
          minVerticalPaddingValue = null;
        }
        final Widget titleValue3;
        if (isCustom) {
          titleValue3 = Row(children: [title, const Spacer(), if (_customEntry != null) ItemPicker(extent: itemPickerExtent, entry: _customEntry!, onTap: _pickEntry)]);
        } else {
          titleValue3 = title;
        }
        return ListTileTheme.merge(
          minVerticalPadding: minVerticalPaddingValue,
          child: RadioListTile<bool>(
            value: isCustom,
            title: titleValue3,
          ),
        );
      },
    ).toList();
  }

  List<Widget> _buildAppOptions() {
    final l10n = context.l10n;
    return [false, true].map(
      (isCustom) {
        final String conditionalValue3;
        if (isCustom) {
          conditionalValue3 = l10n.setCoverDialogCustom;
        } else {
          conditionalValue3 = l10n.setCoverDialogAuto;
        }
        final title = FadingLine(conditionalValue3);
        final Widget titleValue;
        if (isCustom) {
          titleValue = Row(children: [title, const Spacer(), if (_customPackage != null) GestureDetector(onTap: _pickPackage, child: _customPackage!.isNotEmpty ? Image(image: AppIconImage(packageName: _customPackage!, size: appPickerExtent), width: appPickerExtent, height: appPickerExtent) : Container(height: appPickerExtent, width: appPickerExtent, decoration: BoxDecoration(border: GalleryBorder.border(context), shape: BoxShape.circle), child: const Icon(AIcons.clear)))]);
        } else {
          titleValue = title;
        }
        return RadioListTile<bool>(
          value: isCustom,
          title: titleValue,
        );
      },
    ).toList();
  }

  List<Widget> _buildColorOptions() {
    final l10n = context.l10n;
    return [false, true].map(
      (isCustom) {
        final String conditionalValue4;
        if (isCustom) {
          conditionalValue4 = l10n.setCoverDialogCustom;
        } else {
          conditionalValue4 = l10n.setCoverDialogAuto;
        }
        final title = FadingLine(conditionalValue4);
        final Widget titleValue2;
        if (isCustom) {
          titleValue2 = Row(children: [title, const Spacer(), if (_customColor != null) GestureDetector(onTap: _pickColor, child: ColorIndicator(value: _customColor))]);
        } else {
          titleValue2 = title;
        }
        return RadioListTile<bool>(
          value: isCustom,
          title: titleValue2,
        );
      },
    ).toList();
  }

  Future<void> _pickEntry() async {
    final entry = await Navigator.maybeOf(context)?.push<GalleryEntry>(
      MaterialPageRoute(
        settings: const RouteSettings(name: ItemPickPage.routeName),
        builder: (context) => ItemPickPage(
          collection: CollectionLens(
            source: context.read<CollectionSource>(),
            filters: {filter},
          ),
          canRemoveFilters: false,
        ),
        fullscreenDialog: true,
      ),
    );
    if (entry != null) {
      _customEntry = entry;
      _isCustomEntry = true;
      setState(() {});
    }
  }

  Future<void> _pickPackage() async {
    final package = await Navigator.maybeOf(context)?.push<String>(
      MaterialPageRoute(
        settings: const RouteSettings(name: AppPickPage.routeName),
        builder: (context) => AppPickPage(
          initialValue: _customPackage,
        ),
        fullscreenDialog: true,
      ),
    );
    if (package != null) {
      _customPackage = package;
      _isCustomPackage = true;
      setState(() {});
    }
  }

  Future<void> _pickColor() async {
    final color = await showGalleryDialog<Color>(
      context: context,
      builder: (context) => ColorPickerDialog(
        // avoid a pure material color as the default, so that
        // picker controls are not on edge and palette panel is more stable
        initialValue: _customColor ?? const Color(0xff3f51b5),
      ),
      routeSettings: const RouteSettings(name: ColorPickerDialog.routeName),
    );
    if (color != null) {
      _customColor = color;
      _isCustomColor = true;
      setState(() {});
    }
  }

  // tabs

  Tab _buildTab(
    BuildContext context,
    Key key,
    IconData icon,
    String text, {
    Color? color,
  }) {
    // cannot use `IconTheme` over `TabBar` to change size,
    // because `TabBar` does so internally
    final textScaler = MediaQuery.textScalerOf(context);
    final iconSize = textScaler.scale(IconTheme.of(context).size!);
    return Tab(
      key: key,
      height: tabBarHeight(context),
      child: Column(
        mainAxisSize: .min,
        children: [
          Icon(
            icon,
            size: iconSize,
            color: color,
          ),
          const SizedBox(height: 4),
          FadingLine(
            text,
            style: TextStyle(color: color),
          ),
        ],
      ),
    );
  }

  // based on `ListTile` height computation (one line, no subtitle, not dense)
  double singleOptionTileHeight(BuildContext context) => 56.0 + Theme.of(context).visualDensity.baseSizeAdjustment.dy;

  double tabBodyMaxWidth(BuildContext context) {
    final l10n = context.l10n;
    final _optionLines = {
      l10n.setCoverDialogLatest,
      l10n.setCoverDialogAuto,
      l10n.setCoverDialogCustom,
    }.fold('', (previousValue, element) => '$previousValue\n$element');

    final paragraph = RenderParagraph(
      TextSpan(text: _optionLines, style: Theme.of(context).textTheme.titleMedium!),
      textDirection: .ltr,
      textScaler: MediaQuery.textScalerOf(context),
    )..layout(const BoxConstraints(), parentUsesSize: true);
    final textWidth = paragraph.getMaxIntrinsicWidth(double.infinity);
    paragraph.dispose();

    // from `RadioListTile` layout
    const contentPadding = 32;
    const leadingWidth = kMinInteractiveDimension + 8;
    return contentPadding + leadingWidth + textWidth + itemPickerExtent;
  }

  double tabBodyMaxHeight(BuildContext context) => 2 * singleOptionTileHeight(context);
}
