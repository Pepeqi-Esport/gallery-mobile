import 'package:gallery/app/models/source/collection_lens.dart';
import 'package:gallery/views/pages/viewer/multipage/conductor.dart';
import 'package:gallery/views/pages/viewer/video/conductor.dart';
import 'package:gallery/views/pages/viewer/view/conductor.dart';
import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

class ViewStateConductorProvider extends ProxyProvider<MediaQueryData, ViewStateConductor> {
  new({
    super.key,
    super.child,
  }) : super(
         create: (context) => ViewStateConductor(),
         update: (context, mq, value) {
           value!.viewportSize = mq.size;
           return value;
         },
         dispose: (context, value) => value.dispose(),
       );
}

class VideoConductorProvider extends Provider<VideoConductor> {
  new({
    super.key,
    CollectionLens? collection,
    super.child,
  }) : super(
         create: (context) => VideoConductor(collection: collection),
         dispose: (context, value) => value.dispose(),
       );
}

class MultiPageConductorProvider extends Provider<MultiPageConductor> {
  new({
    super.key,
    super.child,
  }) : super(
         create: (context) => MultiPageConductor(),
         dispose: (context, value) => value.dispose(),
       );
}
