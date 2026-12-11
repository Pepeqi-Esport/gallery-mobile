import 'package:gallery/config/theme/themes.dart';
import 'package:gallery/views/components/common/extensions/build_context.dart';
import 'package:gallery/views/components/common/search/route.dart';
import 'package:gallery/views/pages/settings/settings_page.dart';
import 'package:gallery/views/pages/settings/settings_search_delegate.dart';
import 'package:material_ui/material_ui.dart';

class SettingsSearchPageRoute extends SearchPageRoute {
  new({
    required BuildContext context,
    super.background,
  }) : super(
         delegate: SettingsSearchDelegate(
           searchFieldLabel: context.l10n.settingsSearchFieldLabel,
           searchFieldStyle: Themes.searchFieldStyle(context),
           sections: SettingsPage.sections,
         ),
       );
}
