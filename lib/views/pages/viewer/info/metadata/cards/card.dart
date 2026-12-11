import 'package:gallery/config/theme/durations.dart';
import 'package:gallery/config/theme/icons.dart';
import 'package:gallery/config/theme/themes.dart';
import 'package:gallery/views/components/common/basic/multi_cross_fader.dart';
import 'package:gallery/views/components/common/extensions/build_context.dart';
import 'package:gallery/views/components/common/identity/highlight_title.dart';
import 'package:gallery/views/pages/settings/language/locales.dart';
import 'package:gallery/views/pages/viewer/info/common.dart';
import 'package:material_ui/material_ui.dart';

class const MetadataCard({
  super.key,
  required final String title,
  required final int count,
  required final int depth,
  required final InfoRowGroup Function(int? index) indexedInfoGroupBuilder,
  required final List<Widget> Function(int? index) subCardsBuilder,
}) extends StatefulWidget {
  @override
  State<MetadataCard> createState() => _MetadataCardState();
}

class _MetadataCardState extends State<MetadataCard> {
  final ValueNotifier<int> _indexNotifier = ValueNotifier(0);
  late Color _minDepthTint;
  late Color _maxDepthTint;

  int get count => widget.count;

  static const _tintMaxDepth = 5;

  @override
  void initState() {
    super.initState();
    _indexNotifier.value = count - 1;
  }

  @override
  void didUpdateWidget(covariant MetadataCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.count != oldWidget.count) {
      _indexNotifier.value = count - 1;
    }
  }

  @override
  void dispose() {
    _indexNotifier.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _minDepthTint = Themes.secondLayerColor(context);
    _maxDepthTint = Themes.thirdLayerColor(context);
  }

  @override
  Widget build(BuildContext context) {
    final isIndexed = count > 0;

    return Container(
      decoration: BoxDecoration(
        color: Color.lerp(_minDepthTint, _maxDepthTint, (widget.depth.toDouble() / _tintMaxDepth).clamp(0, 1)),
        border: Border.all(
          color: Theme.of(context).dividerColor,
        ),
        borderRadius: const BorderRadius.all(Radius.circular(4)),
      ),
      child: ValueListenableBuilder<int>(
        valueListenable: _indexNotifier,
        builder: (context, index, child) {
          final int? conditionalValue;
          if (isIndexed) {
            conditionalValue = index;
          } else {
            conditionalValue = null;
          }
          final int? conditionalValue2;
          if (isIndexed) {
            conditionalValue2 = index;
          } else {
            conditionalValue2 = null;
          }
          return Column(
            crossAxisAlignment: .start,
            children: [
              Padding(
                padding: const EdgeInsets.only(left: 8, top: 8, right: 8),
                child: Row(
                  crossAxisAlignment: .center,
                  children: [
                    Expanded(
                      child: HighlightTitle(
                        title: widget.title,
                        locale: KnownLocale.english,
                        showHighlight: false,
                      ),
                    ),
                    if (isIndexed) ...[
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        icon: const Icon(AIcons.previous),
                        onPressed: index > 0 ? () => _setIndex(index - 1) : null,
                        tooltip: context.l10n.previousTooltip,
                      ),
                      HighlightTitle(
                        title: '${index + 1}',
                        locale: KnownLocale.english,
                        showHighlight: false,
                      ),
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        icon: const Icon(AIcons.next),
                        onPressed: index < count - 1 ? () => _setIndex(index + 1) : null,
                        tooltip: context.l10n.nextTooltip,
                      ),
                    ],
                  ],
                ),
              ),
              MultiCrossFader(
                duration: ADurations.xmpStructArrayCardTransition,
                sizeCurve: Curves.easeOutBack,
                alignment: .topStart,
                child: Padding(
                  // add padding at this level (instead of the column level)
                  // so that the crossfader can animate the content size
                  // without clipping the text
                  padding: const EdgeInsets.only(left: 8, right: 8, bottom: 8),
                  child: widget.indexedInfoGroupBuilder(conditionalValue),
                ),
              ),
              ...widget.subCardsBuilder(conditionalValue2),
            ],
          );
        },
      ),
    );
  }

  void _setIndex(int index) => _indexNotifier.value = index.clamp(0, count - 1);
}
