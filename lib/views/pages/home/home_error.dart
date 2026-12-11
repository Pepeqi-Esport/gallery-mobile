import 'package:gallery/app/utils/locale/intl.dart';
import 'package:gallery/config/ref/mime_types.dart';
import 'package:gallery/app/services/common/services.dart';
import 'package:gallery/views/pages/about/bug_report.dart';
import 'package:gallery/views/components/common/action_mixins/feedback.dart';
import 'package:gallery/views/components/common/extensions/build_context.dart';
import 'package:gallery/views/components/common/identity/expansion_tile.dart';
import 'package:gallery/views/components/common/identity/buttons/outlined_button.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

class const HomeError({
  super.key,
  required final Object error,
  required final StackTrace stack,
}) extends StatefulWidget {
  @override
  State<HomeError> createState() => _HomeErrorState();
}

class _HomeErrorState extends State<HomeError> with FeedbackMixin {
  final ValueNotifier<String?> _expandedNotifier = ValueNotifier(null);

  @override
  void dispose() {
    _expandedNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final knownLocale = context.knownLocale;
    return SafeArea(
      bottom: false,
      child: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            sliver: SliverList(
              delegate: SliverChildListDelegate(
                [
                  GalleryExpansionTile(
                    title: 'Error',
                    locale: knownLocale,
                    expandedNotifier: _expandedNotifier,
                    showHighlight: false,
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(8),
                        child: SelectableText(
                          '${widget.error}:\n${widget.stack}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                    ],
                  ),
                  GalleryExpansionTile(
                    title: l10n.aboutBugSectionTitle,
                    locale: knownLocale,
                    expandedNotifier: _expandedNotifier,
                    showHighlight: false,
                    children: const [BugReportContent()],
                  ),
                  GalleryExpansionTile(
                    title: l10n.aboutDataUsageDatabase,
                    locale: knownLocale,
                    expandedNotifier: _expandedNotifier,
                    showHighlight: false,
                    children: [
                      Row(
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                            child: GalleryOutlinedButton(
                              label: l10n.settingsActionExport,
                              onPressed: () async {
                                final sourcePath = await localMediaDb.path;
                                final date = DateFormat('yyyyMMdd_HHmmss', IntlUtils.rootLocaleName).format(DateTime.now());
                                final success = await storageService.copyFile(
                                  basename: 'aves-database-$date',
                                  mimeType: MimeTypes.sqlite3,
                                  sourceUri: Uri.file(sourcePath).toString(),
                                );
                                if (success != null) {
                                  if (success) {
                                    showFeedback(context, FeedbackType.info, context.l10n.genericSuccessFeedback);
                                  } else {
                                    showFeedback(context, FeedbackType.warn, context.l10n.genericFailureFeedback);
                                  }
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
