import 'package:gallery/app/models/entry/entry.dart';
import 'package:gallery/config/theme/icons.dart';
import 'package:gallery/config/theme/text.dart';
import 'package:gallery/views/components/common/basic/text/icon_span.dart';
import 'package:gallery/views/components/common/extensions/build_context.dart';
import 'package:gallery/views/pages/viewer/overlay/top/details/details.dart';
import 'package:collection/collection.dart';
import 'package:material_ui/material_ui.dart';

class OverlayRatingTagsRow extends AnimatedWidget {
  final GalleryEntry entry;

  new({
    super.key,
    required this.entry,
  }) : super(listenable: entry.metadataChangeNotifier);

  @override
  Widget build(BuildContext context) {
    final String ratingString;
    final rating = entry.rating.clamp(-1, 5);
    switch (rating) {
      case -1:
        ratingString = context.l10n.filterRatingRejectedLabel;
      case 0:
        ratingString = '';
      default:
        ratingString = '${'★' * rating}${'☆' * (5 - rating)}';
    }

    final textScaler = MediaQuery.textScalerOf(context);
    final tags = entry.tags.toList()..sort(compareAsciiUpperCaseNatural);
    final hasTags = tags.isNotEmpty;

    const iconSize = ViewerDetailOverlayContent.iconSize;
    final textScaleFactor = textScaler.scale(iconSize) / iconSize;

    return Text.rich(
      TextSpan(
        children: [
          TextSpan(text: ratingString),
          if (hasTags) ...[
            if (ratingString.isNotEmpty) const TextSpan(text: AText.separator),
            IconSpan(
              icon: AIcons.tag,
              size: iconSize / textScaleFactor,
              shadows: ViewerDetailOverlayContent.shadows(context),
              padding: const EdgeInsetsDirectional.only(end: ViewerDetailOverlayContent.iconPadding),
            ),
            TextSpan(text: tags.join(AText.separator)),
          ],
        ],
      ),
    );
  }
}
