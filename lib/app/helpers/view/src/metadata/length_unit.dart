import 'package:gallery/views/components/common/extensions/build_context.dart';
import 'package:model/model.dart';
import 'package:flutter/widgets.dart';

extension ExtraLengthUnitView on LengthUnit {
  String getText(BuildContext context) {
    final l10n = context.l10n;
    return switch (this) {
      .px => l10n.lengthUnitPixel,
      .percent => l10n.lengthUnitPercent,
    };
  }
}
