import 'package:model/model.dart';
import 'package:video/video.dart';
import 'package:video_mpv/video_mpv.dart';
import 'package:video_mpv/src/controller_audio.dart';
import 'package:media_kit/media_kit.dart';

class MpvAudioControllerFactory extends GalleryAudioControllerFactory {
  @override
  void init() => MediaKit.ensureInitialized();

  @override
  GalleryAudioController buildController(GalleryEntryBase entry) => MpvAudioController(entry);
}

class MpvVideoControllerFactory extends GalleryVideoControllerFactory {
  @override
  void init() => MediaKit.ensureInitialized();

  @override
  GalleryVideoController buildController(
    GalleryEntryBase entry, {
    required PlaybackStateHandler playbackStateHandler,
    required VideoSettings settings,
  }) => MpvVideoController(
    entry,
    playbackStateHandler: playbackStateHandler,
    settings: settings,
  );
}
