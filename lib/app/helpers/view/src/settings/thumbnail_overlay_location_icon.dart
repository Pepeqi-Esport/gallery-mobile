import 'package:gallery/config/theme/icons.dart';
import 'package:gallery/views/components/common/extensions/build_context.dart';
import 'package:model/model.dart';
import 'package:flutter/widgets.dart';

extension ExtraThumbnailOverlayLocationIconView on ThumbnailOverlayLocationIcon {
  String getName(BuildContext context) {
    final l10n = context.l10n;
    return switch (this) {
      .located => l10n.filterLocatedLabel,
      .unlocated => l10n.filterNoLocationLabel,
      .none => l10n.settingsDisabled,
    };
  }

  IconData getIcon(BuildContext context) {
    return switch (this) {
      .unlocated => AIcons.locationUnlocated,
      .located || .none => AIcons.location,
    };
  }
}
