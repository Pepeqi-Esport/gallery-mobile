import 'package:gallery/config/theme/icons.dart';
import 'package:gallery/views/components/common/extensions/build_context.dart';
import 'package:model/model.dart';
import 'package:flutter/widgets.dart';

extension ExtraEntryConvertActionView on EntryConvertAction {
  String getText(BuildContext context) {
    final l10n = context.l10n;
    return switch (this) {
      .convert => l10n.entryActionConvert,
      .convertMotionPhotoToStillImage => l10n.entryActionConvertMotionPhotoToStillImage,
    };
  }

  IconData getIconData() {
    return switch (this) {
      .convert => AIcons.convert,
      .convertMotionPhotoToStillImage => AIcons.convertToStillImage,
    };
  }
}
