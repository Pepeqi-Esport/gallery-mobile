import 'package:gallery/app/models/entry/entry.dart';
import 'package:gallery/app/models/entry/extensions/multipage.dart';
import 'package:gallery/views/pages/viewer/multipage/controller.dart';
import 'package:gallery/app/models/settings/settings.dart';
import 'package:gallery/app/models/viewer/view_state.dart';
import 'package:gallery/config/theme/themes.dart';
import 'package:gallery/views/components/common/extensions/build_context.dart';
import 'package:gallery/views/components/common/fx/blurred.dart';
import 'package:gallery/views/components/common/fx/borders.dart';
import 'package:gallery/views/pages/viewer/multipage/conductor.dart';
import 'package:gallery/views/pages/viewer/overlay/top/details/details.dart';
import 'package:gallery/views/pages/viewer/overlay/top/histogram.dart';
import 'package:gallery/views/pages/viewer/overlay/top/minimap.dart';
import 'package:gallery/views/pages/viewer/page_entry_builder.dart';
import 'package:gallery/views/pages/viewer/view/conductor.dart';
import 'package:gallery/views/pages/viewer/view/controller.dart';
import 'package:model/model.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class const ViewerTopOverlay({
  super.key,
  required final List<GalleryEntry> entries,
  required final int index,
  required final GalleryEntry mainEntry,
  required final Animation<double> scale,
  required final bool hasCollection,
  required final ValueNotifier<bool> expandedNotifier,
  required final Size availableSize,
  required final EdgeInsets? viewInsets,
  required final EdgeInsets? viewPadding,
}) extends StatelessWidget {
  static const Color componentBorderColor = Colors.white30;
  static const double componentDimension = 96;

  @override
  Widget build(BuildContext context) {
    final MultiPageController? multiPageController;
    if (mainEntry.isMultiPage) {
      multiPageController = context.read<MultiPageConductor>().getController(mainEntry);
    } else {
      multiPageController = null;
    }
    return PageEntryBuilder(
      multiPageController: multiPageController,
      builder: (pageEntry) {
        pageEntry ??= mainEntry;

        final showInfo = settings.showOverlayInfo;

        final viewStateConductor = context.read<ViewStateConductor>();
        final viewStateNotifier = viewStateConductor.getOrCreateController(pageEntry).viewStateNotifier;

        final blurred = settings.enableBlurEffect;
        final viewInsetsPadding = (viewInsets ?? EdgeInsets.zero) + (viewPadding ?? EdgeInsets.zero);

        Widget _decorateCornerChild(Widget child) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8) + const EdgeInsets.only(top: 8),
          child: FadeTransition(
            opacity: scale,
            child: child,
          ),
        );

        final startCornerChildren = [
          if (settings.showOverlayZoomLevel)
            ZoomLevelIndicator(
              viewStateNotifier: viewStateNotifier,
            ),
          if (settings.showOverlayMinimap)
            Minimap(
              viewStateNotifier: viewStateNotifier,
            ),
        ];

        final endCornerChildren = [
          if (settings.overlayHistogramStyle != OverlayHistogramStyle.none)
            Selector<ViewStateConductor, ViewStateController>(
              selector: (context, vsc) => vsc.getOrCreateController(pageEntry!),
              builder: (context, viewStateController, child) {
                return ValueListenableBuilder<ImageProvider?>(
                  valueListenable: viewStateController.fullImageNotifier,
                  builder: (context, fullImage, child) {
                    if (fullImage == null || pageEntry == null) return const SizedBox();
                    return ImageHistogram(
                      viewStateController: viewStateController,
                      image: fullImage,
                    );
                  },
                );
              },
            ),
        ];

        return Column(
          mainAxisSize: .min,
          crossAxisAlignment: .start,
          children: [
            if (showInfo)
              GestureDetector(
                onTap: () => expandedNotifier.value = !expandedNotifier.value,
                child: BlurredRect(
                  enabled: blurred,
                  child: Container(
                    color: Themes.overlayBackgroundColor(brightness: Theme.of(context).brightness, blurred: blurred),
                    child: SafeArea(
                      bottom: false,
                      minimum: EdgeInsets.only(
                        left: viewInsetsPadding.left,
                        top: viewInsetsPadding.top,
                        right: viewInsetsPadding.right,
                      ),
                      child: ViewerDetailOverlay(
                        index: index,
                        entries: entries,
                        hasCollection: hasCollection,
                        multiPageController: multiPageController,
                        expandedNotifier: expandedNotifier,
                        availableSize: availableSize,
                      ),
                    ),
                  ),
                ),
              ),
            SafeArea(
              top: !showInfo,
              minimum: EdgeInsets.only(
                left: viewInsetsPadding.left,
                right: viewInsetsPadding.right,
              ),
              child: Row(
                crossAxisAlignment: .start,
                children: [
                  if (startCornerChildren.isNotEmpty)
                    Column(
                      mainAxisSize: .min,
                      crossAxisAlignment: .start,
                      children: startCornerChildren.map(_decorateCornerChild).toList(),
                    ),
                  const Spacer(),
                  if (endCornerChildren.isNotEmpty)
                    Column(
                      mainAxisSize: .min,
                      crossAxisAlignment: .start,
                      children: endCornerChildren.map(_decorateCornerChild).toList(),
                    ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class const ZoomLevelIndicator({
  super.key,
  required final ValueNotifier<ViewState> viewStateNotifier,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final blurred = settings.enableBlurEffect;
    final border = GalleryBorder.border(
      context,
      width: GalleryBorder.curvedBorderWidth(context),
    );
    final borderRadius = BorderRadius.circular(4);
    final zoomScaleFactor = MediaQuery.devicePixelRatioOf(context) * 100;

    return IgnorePointer(
      child: BlurredRRect(
        enabled: blurred,
        borderRadius: borderRadius,
        child: Material(
          type: MaterialType.button,
          borderRadius: borderRadius,
          color: Themes.overlayBackgroundColor(brightness: Theme.of(context).brightness, blurred: blurred),
          child: ValueListenableBuilder<ViewState>(
            valueListenable: viewStateNotifier,
            builder: (context, viewState, child) {
              final viewportSize = viewState.viewportSize;
              final contentSize = viewState.contentSize;
              if ((viewportSize == null || viewportSize.isEmpty) || (contentSize == null || contentSize.isEmpty)) {
                return const SizedBox();
              }
              final zoom = ((viewState.scale ?? 0) * zoomScaleFactor).round();
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                foregroundDecoration: BoxDecoration(
                  border: border,
                  borderRadius: borderRadius,
                ),
                child: Text(
                  '$zoom${context.l10n.lengthUnitPercent}',
                  style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                    shadows: ViewerDetailOverlayContent.shadows(context),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
