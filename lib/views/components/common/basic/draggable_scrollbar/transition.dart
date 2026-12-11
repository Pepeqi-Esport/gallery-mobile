import 'package:gallery/views/components/common/extensions/build_context.dart';
import 'package:flutter/widgets.dart';

class SlideFadeTransition extends StatelessWidget {
  final Animation<double> animation;
  final Widget child;

  const new({
    super.key,
    required this.animation,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final int conditionalValue;
    if (context.isRtl) {
      conditionalValue = -1;
    } else {
      conditionalValue = 1;
    }
    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        if (animation.value == 0.0) {
          return Container();
        } else {
          return child!;
        }
      },
      child: SlideTransition(
        position: Tween(
          begin: Offset((conditionalValue) * .3, 0),
          end: Offset.zero,
        ).animate(animation),
        child: FadeTransition(
          opacity: animation,
          child: child,
        ),
      ),
    );
  }
}
