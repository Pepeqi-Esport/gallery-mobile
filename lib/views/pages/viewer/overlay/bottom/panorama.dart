import 'dart:async';

import 'package:gallery/app/models/entry/entry.dart';
import 'package:gallery/app/services/common/services.dart';
import 'package:gallery/views/components/common/action_mixins/feedback.dart';
import 'package:gallery/views/components/common/extensions/build_context.dart';
import 'package:gallery/views/components/common/identity/buttons/overlay_button.dart';
import 'package:gallery/views/pages/viewer/overlay/bottom/bottom.dart';
import 'package:gallery/views/pages/viewer/panorama_page.dart';
import 'package:material_ui/material_ui.dart';

class const PanoramaOverlay({
  super.key,
  required final GalleryEntry entry,
  required final Animation<double> scale,
}) extends StatelessWidget with FeedbackMixin {
  @override
  Widget build(BuildContext context) {
    return Row(
      textDirection: ViewerBottomOverlay.actionsDirection,
      children: [
        const Spacer(),
        ScalingOverlayTextButton(
          scale: scale,
          onPressed: () async {
            final info = await metadataFetchService.getPanoramaInfo(entry);
            if (info == null) {
              showFeedback(context, FeedbackType.warn, context.l10n.genericFailureFeedback);
            }
            if (info != null) {
              unawaited(
                Navigator.maybeOf(context)?.push(
                  MaterialPageRoute(
                    settings: const RouteSettings(name: PanoramaPage.routeName),
                    builder: (context) => PanoramaPage(
                      entry: entry,
                      info: info,
                    ),
                  ),
                ),
              );
            }
          },
          child: Text(context.l10n.viewerOpenPanoramaButtonLabel),
        ),
      ],
    );
  }
}
