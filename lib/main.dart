import 'package:gallery/config/app_flavor.dart';
import 'package:gallery/shared/main_common.dart';
import 'package:gallery/shared/widget_common.dart';

const AppFlavor _flavor = .play;

@pragma('vm:entry-point')
void main() => mainCommon(_flavor);

@pragma('vm:entry-point')
void widgetMain() => widgetMainCommon(_flavor);
