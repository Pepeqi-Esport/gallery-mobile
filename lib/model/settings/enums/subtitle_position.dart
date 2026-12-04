import 'package:model/model.dart';
import 'package:flutter/painting.dart';

extension ExtraSubtitlePosition on SubtitlePosition {
  TextAlignVertical toTextAlignVertical() {
    switch (this) {
      case .top:
        return .top;
      case .bottom:
        return .bottom;
    }
  }
}
