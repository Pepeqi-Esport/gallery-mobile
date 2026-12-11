import 'package:gallery/app/models/filters/container/tag_group.dart';
import 'package:gallery/app/models/filters/covered/covered.dart';
import 'package:gallery/app/models/filters/filters.dart';
import 'package:gallery/config/theme/icons.dart';
import 'package:gallery/views/components/common/extensions/build_context.dart';
import 'package:flutter/widgets.dart';

class TagFilter extends CollectionFilter with CoveredFilter, TagBaseFilter {
  static const type = 'tag';

  final String tag;
  late final EntryPredicate _test;

  @override
  List<Object?> get props => [tag, reversed];

  new(this.tag, {super.reversed = false}) {
    if (tag.isEmpty) {
      _test = (entry) => entry.tags.isEmpty;
    } else {
      _test = (entry) => entry.tags.contains(tag);
    }
  }

  factory fromMap(Map<String, Object?> json) {
    return TagFilter(
      json['tag'] as String,
      reversed: json['reversed'] as bool? ?? false,
    );
  }

  @override
  Map<String, Object?> toJsonMap() => {
    'type': type,
    'tag': tag,
    if (reversed) 'reversed': reversed,
  };

  @override
  EntryPredicate get positiveTest => _test;

  @override
  bool get exclusiveProp => false;

  @override
  String get universalLabel => tag;

  @override
  String getLabel(BuildContext context) {
    if (tag.isEmpty) {
      return context.l10n.filterNoTagLabel;
    } else {
      return tag;
    }
  }

  @override
  Widget? iconBuilder(BuildContext context, double size, {bool allowGenericIcon = true}) {
    if (allowGenericIcon) {
      final IconData conditionalValue;
      if (tag.isEmpty) {
        conditionalValue = AIcons.tagUntagged;
      } else {
        conditionalValue = AIcons.tag;
      }
      return Icon(conditionalValue, size: size);
    } else {
      return null;
    }
  }

  @override
  String get category => type;

  @override
  String get key => '$type-$reversed-$tag';
}
