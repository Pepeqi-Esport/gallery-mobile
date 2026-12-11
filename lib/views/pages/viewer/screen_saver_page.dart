import 'package:gallery/app/models/filters/mime.dart';
import 'package:gallery/app/models/settings/settings.dart';
import 'package:gallery/app/models/source/collection_lens.dart';
import 'package:gallery/app/models/source/collection_source.dart';
import 'package:gallery/config/theme/icons.dart';
import 'package:gallery/views/components/common/basic/scaffold.dart';
import 'package:gallery/views/components/common/extensions/build_context.dart';
import 'package:gallery/views/components/common/identity/empty.dart';
import 'package:gallery/views/pages/viewer/controls/controller.dart';
import 'package:gallery/views/pages/viewer/entry_viewer_stack.dart';
import 'package:gallery/views/pages/viewer/providers.dart';
import 'package:magnifier/magnifier.dart';
import 'package:model/model.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class ScreenSaverPage extends StatefulWidget {
  static const routeName = '/screen_saver';

  final CollectionSource source;

  const new({
    super.key,
    required this.source,
  });

  @override
  State<ScreenSaverPage> createState() => _ScreenSaverPageState();
}

class _ScreenSaverPageState extends State<ScreenSaverPage> with WidgetsBindingObserver {
  late final ViewerController _viewerController;
  CollectionLens? _slideshowCollection;

  CollectionSource get source => widget.source;

  @override
  void initState() {
    super.initState();
    final ScaleReference refValue;
    if (settings.screenSaverFillScreen) {
      refValue = ScaleReference.covered;
    } else {
      refValue = ScaleReference.contained;
    }
    _viewerController = ViewerController(
      initialScale: ScaleLevel(ref: refValue),
      transition: settings.screenSaverTransition,
      repeat: true,
      autopilot: true,
      autopilotInterval: Duration(seconds: settings.screenSaverInterval),
      autopilotAnimatedZoom: settings.screenSaverAnimatedZoomEffect,
    );
    source.stateNotifier.addListener(_onSourceStateChanged);
    _initSlideshowCollection();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    source.stateNotifier.removeListener(_onSourceStateChanged);
    _viewerController.dispose();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == .resumed) {
      _viewerController.autopilot = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    Widget child;

    final collection = _slideshowCollection;
    if (collection == null) {
      child = const SizedBox();
    } else {
      final entries = collection.sortedEntries;
      if (entries.isEmpty) {
        child = EmptyContent(
          icon: AIcons.image,
          text: context.l10n.collectionEmptyImages,
          alignment: .center,
        );
      } else {
        child = MultiProvider(
          providers: [
            ViewStateConductorProvider(),
            VideoConductorProvider(),
            MultiPageConductorProvider(),
          ],
          child: EntryViewerStack(
            collection: collection,
            initialEntry: entries.first,
            viewerController: _viewerController,
          ),
        );
      }
    }

    return GalleryScaffold(
      body: child,
    );
  }

  void _onSourceStateChanged() {
    if (_slideshowCollection == null) {
      _initSlideshowCollection();
      if (_slideshowCollection != null) {
        setState(() {});
      }
    }
  }

  void _initSlideshowCollection() {
    if (!source.isReady || _slideshowCollection != null) return;

    final originalCollection = CollectionLens(
      source: source,
      filters: settings.screenSaverCollectionFilters,
    );
    var entries = List.of(originalCollection.sortedEntries);
    if (settings.screenSaverVideoPlayback == SlideshowVideoPlayback.skip) {
      entries = entries.where((entry) => !MimeFilter.video.test(entry)).toList();
    }
    entries.shuffle();
    _slideshowCollection = CollectionLens(
      source: originalCollection.source,
      listenToSource: false,
      // do not stack, so that all entries are part of the slideshow
      allowStacks: false,
      fixedSort: true,
      fixedSelection: entries,
    );
  }
}
