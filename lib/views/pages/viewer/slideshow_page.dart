import 'package:gallery/config/app_mode.dart';
import 'package:gallery/app/models/entry/entry.dart';
import 'package:gallery/app/models/filters/covered/stored_album.dart';
import 'package:gallery/app/models/filters/mime.dart';
import 'package:gallery/app/models/settings/settings.dart';
import 'package:gallery/app/models/source/collection_lens.dart';
import 'package:gallery/app/models/source/collection_source.dart';
import 'package:gallery/config/theme/icons.dart';
import 'package:gallery/views/pages/collection/collection_page.dart';
import 'package:gallery/views/components/common/basic/scaffold.dart';
import 'package:gallery/views/components/common/extensions/build_context.dart';
import 'package:gallery/views/components/common/identity/empty.dart';
import 'package:gallery/views/pages/settings/viewer/slideshow_page.dart';
import 'package:gallery/views/pages/viewer/controls/controller.dart';
import 'package:gallery/views/pages/viewer/entry_viewer_stack.dart';
import 'package:gallery/views/pages/viewer/providers.dart';
import 'package:magnifier/magnifier.dart';
import 'package:model/model.dart';
import 'package:collection/collection.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class const SlideshowPage({
  super.key,
  // do not pass a collection, as it may change section/sort
  required final CollectionSource source,
  required final List<GalleryEntry> sortedEntries,
}) extends StatefulWidget {
  static const routeName = '/collection/slideshow';

  @override
  State<SlideshowPage> createState() => _SlideshowPageState();
}

class _SlideshowPageState extends State<SlideshowPage> {
  final ValueNotifier<AppMode> _appModeNotifier = ValueNotifier(.slideshow);
  late ViewerController _viewerController;
  late CollectionLens _slideshowCollection;
  GalleryEntry? _initialEntry;

  CollectionSource get source => widget.source;

  @override
  void initState() {
    super.initState();
    _initViewerController(autopilot: true);
    _initSlideshowCollection();
    _initialEntry = _slideshowCollection.sortedEntries.firstOrNull;
  }

  @override
  void dispose() {
    _appModeNotifier.dispose();
    _disposeViewerController();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final initialEntry = _initialEntry;
    final StatelessWidget bodyValue;
    if (initialEntry == null) {
      bodyValue = EmptyContent(icon: AIcons.image, text: context.l10n.collectionEmptyImages, alignment: .center);
    } else {
      bodyValue = MultiProvider(providers: [ViewStateConductorProvider(), VideoConductorProvider(), MultiPageConductorProvider()], child: NotificationListener<SlideshowActionNotification>(onNotification: (notification) {_onActionSelected(notification.action); return true;}, child: EntryViewerStack(key: ValueKey(_viewerController), collection: _slideshowCollection, initialEntry: initialEntry, viewerController: _viewerController)));
    }
    return ListenableProvider<ValueNotifier<AppMode>>.value(
      value: _appModeNotifier,
      child: GalleryScaffold(
        body: bodyValue,
      ),
    );
  }

  void _initViewerController({required bool autopilot}) {
    final ScaleReference refValue;
    if (settings.slideshowFillScreen) {
      refValue = ScaleReference.covered;
    } else {
      refValue = ScaleReference.contained;
    }
    _viewerController = ViewerController(
      initialScale: ScaleLevel(ref: refValue),
      transition: settings.slideshowTransition,
      repeat: settings.slideshowRepeat,
      autopilot: autopilot,
      autopilotInterval: Duration(seconds: settings.slideshowInterval),
      autopilotAnimatedZoom: settings.slideshowAnimatedZoomEffect,
    );
  }

  void _disposeViewerController() => _viewerController.dispose();

  void _initSlideshowCollection() {
    var entries = List.of(widget.sortedEntries);
    if (settings.slideshowVideoPlayback == SlideshowVideoPlayback.skip) {
      entries = entries.where((entry) => !MimeFilter.video.test(entry)).toList();
    }
    if (settings.slideshowShuffle) {
      entries.shuffle();
    }
    _slideshowCollection = CollectionLens(
      source: source,
      listenToSource: false,
      // do not stack, so that all entries are part of the slideshow
      allowStacks: false,
      fixedSort: true,
      fixedSelection: entries,
    );
  }

  void _onActionSelected(SlideshowAction action) {
    switch (action) {
      case .resume:
        _viewerController.autopilot = true;
      case .showInCollection:
        _showInCollection();
      case .cast:
        // ignore, as it should be handled at the viewer level
        break;
      case .settings:
        _showSettings(context);
    }
  }

  void _showInCollection() {
    final currentEntry = _viewerController.entryNotifier.value;
    if (currentEntry == null) return;

    final album = currentEntry.directory;
    final uri = currentEntry.uri;

    Navigator.maybeOf(context)?.pushAndRemoveUntil(
      MaterialPageRoute(
        settings: const RouteSettings(name: CollectionPage.routeName),
        builder: (context) => CollectionPage(
          source: source,
          filters: album != null ? {StoredAlbumFilter(album, source.getStoredAlbumDisplayName(context, album))} : null,
          highlightTest: (entry) => entry.uri == uri,
        ),
      ),
      (route) => false,
    );
  }

  (bool, bool) get collectionSettings => (settings.slideshowShuffle, settings.slideshowVideoPlayback == SlideshowVideoPlayback.skip);

  Future<void> _showSettings(BuildContext context) async {
    final oldCollectionSettings = collectionSettings;
    final currentEntry = _viewerController.entryNotifier.value;

    await Navigator.maybeOf(context)?.push(
      MaterialPageRoute(
        settings: const RouteSettings(name: ViewerSlideshowPage.routeName),
        builder: (context) => const ViewerSlideshowPage(),
      ),
    );

    _disposeViewerController();
    _initViewerController(autopilot: false);
    if (oldCollectionSettings != collectionSettings) {
      _initSlideshowCollection();
    }
    final slideshowEntries = _slideshowCollection.sortedEntries;
    if (slideshowEntries.contains(currentEntry)) {
      _initialEntry = currentEntry;
    } else {
      _initialEntry = slideshowEntries.firstOrNull;
    }
    setState(() {});
  }
}

class SlideshowActionNotification(final SlideshowAction action) extends Notification;
