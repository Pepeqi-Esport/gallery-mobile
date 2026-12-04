import 'package:model/model.dart';
import 'package:video/video.dart';
import 'package:video_mpv/video_mpv.dart';
import 'package:video_mpv/src/controller_audio.dart';
import 'package:media_kit/media_kit.dart';

class MpvAudioControllerFactory extends AvesAudioControllerFactory {
  @override
  void init() => MediaKit.ensureInitialized();

  @override
  AvesAudioController buildController(AvesEntryBase entry) => MpvAudioController(entry);
}

class MpvVideoControllerFactory extends AvesVideoControllerFactory {
  @override
  void init() => MediaKit.ensureInitialized();

  @override
  AvesVideoController buildController(
    AvesEntryBase entry, {
    required PlaybackStateHandler playbackStateHandler,
    required VideoSettings settings,
  }) => MpvVideoController(
    entry,
    playbackStateHandler: playbackStateHandler,
    settings: settings,
  );
}
