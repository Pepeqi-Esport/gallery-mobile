import 'package:gallery/app/services/accessibility_service.dart';
import 'package:gallery/config/theme/durations.dart';
import 'package:model/model.dart';

extension ExtraAccessibilityTimeout on AccessibilityTimeout {
  Future<Duration> getSnackBarDuration(bool hasAction) async {
    switch (this) {
      case .system:
        if (hasAction) {
          return Duration(milliseconds: await (AccessibilityService.getRecommendedTimeToTakeAction(ADurations.opToastActionDisplay)));
        } else {
          return Duration(milliseconds: await (AccessibilityService.getRecommendedTimeToRead(ADurations.opToastTextDisplay)));
        }
      case .s1:
        return const Duration(seconds: 1);
      case .s3:
        return const Duration(seconds: 3);
      case .s5:
        return const Duration(seconds: 5);
      case .s10:
        return const Duration(seconds: 10);
      case .s30:
        return const Duration(seconds: 30);
    }
  }
}
