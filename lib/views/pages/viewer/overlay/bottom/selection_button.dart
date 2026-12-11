import 'package:gallery/app/models/entry/entry.dart';
import 'package:gallery/app/models/selection.dart';
import 'package:gallery/config/theme/durations.dart';
import 'package:gallery/config/theme/icons.dart';
import 'package:gallery/config/theme/text.dart';
import 'package:gallery/views/components/common/basic/text/animated_diff.dart';
import 'package:gallery/views/components/common/extensions/build_context.dart';
import 'package:gallery/views/components/common/identity/buttons/overlay_button.dart';
import 'package:gallery/views/pages/viewer/overlay/bottom/bottom.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class const SelectionButton({
  super.key,
  required final GalleryEntry mainEntry,
  required final Animation<double> scale,
}) extends StatelessWidget {
  static const double padding = 8;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final selection = context.read<Selection<GalleryEntry>>();
    final duration = context.select<DurationsData, Duration>((v) => v.formTransition);
    return SafeArea(
      top: false,
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.only(left: padding, right: padding, bottom: padding),
        child: Row(
          mainAxisSize: .min,
          textDirection: ViewerBottomOverlay.actionsDirection,
          children: [
            const Spacer(),
            ScalingOverlayTextButton(
              scale: scale,
              onPressed: () => selection.toggleSelection(mainEntry),
              child: Selector<Selection<GalleryEntry>?, int>(
                selector: (context, selection) => selection?.selectedItemCount ?? 0,
                builder: (context, count, child) {
                  final String conditionalValue;
                  if (count == 0) {
                    conditionalValue = l10n.collectionSelectPageTitle;
                  } else {
                    conditionalValue = l10n.itemCount(count);
                  }
                  return Row(
                    mainAxisSize: .min,
                    textDirection: ViewerBottomOverlay.actionsDirection,
                    children: [
                      AnimatedDiffText(
                        conditionalValue,
                        duration: duration,
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 8),
                        child: Text(AText.separator),
                      ),
                      Selector<Selection<GalleryEntry>, bool>(
                        selector: (context, selection) => selection.isSelected({mainEntry}),
                        builder: (context, isSelected, child) {
                          final IconData conditionalValue2;
                          if (isSelected) {
                            conditionalValue2 = AIcons.selected;
                          } else {
                            conditionalValue2 = AIcons.unselected;
                          }
                          return AnimatedSwitcher(
                            duration: duration,
                            switchInCurve: Curves.easeOutBack,
                            switchOutCurve: Curves.easeOutBack,
                            transitionBuilder: (child, animation) => ScaleTransition(
                              scale: animation,
                              child: child,
                            ),
                            child: Icon(
                              conditionalValue2,
                              key: ValueKey(isSelected),
                            ),
                          );
                        },
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
