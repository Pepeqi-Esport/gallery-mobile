import 'package:gallery/views/components/common/extensions/build_context.dart';
import 'package:model/model.dart';
import 'package:flutter/widgets.dart';

extension ExtraWallpaperTargetView on WallpaperTarget {
  String getName(BuildContext context) {
    final l10n = context.l10n;
    return switch (this) {
      .home => l10n.wallpaperTargetHome,
      .lock => l10n.wallpaperTargetLock,
      .homeLock => l10n.wallpaperTargetHomeLock,
    };
  }
}
