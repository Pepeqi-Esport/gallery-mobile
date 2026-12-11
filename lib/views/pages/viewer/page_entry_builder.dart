import 'package:gallery/app/models/entry/entry.dart';
import 'package:gallery/app/models/multipage.dart';
import 'package:gallery/views/pages/viewer/multipage/controller.dart';
import 'package:utils/utils.dart';
import 'package:flutter/widgets.dart';

class PageEntryBuilder extends StatelessWidget {
  final MultiPageController? multiPageController;
  final Widget Function(GalleryEntry? pageEntry) builder;

  const new({
    super.key,
    required this.multiPageController,
    required this.builder,
  });

  @override
  Widget build(BuildContext context) {
    final controller = multiPageController;
    final Stream<MultiPageInfo?> streamValue;
    if (controller != null) {
      streamValue = controller.infoStream;
    } else {
      streamValue = Stream.value(null);
    }
    return StreamBuilder<MultiPageInfo?>(
      stream: streamValue,
      builder: (context, _) {
        final multiPageInfo = controller?.info;
        return NullableValueListenableBuilder<int?>(
          valueListenable: controller?.pageNotifier,
          builder: (context, page, child) {
            final pageEntry = multiPageInfo?.getPageEntryByIndex(page);
            return builder(pageEntry);
          },
        );
      },
    );
  }
}
