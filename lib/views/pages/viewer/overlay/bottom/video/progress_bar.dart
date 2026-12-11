import 'dart:async';

import 'package:gallery/app/utils/locale/ui.dart';
import 'package:gallery/app/models/settings/settings.dart';
import 'package:gallery/config/theme/format.dart';
import 'package:gallery/config/theme/icons.dart';
import 'package:gallery/config/theme/styles.dart';
import 'package:gallery/config/theme/themes.dart';
import 'package:gallery/views/components/common/extensions/theme.dart';
import 'package:gallery/views/components/common/fx/blurred.dart';
import 'package:gallery/views/components/common/fx/borders.dart';
import 'package:utils/utils.dart';
import 'package:video/video.dart';
import 'package:material_ui/material_ui.dart';

class const VideoProgressBar({
  super.key,
  required final GalleryVideoController? controller,
  required final Animation<double> scale,
}) extends StatefulWidget {
  static const padding = EdgeInsets.symmetric(horizontal: 16);

  @override
  State<VideoProgressBar> createState() => _VideoProgressBarState();
}

class _VideoProgressBarState extends State<VideoProgressBar> {
  final GlobalKey _progressBarKey = GlobalKey(debugLabel: 'video-progress-bar');
  bool _playingOnDragStart = false;

  static const double _radius = 123;
  static const double _abRepeatMarkWidth = 2;

  GalleryVideoController? get controller => widget.controller;

  Stream<int> get positionStream => controller?.positionStream ?? Stream.value(0);

  bool get isPlaying => controller?.isPlaying ?? false;

  bool get isSlowMotion => controller?.isSlowMotion ?? false;

  ValueNotifier<ABRepeat?>? get abRepeatNotifier => controller?.abRepeatNotifier;

  ValueNotifier<SlowMotionRange>? get slowMotionRangeNotifier => controller?.slowMotionRangeNotifier;

  @override
  Widget build(BuildContext context) {
    final blurred = settings.enableBlurEffect;
    final theme = Theme.of(context);
    return SizeTransition(
      sizeFactor: widget.scale,
      child: BlurredRRect.all(
        enabled: blurred,
        borderRadius: _radius,
        child: GestureDetector(
          onTapDown: (details) {
            _seekFromTap(details.globalPosition);
          },
          onHorizontalDragStart: (details) {
            _playingOnDragStart = isPlaying;
            if (_playingOnDragStart) controller?.pause();
          },
          onHorizontalDragUpdate: (details) {
            _seekFromTap(details.globalPosition);
          },
          onHorizontalDragEnd: (details) {
            if (_playingOnDragStart) controller?.play();
          },
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: kMinInteractiveDimension),
            child: Container(
              padding: VideoProgressBar.padding,
              decoration: BoxDecoration(
                color: Themes.overlayBackgroundColor(brightness: theme.brightness, blurred: blurred),
                border: GalleryBorder.border(context),
                borderRadius: const BorderRadius.all(Radius.circular(_radius)),
              ),
              child: MediaQuery(
                data: MediaQuery.of(context).copyWith(
                  textScaler: TextScaler.noScaling,
                ),
                child: NullableValueListenableBuilder<ABRepeat?>(
                  valueListenable: abRepeatNotifier,
                  builder: (context, abRepeat, child) {
                    return Stack(
                      fit: StackFit.passthrough,
                      children: [
                        if (abRepeat != null) ...[
                          _buildABRepeatMark(context, abRepeat.start),
                          _buildABRepeatMark(context, abRepeat.end),
                        ],
                        Container(
                          key: _progressBarKey,
                          alignment: .center,
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Column(
                            mainAxisSize: .min,
                            children: [
                              Row(
                                children: [
                                  StreamBuilder<int>(
                                    stream: positionStream,
                                    builder: (context, _) {
                                      // do not use stream snapshot because it is obsolete when switching between videos
                                      final position = controller?.currentPosition.floor() ?? 0;
                                      return _buildText(formatFriendlyDuration(Duration(milliseconds: position)));
                                    },
                                  ),
                                  const Spacer(),
                                  _buildText(formatFriendlyDuration(Duration(milliseconds: controller?.duration ?? 0))),
                                ],
                              ),
                              ClipRRect(
                                borderRadius: const BorderRadius.all(Radius.circular(4)),
                                child: Directionality(
                                  textDirection: kVideoPlaybackDirection,
                                  child: StreamBuilder<int>(
                                    stream: positionStream,
                                    builder: (context, _) {
                                      // do not use stream snapshot because it is obsolete when switching between videos
                                      var progress = controller?.progress ?? 0.0;
                                      if (!progress.isFinite) progress = 0.0;
                                      return LinearProgressIndicator(
                                        value: progress,
                                        backgroundColor: theme.colorScheme.onSurface.withValues(alpha: .2),
                                      );
                                    },
                                  ),
                                ),
                              ),
                              Row(
                                children: [
                                  if (!isSlowMotion) _buildSpeedIndicator(),
                                  _buildMuteIndicator(),
                                  // fake text below to match the height of the text above and center the whole thing
                                  _buildText(''),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildText(String text) {
    final List<Shadow>? shadowsValue;
    if (Theme.of(context).isDark) {
      shadowsValue = AStyles.embossShadows;
    } else {
      shadowsValue = null;
    }
    return Text(
      text,
      style: TextStyle(
        shadows: shadowsValue,
      ),
      strutStyle: const StrutStyle(
        forceStrutHeight: true,
      ),
    );
  }

  Widget _buildABRepeatMark(BuildContext context, int? position) {
    if (controller == null || position == null) return const SizedBox();
    final dx = _progressToDx(position / controller!.duration);
    final double? leftValue;
    if (dx != null) {
      leftValue = dx - _abRepeatMarkWidth / 2;
    } else {
      leftValue = null;
    }
    return Positioned(
      left: leftValue,
      top: 0,
      bottom: 0,
      child: Container(
        decoration: BoxDecoration(
          border: Border(left: GalleryBorder.straightSide(context, width: _abRepeatMarkWidth)),
        ),
      ),
    );
  }

  Widget _buildSpeedIndicator() => StreamBuilder<double>(
    stream: controller?.speedStream ?? Stream.value(1.0),
    builder: (context, _) {
      final speed = controller?.speed ?? 1.0;
      if (speed != 1) {
        return Padding(padding: const EdgeInsetsDirectional.only(end: 8), child: _buildText('x${roundToPrecision(speed, decimals: 3)}'));
      } else {
        return const SizedBox();
      }
    },
  );

  Widget _buildMuteIndicator() => StreamBuilder<double>(
    stream: controller?.volumeStream ?? Stream.value(1.0),
    builder: (context, _) {
      final textScaler = MediaQuery.textScalerOf(context);
      final isMuted = controller?.isMuted ?? false;
      if (isMuted) {
        final List<Shadow>? shadowsValue2;
        if (Theme.of(context).isDark) {
          shadowsValue2 = AStyles.embossShadows;
        } else {
          shadowsValue2 = null;
        }
        return Padding(padding: const EdgeInsetsDirectional.only(end: 8), child: Icon(AIcons.mute, size: textScaler.scale(16), shadows: shadowsValue2));
      } else {
        return const SizedBox();
      }
    },
  );

  void _seekFromTap(Offset globalPosition) async {
    final box = _getProgressBarRenderBox();
    if (controller == null || box == null) return;

    final dx = box.globalToLocal(globalPosition).dx;
    await controller!.seekToProgress(dx / box.size.width);
  }

  double? _progressToDx(double progress) {
    final box = _getProgressBarRenderBox();
    if (box != null && box.hasSize) {
      return progress * box.size.width;
    } else {
      return null;
    }
  }

  RenderBox? _getProgressBarRenderBox() {
    return _progressBarKey.currentContext?.findRenderObject() as RenderBox?;
  }
}
