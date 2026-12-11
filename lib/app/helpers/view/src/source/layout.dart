import 'package:gallery/config/theme/icons.dart';
import 'package:gallery/views/components/common/extensions/build_context.dart';
import 'package:model/model.dart';
import 'package:flutter/widgets.dart';

extension ExtraTileLayoutView on TileLayout {
  String getName(BuildContext context) {
    final l10n = context.l10n;
    return switch (this) {
      .mosaic => l10n.tileLayoutMosaic,
      .grid => l10n.tileLayoutGrid,
      .list => l10n.tileLayoutList,
      .calendar => l10n.tileLayoutCalendar,
    };
  }

  IconData get icon {
    return switch (this) {
      .mosaic => AIcons.layoutMosaic,
      .grid => AIcons.layoutGrid,
      .list => AIcons.layoutList,
      .calendar => AIcons.layoutCalendar,
    };
  }
}
