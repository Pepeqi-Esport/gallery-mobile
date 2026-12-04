import 'package:model/model.dart';
import 'package:video/video.dart';
import 'package:video_exo/video_exo.dart';

class ExoVideoControllerFactory extends AvesVideoControllerFactory {
  @override
  void init() {}

  @override
  AvesVideoController buildController(
    AvesEntryBase entry, {
    required PlaybackStateHandler playbackStateHandler,
    required VideoSettings settings,
  }) => ExoVideoController(
    entry,
    playbackStateHandler: playbackStateHandler,
    settings: settings,
  );
}
