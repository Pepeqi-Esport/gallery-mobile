import 'package:gallery/app/models/highlight.dart';
import 'package:provider/provider.dart';

class HighlightInfoProvider extends ChangeNotifierProvider<HighlightInfo> {
  new({
    super.key,
    super.child,
  }) : super(
         create: (context) => HighlightInfo(),
       );
}
