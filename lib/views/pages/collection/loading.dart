import 'package:gallery/app/models/settings/settings.dart';
import 'package:gallery/app/models/source/collection_source.dart';
import 'package:gallery/app/models/source/events.dart';
import 'package:gallery/views/components/common/action_mixins/feedback.dart';
import 'package:gallery/views/components/common/extensions/build_context.dart';
import 'package:gallery/views/components/common/identity/empty.dart';
import 'package:material_ui/material_ui.dart';

class const LoadingEmptyContent({
  super.key,
  required final CollectionSource source,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final itemCountFormatter = settings.galleryLocale.decimalNumberFormat();
    final progressTextStyle = TextStyle(
      color: Theme.of(context).colorScheme.primary.withValues(alpha: .5),
      fontSize: 18,
    );

    return EmptyContent(
      text: context.l10n.sourceStateLoading,
      bottom: Padding(
        padding: const EdgeInsets.only(top: 16),
        child: Stack(
          alignment: .center,
          children: [
            const ReportProgressIndicator(),
            ValueListenableBuilder<ProgressEvent>(
              valueListenable: source.progressNotifier,
              builder: (context, progress, snapshot) {
                final done = progress.done;
                if (done > 0) {
                  return Text(itemCountFormatter.format(done), style: progressTextStyle);
                } else {
                  return const SizedBox();
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
