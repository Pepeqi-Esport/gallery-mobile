import 'package:gallery/app/models/entry/entry.dart';
import 'package:gallery/app/models/source/collection_lens.dart';
import 'package:gallery/views/components/common/basic/scaffold.dart';
import 'package:gallery/views/components/common/extensions/theme.dart';
import 'package:gallery/views/pages/viewer/controls/controller.dart';
import 'package:gallery/views/pages/viewer/entry_viewer_stack.dart';
import 'package:gallery/views/pages/viewer/providers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class const EntryViewerPage({
  super.key,
  // provided collection should be a new instance specifically created
  // for the `EntryViewerPage` widget, so it can be safely disposed here
  final CollectionLens? collection,
  required final GalleryEntry initialEntry,
}) extends StatefulWidget {
  static const routeName = '/viewer';

  @override
  State<EntryViewerPage> createState() => _EntryViewerPageState();

  static Color getBackground(BuildContext context) {
    if (Theme.of(context).isDark) {
      return Colors.black;
    } else {
      return Colors.white;
    }
  }
}

class _EntryViewerPageState extends State<EntryViewerPage> {
  final ViewerController _viewerController = ViewerController();

  @override
  void dispose() {
    _viewerController.dispose();
    // provided collection should be a new instance specifically created
    // for the `EntryViewerPage` widget, so it can be safely disposed here
    widget.collection?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final collection = widget.collection;
    final Color backgroundColorValue;
    if (Navigator.canPop(context)) {
      backgroundColorValue = Colors.transparent;
    } else {
      backgroundColorValue = EntryViewerPage.getBackground(context);
    }
    return GalleryScaffold(
      body: MultiProvider(
        providers: [
          ViewStateConductorProvider(),
          VideoConductorProvider(collection: collection),
          MultiPageConductorProvider(),
        ],
        child: EntryViewerStack(
          collection: collection,
          initialEntry: widget.initialEntry,
          viewerController: _viewerController,
        ),
      ),
      backgroundColor: backgroundColorValue,
      resizeToAvoidBottomInset: false,
    );
  }
}
