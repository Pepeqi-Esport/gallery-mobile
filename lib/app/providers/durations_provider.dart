import 'package:gallery/app/models/settings/settings.dart';
import 'package:gallery/config/theme/durations.dart';
import 'package:provider/provider.dart';

class DurationsProvider extends ProxyProvider<Settings, DurationsData> {
  new({
    super.key,
    super.child,
  }) : super(
         update: (context, settings, _) {
           if (settings.animate) {
             return DurationsData();
           } else {
             return DurationsData.noAnimation();
           }
         },
       );
}
