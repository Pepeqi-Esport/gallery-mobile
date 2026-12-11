import 'package:gallery/app/models/settings/settings.dart';
import 'package:gallery/config/theme/colors.dart';
import 'package:gallery/views/components/common/basic/text/background_painter.dart';
import 'package:gallery/views/components/common/basic/text/outlined.dart';
import 'package:gallery/views/components/common/extensions/build_context.dart';
import 'package:gallery/views/components/common/fx/borders.dart';
import 'package:gallery/views/pages/viewer/visual/video/subtitle/subtitle.dart';
import 'package:model/model.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class const SubtitleSample({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final textSpans = [
      TextSpan(text: context.l10n.settingsSubtitleThemeSample),
    ];

    return Consumer<Settings>(
      builder: (context, settings, child) {
        final textAlign = settings.subtitleTextAlignment;
        final textPosition = settings.subtitleTextPosition;
        final outlineColor = Colors.black.withValues(alpha: settings.subtitleTextColor.a);
        final shadows = [
          Shadow(
            color: outlineColor,
            offset: VideoSubtitles.baseShadowOffset,
          ),
        ];

        final List<Shadow>? shadowsValue;
        if (settings.subtitleShowOutline) {
          shadowsValue = shadows;
        } else {
          shadowsValue = null;
        }
        return Container(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: .bottomStart,
              end: .topEnd,
              colors: AColors.boraBoraGradient,
            ),
            border: GalleryBorder.border(context),
            borderRadius: const BorderRadius.all(Radius.circular(24)),
          ),
          height: 128,
          child: AnimatedAlign(
            alignment: _getAlignment(textAlign, textPosition),
            curve: Curves.easeInOutCubic,
            duration: const Duration(milliseconds: 400),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: AnimatedDefaultTextStyle(
                style: TextStyle(
                  color: settings.subtitleTextColor,
                  fontSize: settings.subtitleFontSize,
                  shadows: shadowsValue,
                ),
                textAlign: textAlign,
                duration: const Duration(milliseconds: 200),
                child: Builder(
                  builder: (context) => TextBackgroundPainter(
                    spans: textSpans,
                    style: DefaultTextStyle.of(context).style.copyWith(
                      backgroundColor: settings.subtitleBackgroundColor,
                    ),
                    textAlign: textAlign,
                    child: OutlinedText(
                      textSpans: textSpans,
                      outlineWidth: settings.subtitleShowOutline ? 1 : 0,
                      outlineColor: outlineColor,
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Alignment _getAlignment(TextAlign textAlign, SubtitlePosition textPosition) {
    switch (textPosition) {
      case .top:
        switch (textAlign) {
          case .left:
            return .topLeft;
          case .right:
            return .topRight;
          case .center:
          default:
            return .topCenter;
        }
      case .bottom:
        switch (textAlign) {
          case .left:
            return .bottomLeft;
          case .right:
            return .bottomRight;
          case .center:
          default:
            return .bottomCenter;
        }
    }
  }
}
