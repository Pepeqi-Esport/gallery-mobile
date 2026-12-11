import 'package:gallery/app/models/entry/entry.dart';
import 'package:gallery/app/models/entry/extensions/location.dart';
import 'package:gallery/app/models/settings/enums/coordinate_format.dart';
import 'package:gallery/app/models/settings/settings.dart';
import 'package:gallery/config/theme/icons.dart';
import 'package:gallery/config/theme/text.dart';
import 'package:gallery/views/pages/viewer/overlay/top/details/details.dart';
import 'package:material_ui/material_ui.dart';

class OverlayLocationRow extends AnimatedWidget {
  final GalleryEntry entry;

  new({
    super.key,
    required this.entry,
  }) : super(listenable: entry.addressChangeNotifier);

  @override
  Widget build(BuildContext context) {
    String? location;
    if (entry.hasAddress) {
      location = entry.shortAddress;
    }
    if (location == null || location.isEmpty) {
      final latLng = entry.latLng;
      if (latLng != null) {
        location = settings.coordinateFormat.format(context, latLng);
      }
    }
    return Row(
      children: [
        Icon(
          AIcons.location,
          size: ViewerDetailOverlayContent.iconSize,
          shadows: ViewerDetailOverlayContent.shadows(context),
        ),
        const SizedBox(width: ViewerDetailOverlayContent.iconPadding),
        Expanded(child: Text(location ?? AText.valueNotAvailable)),
      ],
    );
  }
}
