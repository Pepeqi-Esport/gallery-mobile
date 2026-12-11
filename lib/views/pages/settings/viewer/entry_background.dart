import 'package:gallery/app/models/settings/enums/entry_background.dart';
import 'package:gallery/views/components/common/basic/color_indicator.dart';
import 'package:gallery/views/components/common/fx/checkered_decoration.dart';
import 'package:model/model.dart';
import 'package:material_ui/material_ui.dart';

class EntryBackgroundSelector extends StatefulWidget {
  final ValueGetter<EntryBackground> getter;
  final ValueSetter<EntryBackground> setter;

  const new({
    super.key,
    required this.getter,
    required this.setter,
  });

  @override
  State<EntryBackgroundSelector> createState() => _EntryBackgroundSelectorState();
}

class _EntryBackgroundSelectorState extends State<EntryBackgroundSelector> {
  @override
  Widget build(BuildContext context) {
    return DropdownButtonHideUnderline(
      child: DropdownButton<EntryBackground>(
        items: _buildItems(context),
        value: widget.getter(),
        onChanged: (selected) {
          if (selected != null) {
            widget.setter(selected);
            setState(() {});
          }
        },
      ),
    );
  }

  List<DropdownMenuItem<EntryBackground>> _buildItems(BuildContext context) {
    return [
      EntryBackground.white,
      EntryBackground.black,
      EntryBackground.checkered,
    ].map((selected) {
      final Color? valueValue;
      if (selected.isColor) {
        valueValue = selected.color;
      } else {
        valueValue = null;
      }
      final ClipOval? childValue;
      if (selected == EntryBackground.checkered) {
        childValue = ClipOval(child: CustomPaint(painter: CheckeredPainter(checkSize: ColorIndicator.radius)));
      } else {
        childValue = null;
      }
      return DropdownMenuItem<EntryBackground>(
        value: selected,
        child: ColorIndicator(
          value: valueValue,
          child: childValue,
        ),
      );
    }).toList();
  }
}
