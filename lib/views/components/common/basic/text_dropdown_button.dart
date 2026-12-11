import 'package:gallery/views/components/common/basic/text/icon_span.dart';
import 'package:material_ui/material_ui.dart';

class const TextDropdownButton<T>({
  super.key,
  required final List<T> values,
  required final String Function(T value) valueText,
  final IconData Function(T value)? valueIcon,
  final T? value,
  final Widget? underline,
  final bool isExpanded = false,
  final double? itemHeight = kMinInteractiveDimension,
  final Color? dropdownColor,
  final EdgeInsetsGeometry? padding,
  final double iconTextPadding = 8,
  required final ValueChanged<T?>? onChanged,
}) extends StatefulWidget {
  static TextStyle textStyle(BuildContext context) {
    final defaultDropdownStyle = Theme.of(context).textTheme.titleMedium!;
    return defaultDropdownStyle.copyWith(fontWeight: .normal);
  }

  @override
  State<TextDropdownButton<T>> createState() => _TextDropdownButtonState<T>();
}

class _TextDropdownButtonState<T> extends State<TextDropdownButton<T>> {
  @override
  Widget build(BuildContext context) {
    return DropdownButton(
      items: widget.values
          .map(
            (v) => DropdownMenuItem<T>(
              value: v,
              child: _buildItem(v, selected: false),
            ),
          )
          .toList(),
      selectedItemBuilder: (context) => widget.values
          .map(
            (v) => DropdownMenuItem<T>(
              value: v,
              child: _buildItem(v, selected: true),
            ),
          )
          .toList(),
      value: widget.value,
      style: TextDropdownButton.textStyle(context),
      underline: widget.underline,
      isExpanded: widget.isExpanded,
      itemHeight: widget.itemHeight,
      dropdownColor: widget.dropdownColor,
      padding: widget.padding,
      onChanged: widget.onChanged,
    );
  }

  Widget _buildItem(T value, {required bool selected}) {
    final text = widget.valueText(value);
    final icon = widget.valueIcon?.call(value);
    final bool? softWrap;
    if (selected) {
      softWrap = false;
    } else {
      softWrap = null;
    }
    final TextOverflow? overflow;
    if (selected) {
      overflow = TextOverflow.fade;
    } else {
      overflow = null;
    }

    Widget child;
    if (icon != null) {
      child = Text.rich(TextSpan(children: [IconSpan(icon: icon, padding: EdgeInsetsDirectional.only(end: widget.iconTextPadding, bottom: 2)), TextSpan(text: text)]), softWrap: softWrap, overflow: overflow);
    } else {
      child = Text(text, softWrap: softWrap, overflow: overflow);
    }

    if (selected) {
      child = Align(
        alignment: .centerStart,
        child: child,
      );
    }

    return child;
  }
}
