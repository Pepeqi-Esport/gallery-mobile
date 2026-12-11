import 'package:material_ui/material_ui.dart';

/// Paints [loadingBuilder] immediately so route transitions stay responsive,
/// runs [prepare] only after that frame is on screen, then shows [contentBuilder].
class DeferredBody<T> extends StatefulWidget {
  final WidgetBuilder loadingBuilder;
  final T Function(BuildContext context) prepare;
  final Widget Function(BuildContext context, T data) contentBuilder;

  const new({
    super.key,
    required this.loadingBuilder,
    required this.prepare,
    required this.contentBuilder,
  });

  @override
  State<DeferredBody<T>> createState() => _DeferredBodyState<T>();
}

class _DeferredBodyState<T> extends State<DeferredBody<T>> {
  T? _data;
  var _ready = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _prepare());
  }

  Future<void> _prepare() async {
    // Wait until the loading UI has actually been presented.
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted) return;
    // One more yield so the route animation / first paint are not blocked.
    await Future<void>.delayed(Duration.zero);
    if (!mounted) return;

    final data = widget.prepare(context);
    if (!mounted) return;
    setState(() {
      _data = data;
      _ready = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_ready) return widget.loadingBuilder(context);
    return widget.contentBuilder(context, _data as T);
  }
}
