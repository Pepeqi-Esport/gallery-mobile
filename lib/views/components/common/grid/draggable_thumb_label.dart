import 'package:gallery/app/utils/locale/app_locale.dart';
import 'package:gallery/views/components/common/basic/text/fading_line.dart';
import 'package:gallery/views/components/common/extensions/build_context.dart';
import 'package:gallery/views/components/common/grid/sections/list_layout.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class const DraggableCrumbLabel({
  super.key,
  required final String label,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: _crumbLabelMaxWidth),
      child: Padding(
        padding: _padding,
        child: _buildText(label, isCrumb: true),
      ),
    );
  }
}

class const DraggableThumbLabel<T>({
  super.key,
  required final double offsetY,
  required final List<String> Function(BuildContext context, T item) lineBuilder,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final sll = context.read<SectionedListLayout<T>>();
    final sectionLayout = sll.getSectionAt(offsetY);
    if (sectionLayout == null) return const SizedBox();

    final item = sll.getItemAt(Offset(0, offsetY)) ?? sll.sections[sectionLayout.sectionKey]!.first;

    final lines = lineBuilder(context, item);
    if (lines.isEmpty) return const SizedBox();

    final Widget childValue;
    if (lines.length > 1) {
      childValue = Column(mainAxisSize: .min, crossAxisAlignment: .end, children: lines.map((v) => _buildText(v, isCrumb: false)).toList());
    } else {
      childValue = _buildText(lines.first, isCrumb: false);
    }
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: _thumbLabelMaxWidth),
      child: Padding(
        padding: _padding,
        child: childValue,
      ),
    );
  }

  static String formatMonthThumbLabel(BuildContext context, GalleryLocale locale, DateTime? date) {
    if (date == null) return context.l10n.sectionUnknown;
    return locale.yMMM(date);
  }

  static String formatDayThumbLabel(BuildContext context, GalleryLocale locale, DateTime? date) {
    if (date == null) return context.l10n.sectionUnknown;
    return locale.yMMMd(date);
  }
}

const double _crumbLabelMaxWidth = 96;
const double _thumbLabelMaxWidth = 144;
const EdgeInsets _padding = .symmetric(vertical: 4, horizontal: 8);

Widget _buildText(String text, {required bool isCrumb}) => FadingLine(
  text,
  style: TextStyle(
    fontSize: isCrumb ? 10 : 14,
  ),
);
