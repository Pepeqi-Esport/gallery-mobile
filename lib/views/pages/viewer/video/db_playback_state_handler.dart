import 'dart:async';

import 'package:gallery/app/models/settings/settings.dart';
import 'package:gallery/app/models/viewer/video_playback.dart';
import 'package:gallery/app/services/common/services.dart';
import 'package:gallery/config/theme/format.dart';
import 'package:gallery/views/components/common/extensions/build_context.dart';
import 'package:gallery/views/components/dialogs/confirmation_dialog.dart';
import 'package:video/video.dart';
import 'package:material_ui/material_ui.dart';

class DatabasePlaybackStateHandler extends PlaybackStateHandler {
  static const resumeTimeSaveMinProgress = .05;
  static const resumeTimeSaveMaxProgress = .95;

  @override
  Future<int?> getResumeTime({required int entryId, required BuildContext context}) async {
    final playback = await localMediaDb.loadVideoPlayback(entryId);
    final resumeTime = playback?.resumeTimeMillis ?? 0;
    if (resumeTime == 0) return null;

    // clear on retrieval
    await localMediaDb.removeVideoPlayback({entryId});

    switch (settings.videoResumptionMode) {
      case .never:
        return 0;
      case .ask:
        final l10n = context.l10n;
        final resume = await showConfirmationDialog(
          context: context,
          message: l10n.videoResumeDialogMessage(formatFriendlyDuration(Duration(milliseconds: resumeTime))),
          ok: l10n.videoResumeButtonLabel,
          cancel: l10n.videoStartOverButtonLabel,
        );
        if (resume) {
          return resumeTime;
        } else {
          return 0;
        }
      case .always:
        return resumeTime;
    }
  }

  @override
  Future<void> saveResumeTime({required int entryId, required int position, required double progress}) async {
    if (resumeTimeSaveMinProgress < progress && progress < resumeTimeSaveMaxProgress) {
      await localMediaDb.addVideoPlayback({
        VideoPlaybackRow(
          entryId: entryId,
          resumeTimeMillis: position,
        ),
      });
    } else {
      await localMediaDb.removeVideoPlayback({entryId});
    }
  }
}
