import 'package:gallery/app/models/entry/entry.dart';
import 'package:gallery/views/components/common/extensions/build_context.dart';
import 'package:gallery/views/pages/map/address_row.dart';
import 'package:gallery/views/pages/map/date_row.dart';
import 'package:map/map.dart';
import 'package:material_ui/material_ui.dart';

class MapInfoRow extends StatelessWidget {
  final ValueNotifier<GalleryEntry?> entryNotifier;

  static const double iconPadding = 8.0;
  static const double _interRowPadding = 2.0;

  const new({
    super.key,
    required this.entryNotifier,
  });

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<GalleryEntry?>(
      valueListenable: entryNotifier,
      builder: (context, entry, child) {
        final List<Widget> content;
        if (context.isPortrait) {
          content = [Expanded(child: Column(mainAxisSize: .min, crossAxisAlignment: .start, children: [MapAddressRow(entry: entry), const SizedBox(height: _interRowPadding), MapDateRow(entry: entry)]))];
        } else {
          content = [MapDateRow(entry: entry), Expanded(child: MapAddressRow(entry: entry))];
        }

        final double opacityValue;
        if (entry != null) {
          opacityValue = 1;
        } else {
          opacityValue = 0;
        }
        return Opacity(
          opacity: opacityValue,
          child: Row(
            mainAxisSize: .min,
            children: [
              const SizedBox(width: iconPadding),
              const DotMarker(),
              ...content,
            ],
          ),
        );
      },
    );
  }

  static double getIconSize(BuildContext context) {
    final textScaler = MediaQuery.textScalerOf(context);
    return textScaler.scale(16);
  }
}
