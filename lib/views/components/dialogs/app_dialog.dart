import 'package:gallery/app/models/settings/settings.dart';
import 'package:gallery/config/theme/themes.dart';
import 'package:gallery/views/components/common/extensions/build_context.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class GalleryDialog extends StatefulWidget {
  static const confirmationRouteName = '/dialog/confirmation';
  static const warningRouteName = '/dialog/warning';

  final String? title;
  final ScrollController? scrollController;
  final List<Widget>? scrollableContent;
  final double horizontalContentPadding;
  final Widget? content;
  final List<Widget> actions;
  final MainAxisAlignment? actionsAlignment;
  final OverflowBarAlignment? actionsOverflowAlignment;

  static const Radius cornerRadius = Radius.circular(24);
  static const double defaultHorizontalContentPadding = 24;
  static const double controlCaptionPadding = 16;
  static const double borderWidth = 1.0;
  static const EdgeInsets actionsPadding = EdgeInsets.symmetric(vertical: 4, horizontal: 16);
  static const EdgeInsets buttonPadding = EdgeInsets.symmetric(horizontal: 8);

  const new({
    super.key,
    this.title,
    this.scrollController,
    this.scrollableContent,
    this.horizontalContentPadding = defaultHorizontalContentPadding,
    this.content,
    this.actions = const [],
    this.actionsAlignment,
    this.actionsOverflowAlignment,
  }) : assert((scrollableContent != null) ^ (content != null));

  @override
  State<GalleryDialog> createState() => _GalleryDialogState();

  static Decoration contentDecoration(BuildContext context) => BoxDecoration(
    border: Border(
      bottom: Divider.createBorderSide(context, width: borderWidth),
    ),
  );

  static ShapeBorder shape(BuildContext context) {
    return RoundedRectangleBorder(
      side: Divider.createBorderSide(context, width: borderWidth),
      borderRadius: const BorderRadius.all(cornerRadius),
    );
  }
}

class _GalleryDialogState extends State<GalleryDialog> {
  final ScrollController _internalScrollController = ScrollController();

  ScrollController get scrollController => widget.scrollController ?? _internalScrollController;

  @override
  void dispose() {
    _internalScrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.title;
    final Padding? titleValue;
    if (title != null) {
      titleValue = Padding(padding: const EdgeInsets.symmetric(horizontal: GalleryDialog.borderWidth), child: DialogTitle(title: title));
    } else {
      titleValue = null;
    }
    final EdgeInsets contentPaddingValue;
    if (widget.scrollableContent != null) {
      contentPaddingValue = EdgeInsets.zero;
    } else {
      contentPaddingValue = EdgeInsets.only(left: widget.horizontalContentPadding, top: 20, right: widget.horizontalContentPadding);
    }
    return AlertDialog(
      title: titleValue,
      titlePadding: EdgeInsets.zero,
      // the `scrollable` flag of `AlertDialog` makes it
      // scroll both the title and the content together,
      // and overflow feedback ignores the dialog shape,
      // so we restrict scrolling to the content instead
      content: _buildContent(context),
      contentPadding: contentPaddingValue,
      actions: widget.actions,
      actionsAlignment: widget.actionsAlignment,
      actionsOverflowAlignment: widget.actionsOverflowAlignment,
      actionsPadding: GalleryDialog.actionsPadding,
      buttonPadding: GalleryDialog.buttonPadding,
      // clipping to prevent highlighted material to bleed through rounded corners
      clipBehavior: Clip.antiAlias,
      shape: GalleryDialog.shape(context),
    );
  }

  Widget _buildContent(BuildContext context) {
    final content = widget.content;
    if (content != null) {
      return content;
    }

    final scrollableContent = widget.scrollableContent;
    if (scrollableContent != null) {
      Widget child = ListView(
        controller: scrollController,
        shrinkWrap: true,
        children: scrollableContent,
      );

      if (!settings.useTvLayout) {
        // Avoid thumbVisibility/interactive: true — Flutter asserts if the
        // controller has no ScrollPosition on the first frame (shrinkWrap ListView).
        child = Scrollbar(
          controller: scrollController,
          radius: const Radius.circular(16),
          notificationPredicate: (notification) {
            // as of Flutter v3.0.1, the `Scrollbar` does not only respond to the nearest `ScrollView`
            // despite the `defaultScrollNotificationPredicate` checking notification depth,
            // as the notifications coming from the controller in `ListWheelScrollView` in `WheelSelector` still have a depth of 0.
            // Cancelling notification bubbling seems ineffective, so we check the metrics type as a workaround.
            return defaultScrollNotificationPredicate(notification) && notification.metrics is! FixedExtentMetrics;
          },
          child: child,
        );
      }

      return Container(
        // padding to avoid transparent border overlapping
        padding: const EdgeInsets.symmetric(horizontal: GalleryDialog.borderWidth),
        // workaround because the dialog tries
        // to size itself to the content intrinsic size,
        // but the `ListView` viewport does not have one
        width: MediaQuery.sizeOf(context).width / 2,
        child: DecoratedBox(
          decoration: GalleryDialog.contentDecoration(context),
          child: child,
        ),
      );
    }

    return const SizedBox();
  }
}

class DialogTitle extends StatelessWidget {
  final String title;

  const new({
    super.key,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: .center,
      padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
      decoration: GalleryDialog.contentDecoration(context),
      child: Text(
        title,
        textAlign: .center,
      ),
    );
  }
}

Future<void> showNoMatchingAppDialog(BuildContext context) => showWarningDialog(
  context: context,
  message: context.l10n.noMatchingAppDialogMessage,
);

Future<void> showWarningDialog({
  required BuildContext context,
  required String message,
}) => showGalleryDialog<void>(
  context: context,
  builder: (context) => GalleryMessageDialog.info(message),
  routeSettings: const RouteSettings(name: GalleryDialog.warningRouteName),
);

Future<T?> showGalleryDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool barrierDismissible = true,
  Color? barrierColor,
  String? barrierLabel,
  bool useSafeArea = true,
  bool useRootNavigator = true,
  RouteSettings? routeSettings,
  Offset? anchorPoint,
  TraversalEdgeBehavior? traversalEdgeBehavior,
  bool fullscreenDialog = false,
  bool? requestFocus,
}) {
  final animate = context.read<Settings>().animate;
  final AnimationStyle? animationStyle;
  if (animate) {
    animationStyle = null;
  } else {
    animationStyle = AnimationStyle.noAnimation;
  }

  return showDialog<T>(
    context: context,
    builder: builder,
    barrierDismissible: barrierDismissible,
    barrierColor: barrierColor,
    barrierLabel: barrierLabel,
    useSafeArea: useSafeArea,
    useRootNavigator: useRootNavigator,
    routeSettings: routeSettings,
    anchorPoint: anchorPoint,
    traversalEdgeBehavior: traversalEdgeBehavior,
    fullscreenDialog: fullscreenDialog,
    requestFocus: requestFocus,
    animationStyle: animationStyle,
  );
}

class CancelButton<T> extends StatelessWidget {
  final String? text;
  final T? result;

  const new({
    super.key,
    this.text,
    this.result,
  });

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: () => Navigator.maybeOf(context)?.pop<T>(result),
      // MD2 button labels were upper case but they are lower case in MD3
      child: Text(text ?? Themes.asButtonLabel(context.l10n.cancelTooltip)),
    );
  }
}

class OkButton<T> extends StatelessWidget {
  final String? text;
  final T? result;

  const new({
    super.key,
    this.text,
    this.result,
  });

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: () => Navigator.maybeOf(context)?.pop<T>(result),
      // MD2 button labels were upper case but they are lower case in MD3
      child: Text(text ?? Themes.asButtonLabel(MaterialLocalizations.of(context).okButtonLabel)),
    );
  }
}

class GalleryMessageDialog extends StatelessWidget {
  final String message;
  final List<Widget> actions;

  const new({
    super.key,
    required this.message,
    required this.actions,
  });

  factory info(String message) {
    return GalleryMessageDialog(
      message: message,
      actions: const [OkButton()],
    );
  }

  @override
  Widget build(BuildContext context) {
    return GalleryDialog(
      content: Text(message),
      actions: actions,
    );
  }
}
