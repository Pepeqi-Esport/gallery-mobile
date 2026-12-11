import 'package:gallery/app/models/entry/entry.dart';
import 'package:gallery/app/models/media/panorama.dart';
import 'package:material_ui/material_ui.dart';

class const PanoramaPage({
  super.key,
  required final GalleryEntry entry,
  required final PanoramaInfo info,
}) extends StatelessWidget {
  static const routeName = '/viewer/panorama';

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Text('Panorama view is disabled.'),
      ),
    );
  }
}
