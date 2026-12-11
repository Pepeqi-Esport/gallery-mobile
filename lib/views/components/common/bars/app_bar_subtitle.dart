import 'package:gallery/app/models/source/collection_source.dart';
import 'package:gallery/app/models/source/events.dart';
import 'package:gallery/config/theme/durations.dart';
import 'package:gallery/app/helpers/view/view.dart';
import 'package:gallery/views/components/common/extensions/build_context.dart';
import 'package:gallery/views/components/common/extensions/theme.dart';
import 'package:model/model.dart';
import 'package:material_ui/material_ui.dart';

class SourceStateAwareAppBarTitle extends StatelessWidget {
  final Widget title;
  final CollectionSource source;

  const new({
    super.key,
    required this.title,
    required this.source,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: .min,
      crossAxisAlignment: .start,
      children: [
        title,
        ValueListenableBuilder<SourceState>(
          valueListenable: source.stateNotifier,
          builder: (context, sourceState, child) {
            final Widget childValue;
            if (sourceState == SourceState.ready) {
              childValue = const SizedBox();
            } else {
              childValue = SourceStateSubtitle(source: source);
            }
            return AnimatedSwitcher(
              duration: ADurations.appBarTitleAnimation,
              transitionBuilder: (child, animation) => FadeTransition(
                opacity: animation,
                child: SizeTransition(
                  sizeFactor: animation,
                  child: child,
                ),
              ),
              child: childValue,
            );
          },
        ),
      ],
    );
  }
}

class SourceStateSubtitle extends StatelessWidget {
  final CollectionSource source;

  const new({
    super.key,
    required this.source,
  });

  @override
  Widget build(BuildContext context) {
    final sourceState = source.state;
    final subtitle = sourceState.getName(context.l10n);
    if (subtitle == null) return const SizedBox();

    final theme = Theme.of(context);
    return DefaultTextStyle.merge(
      style: theme.textTheme.bodySmall!.copyWith(fontFeatures: const [FontFeature.disable('smcp')]),
      child: ValueListenableBuilder<ProgressEvent>(
        valueListenable: source.progressNotifier,
        builder: (context, progress, snapshot) {
          return Text.rich(
            TextSpan(
              children: [
                TextSpan(text: subtitle),
                if (progress.total != 0 && sourceState != SourceState.locatingCountries) ...[
                  const WidgetSpan(child: SizedBox(width: 8)),
                  TextSpan(
                    text: '${progress.done}/${progress.total}',
                    style: TextStyle(color: theme.isDark ? Colors.white30 : Colors.black26),
                  ),
                ],
              ],
            ),
            softWrap: false,
            overflow: .fade,
            maxLines: 1,
          );
        },
      ),
    );
  }
}
