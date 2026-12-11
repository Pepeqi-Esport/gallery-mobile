import 'dart:ui';

import 'package:material_ui/material_ui.dart';

const _blurConfig = ImageFilterConfig.blur(sigmaX: 4, sigmaY: 4);
// do not use `ColorFilter.matrix` for identity,
// as it yields performance issues when there are other layers on top
final _identity = ImageFilter.matrix(Matrix4.identity().storage);

class BlurredRect extends StatelessWidget {
  final bool enabled;
  final Widget child;

  const new({
    super.key,
    this.enabled = true,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final ImageFilter? filterValue;
    if (enabled) {
      filterValue = null;
    } else {
      filterValue = _identity;
    }
    final ImageFilterConfig? filterConfigValue;
    if (enabled) {
      filterConfigValue = _blurConfig;
    } else {
      filterConfigValue = null;
    }
    return ClipRect(
      child: BackdropFilter.grouped(
        // do not modify tree when disabling filter
        filter: filterValue,
        filterConfig: filterConfigValue,
        child: child,
      ),
    );
  }
}

class BlurredRRect extends StatelessWidget {
  final bool enabled;
  final BorderRadius? borderRadius;
  final Widget child;

  const new({
    super.key,
    this.enabled = true,
    required this.borderRadius,
    required this.child,
  });

  factory all({
    Key? key,
    bool enabled = true,
    required double borderRadius,
    required Widget child,
  }) {
    return BlurredRRect(
      key: key,
      enabled: enabled,
      borderRadius: BorderRadius.all(Radius.circular(borderRadius)),
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    final ImageFilter? filterValue2;
    if (enabled) {
      filterValue2 = null;
    } else {
      filterValue2 = _identity;
    }
    final ImageFilterConfig? filterConfigValue2;
    if (enabled) {
      filterConfigValue2 = _blurConfig;
    } else {
      filterConfigValue2 = null;
    }
    return ClipRRect(
      borderRadius: borderRadius ?? BorderRadius.zero,
      child: BackdropFilter.grouped(
        // do not modify tree when disabling filter
        filter: filterValue2,
        filterConfig: filterConfigValue2,
        child: child,
      ),
    );
  }
}

class BlurredOval extends StatelessWidget {
  final bool enabled;
  final Widget child;

  const new({
    super.key,
    this.enabled = true,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final ImageFilter? filterValue3;
    if (enabled) {
      filterValue3 = null;
    } else {
      filterValue3 = _identity;
    }
    final ImageFilterConfig? filterConfigValue3;
    if (enabled) {
      filterConfigValue3 = _blurConfig;
    } else {
      filterConfigValue3 = null;
    }
    return ClipOval(
      child: BackdropFilter.grouped(
        // do not modify tree when disabling filter
        filter: filterValue3,
        filterConfig: filterConfigValue3,
        child: child,
      ),
    );
  }
}
