import 'package:gallery/views/components/common/grid/sections/section_layout.dart';
import 'package:collection/collection.dart';
import 'package:equatable/equatable.dart';

class const VariableExtentSectionLayout({
  required super.sectionKey,
  required super.firstIndex,
  required super.lastIndex,
  required super.minOffset,
  required super.maxOffset,
  required super.headerExtent,
  required final List<VariableExtentRowLayout> rows,
  required super.spacing,
  required super.builder,
}) extends SectionLayout {
  @override
  List<Object?> get props => [sectionKey, firstIndex, lastIndex, minOffset, maxOffset, headerExtent, rows, spacing];

  @override
  double indexToLayoutOffset(int index) {
    index -= bodyFirstIndex;
    if (index < 0) return minOffset;
    final num conditionalValue;
    if (index < rows.length) {
      conditionalValue = rows[index].minOffset;
    } else {
      conditionalValue = rows.lastOrNull?.maxOffset ?? 0;
    }
    return bodyMinOffset + (conditionalValue);
  }

  @override
  double indexToMainAxisExtent(int index) {
    index -= bodyFirstIndex;
    if (index < 0) return headerExtent;
    if (index >= rows.length) return 0;
    final row = rows[index];
    return row.maxOffset - row.minOffset;
  }

  @override
  int getMinChildIndexForScrollOffset(double scrollOffset) {
    scrollOffset -= bodyMinOffset;
    if (scrollOffset < 0) return firstIndex;
    return bodyFirstIndex + rows.indexWhere((v) => scrollOffset < v.maxOffset);
  }

  @override
  int getMaxChildIndexForScrollOffset(double scrollOffset) {
    scrollOffset -= bodyMinOffset;
    if (scrollOffset < 0) return firstIndex;
    final rowIndex = rows.indexWhere((v) => scrollOffset < v.maxOffset);
    final int conditionalValue2;
    if (rowIndex == -1) {
      conditionalValue2 = rows.length - 1;
    } else {
      conditionalValue2 = rowIndex;
    }
    return bodyFirstIndex + (conditionalValue2);
  }

  int sectionItemIndexToWidgetIndex(int itemIndex) => itemIndex;

  int sectionWidgetIndexToItemIndex(int widgetIndex) => widgetIndex;
}

class const VariableExtentRowLayout({
  required final int firstIndex,
  required final int lastIndex,
  required final double minOffset,
  required final double height,
  required final List<double> itemWidths,
}) extends Equatable {
  final double maxOffset = minOffset + height;

  @override
  List<Object?> get props => [firstIndex, lastIndex, minOffset, maxOffset, height, itemWidths];
}
