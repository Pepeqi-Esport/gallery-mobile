import 'package:aves/services/common/services.dart';
import 'package:model/model.dart';

extension ExtraKeepScreenOn on KeepScreenOn {
  void apply() {
    windowService.keepScreenOn(this == .always);
  }
}
