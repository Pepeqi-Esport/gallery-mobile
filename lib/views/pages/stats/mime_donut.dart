import 'package:gallery/app/models/filters/mime.dart';
import 'package:gallery/app/models/settings/settings.dart';
import 'package:gallery/config/theme/colors.dart';
import 'package:gallery/app/utils/mime_utils.dart';
import 'package:gallery/views/components/common/identity/donut.dart';
import 'package:gallery/views/components/common/identity/filter_chip.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class const MimeDonut({
  super.key,
  required final IconData icon,
  required final Map<String, int> byMimeTypes,
  required final Duration animationDuration,
  required final AFilterCallback onFilterSelection,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final itemCountFormatter = settings.galleryLocale.decimalNumberFormat();

    String formatKey(GalleryDonutDatum d) => MimeUtils.displayType(d.key);
    return GalleryDonut(
      title: Icon(icon),
      byTypes: byMimeTypes,
      animationDuration: animationDuration,
      formatKey: formatKey,
      formatValue: itemCountFormatter.format,
      colorize: (context, d) {
        final colors = context.read<GalleryColorsData>();
        return colors.fromString(formatKey(d));
      },
      onTap: (d) => onFilterSelection(MimeFilter(d.key)),
    );
  }
}
