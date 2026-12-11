import 'package:gallery/app/utils/locale/number.dart';
import 'package:gallery/app/models/entry/entry.dart';
import 'package:gallery/app/models/entry/extensions/props.dart';
import 'package:gallery/config/theme/icons.dart';
import 'package:gallery/app/utils/mime_utils.dart';
import 'package:gallery/views/components/common/extensions/build_context.dart';
import 'package:gallery/views/components/common/grid/theme.dart';
import 'package:gallery/views/components/common/identity/icons/overlay.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class const CalendarStackCount({
  super.key,
  required final GalleryEntry entry,
}) extends StatelessWidget {
  static const double fontScale = 2;

  @override
  Widget build(BuildContext context) {
    final numberFormat = context.select<GridThemeData, ANumberFormat>((t) => t.numberFormatter);
    final child = OverlayIcon(
      text: numberFormat.format(entry.stackedEntries?.length ?? 0),
    );

    final fontSize = context.select<GridThemeData, double>((t) => t.fontSize * fontScale);
    return DefaultTextStyle(
      style: TextStyle(fontSize: fontSize),
      child: child,
    );
  }
}

class const MimeIcon({
  super.key,
  required final String mimeType,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final child = OverlayIcon(
      text: MimeUtils.displayType(mimeType.toLowerCase()),
    );

    final fontSize = context.select<GridThemeData, double>((t) => t.fontSize);
    return DefaultTextStyle(
      style: TextStyle(fontSize: fontSize),
      child: child,
    );
  }
}

class const RatingIcon({
  super.key,
  required final int rating,
}) extends StatelessWidget {
  static const double _scale = .85;

  @override
  Widget build(BuildContext context) {
    final numberFormat = context.select<GridThemeData, ANumberFormat>((t) => t.numberFormatter);
    final child = OverlayIcon(
      icon: AIcons.rating,
      iconScale: _scale,
      text: numberFormat.format(rating),
    );

    final fontSize = context.select<GridThemeData, double>((t) => t.fontSize);
    return DefaultTextStyle(
      style: TextStyle(fontSize: fontSize),
      child: child,
    );
  }
}

class const StackIcon({
  super.key,
  required final GalleryEntry entry,
}) extends StatelessWidget {
  static const double _scale = .8;

  @override
  Widget build(BuildContext context) {
    final numberFormat = context.select<GridThemeData, ANumberFormat>((t) => t.numberFormatter);
    final child = OverlayIcon(
      icon: AIcons.multiPage,
      iconScale: _scale,
      text: numberFormat.format(entry.stackedEntries?.length ?? 0),
    );

    final fontSize = context.select<GridThemeData, double>((t) => t.fontSize);
    return DefaultTextStyle(
      style: TextStyle(fontSize: fontSize),
      child: child,
    );
  }
}

class const TrashIcon({
  super.key,
  required final int? trashDaysLeft,
}) extends StatelessWidget {
  static const double _scale = .85;

  @override
  Widget build(BuildContext context) {
    final String? textValue;
    if (trashDaysLeft != null) {
      textValue = context.l10n.timeDays(trashDaysLeft!);
    } else {
      textValue = null;
    }
    final child = OverlayIcon(
      icon: AIcons.bin,
      iconScale: _scale,
      text: textValue,
    );

    final fontSize = context.select<GridThemeData, double>((t) => t.fontSize);
    return DefaultTextStyle(
      style: TextStyle(fontSize: fontSize),
      child: child,
    );
  }
}

class const VideoIcon({
  super.key,
  required final GalleryEntry entry,
  required final bool showDuration,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    if (!showDuration) {
      return OverlayIcon(icon: _getIcon());
    }

    final double iconScaleValue;
    if (entry.is360) {
      iconScaleValue = .9;
    } else {
      iconScaleValue = 1;
    }
    Widget child = OverlayIcon(
      icon: _getIcon(),
      text: entry.durationText,
      iconScale: iconScaleValue,
    );

    final fontSize = context.select<GridThemeData, double>((t) => t.fontSize);
    return DefaultTextStyle(
      style: TextStyle(fontSize: fontSize),
      child: child,
    );
  }

  IconData _getIcon() {
    if (entry.is360) return AIcons.sphericalVideo;
    if (entry.isSlowMotion) return AIcons.slowMotion;
    return AIcons.videoPlay;
  }
}
