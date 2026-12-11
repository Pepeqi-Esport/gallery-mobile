import 'package:gallery/app/models/settings/settings.dart';
import 'package:gallery/config/theme/durations.dart';
import 'package:model/model.dart';
import 'package:flutter/widgets.dart';

extension ExtraAccessibilityAnimations on AccessibilityAnimations {
  bool get animate {
    switch (this) {
      case .system:
        // as of Flutter v2.5.1, the check for `disableAnimations` is unreliable
        // so we cannot use `window.accessibilityFeatures.disableAnimations` nor `MediaQuery.of(context).disableAnimations`
        return !settings.areAnimationsRemoved;
      case .disabled:
        return false;
      case .enabled:
        return true;
    }
  }

  Duration get popUpAnimationDuration {
    if (animate) {
      return ADurations.popupMenuAnimation;
    } else {
      return Duration.zero;
    }
  }

  Duration get popUpAnimationDelay => popUpAnimationDuration + const Duration(milliseconds: ADurations.transitionMarginMillis);

  AnimationStyle get popUpAnimationStyle {
    if (animate) {
      return AnimationStyle(curve: Curves.easeInOutCubic, duration: popUpAnimationDuration);
    } else {
      return AnimationStyle.noAnimation;
    }
  }
}
