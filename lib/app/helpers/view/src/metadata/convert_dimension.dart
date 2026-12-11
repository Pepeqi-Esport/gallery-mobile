import 'package:gallery/config/theme/text.dart';
import 'package:gallery/views/components/common/extensions/build_context.dart';
import 'package:model/model.dart';
import 'package:flutter/widgets.dart';

extension ExtraConvertDimensionView on ConvertDimension {
  String getText(BuildContext context) {
    final l10n = context.l10n;
    return switch (this) {
      .width => l10n.exportEntryDialogWidth,
      .height => l10n.exportEntryDialogHeight,
      .both => '${l10n.exportEntryDialogWidth}${AText.resolutionSeparator}${l10n.exportEntryDialogHeight}',
    };
  }
}
