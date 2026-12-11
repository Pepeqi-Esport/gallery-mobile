import 'package:gallery/app/models/metadata/overlay.dart';
import 'package:gallery/app/models/settings/settings.dart';
import 'package:gallery/config/theme/icons.dart';
import 'package:gallery/config/theme/text.dart';
import 'package:gallery/views/components/common/extensions/build_context.dart';
import 'package:gallery/views/pages/viewer/overlay/top/details/details.dart';
import 'package:material_ui/material_ui.dart';

class const OverlayShootingRow({
  super.key,
  required final OverlayMetadata details,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final locale = settings.galleryLocale;

    final aperture = details.aperture;
    final String apertureText;
    if (aperture != null) {
      apertureText = 'ƒ/${locale.numberFormat('0.0').format(aperture)}';
    } else {
      apertureText = AText.valueNotAvailable;
    }

    final focalLength = details.focalLength;
    final String focalLengthText;
    if (focalLength != null) {
      focalLengthText = context.l10n.focalLength(locale.numberFormat('0.#').format(focalLength));
    } else {
      focalLengthText = AText.valueNotAvailable;
    }

    final iso = details.iso;
    final String isoText;
    if (iso != null) {
      isoText = 'ISO$iso';
    } else {
      isoText = AText.valueNotAvailable;
    }

    return Row(
      children: [
        Icon(
          AIcons.shooting,
          size: ViewerDetailOverlayContent.iconSize,
          shadows: ViewerDetailOverlayContent.shadows(context),
        ),
        const SizedBox(width: ViewerDetailOverlayContent.iconPadding),
        Expanded(child: Text(apertureText)),
        Expanded(child: Text(details.exposureTime ?? AText.valueNotAvailable)),
        Expanded(child: Text(focalLengthText)),
        Expanded(child: Text(isoText)),
      ],
    );
  }
}
