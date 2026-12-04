import 'package:aves/model/settings/settings.dart';
import 'package:aves/theme/themes.dart';
import 'package:aves/widgets/gallery_app.dart';
import 'package:aves/widgets/common/fx/borders.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:material_ui/material_ui.dart';

class MarkdownContainer extends StatefulWidget {
  final String data;
  final TextDirection? textDirection;
  final ScrollController? scrollController;

  static const double mobileMaxWidth = 460;

  const MarkdownContainer({
    super.key,
    required this.data,
    this.textDirection,
    this.scrollController,
  });

  @override
  State<MarkdownContainer> createState() => _MarkdownContainerState();
}

class _MarkdownContainerState extends State<MarkdownContainer> {
  ScrollController? _ownedController;

  ScrollController get _scrollController => widget.scrollController ?? (_ownedController ??= ScrollController());

  @override
  void dispose() {
    _ownedController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final useTvLayout = settings.useTvLayout;
    final scrollController = _scrollController;

    // TODO TLAD remove bridge when this is merged: https://github.com/foresightmobile/flutter_markdown_plus/pull/145
    // ignore: deprecated_member_use
    Widget child = MaterialUiCompatibilityBridge(
      child: Directionality(
        textDirection: widget.textDirection ?? Directionality.of(context),
        child: Markdown(
          data: widget.data,
          selectable: true,
          onTapLink: (text, href, title) => AvesApp.launchUrl(href),
          controller: scrollController,
          shrinkWrap: true,
        ),
      ),
    );

    if (!useTvLayout) {
      // Do not force thumbVisibility/interactive: true — Flutter asserts when the
      // Scrollbar's controller has no ScrollPosition yet (common on the first
      // frame of a shrinkWrap Markdown ListView, e.g. welcome page).
      child = ScrollConfiguration(
        behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
        child: Scrollbar(
          controller: scrollController,
          radius: const Radius.circular(16),
          child: child,
        ),
      );
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: Themes.secondLayerColor(context),
        border: Border.all(
          color: Theme.of(context).dividerColor,
          width: AvesBorder.curvedBorderWidth(context),
        ),
        borderRadius: const BorderRadius.all(Radius.circular(16)),
      ),
      constraints: BoxConstraints(maxWidth: useTvLayout ? double.infinity : MarkdownContainer.mobileMaxWidth),
      child: ClipRRect(
        borderRadius: const BorderRadius.all(Radius.circular(16)),
        child: child,
      ),
    );
  }
}
