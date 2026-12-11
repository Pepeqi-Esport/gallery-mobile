import 'dart:math';

import 'package:gallery/app/models/entry/entry.dart';
import 'package:gallery/config/theme/icons.dart';
import 'package:gallery/views/components/common/extensions/build_context.dart';
import 'package:gallery/views/components/common/extensions/theme.dart';
import 'package:gallery/views/components/common/fx/borders.dart';
import 'package:gallery/views/components/common/thumbnail/image.dart';
import 'package:material_ui/material_ui.dart';

class ItemPicker extends StatelessWidget {
  final double extent;
  final GalleryEntry entry;
  final GestureTapCallback? onTap;

  const new({
    super.key,
    required this.extent,
    required this.entry,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final imageBorderRadius = BorderRadius.all(Radius.circular(extent * .25));
    final actionBoxDimension = min(40.0, extent * .4);
    final actionBoxBorderRadius = BorderRadiusDirectional.only(topStart: Radius.circular(actionBoxDimension * .6));
    final Color colorValue;
    if (Theme.of(context).isDark) {
      colorValue = const Color(0xAA000000);
    } else {
      colorValue = const Color(0xCCFFFFFF);
    }
    return Tooltip(
      message: context.l10n.changeTooltip,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            border: GalleryBorder.border(context),
            borderRadius: imageBorderRadius,
          ),
          child: ClipRRect(
            borderRadius: imageBorderRadius,
            child: SizedBox(
              width: extent,
              height: extent,
              child: Stack(
                children: [
                  ThumbnailImage(
                    entry: entry,
                    extent: extent,
                    devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
                  ),
                  PositionedDirectional(
                    end: -1,
                    bottom: -1,
                    child: Container(
                      decoration: BoxDecoration(
                        color: colorValue,
                        border: GalleryBorder.border(context),
                        borderRadius: actionBoxBorderRadius,
                      ),
                      width: actionBoxDimension,
                      height: actionBoxDimension,
                      child: Icon(
                        AIcons.edit,
                        size: actionBoxDimension * .6,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
