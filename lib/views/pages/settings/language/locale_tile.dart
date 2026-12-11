import 'dart:ui' as ui;

import 'package:gallery/app/models/settings/settings.dart';
import 'package:gallery/config/theme/durations.dart';
import 'package:gallery/views/components/common/extensions/build_context.dart';
import 'package:gallery/views/pages/settings/language/locale_selection_page.dart';
import 'package:gallery/views/pages/settings/language/locales.dart';
import 'package:model/model.dart';
import 'package:collection/collection.dart';
import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class const LocaleTile({super.key}) extends StatelessWidget {
  static const systemLocaleOption = ui.Locale('system');

  static const List<String> settingKeys = [SettingKeys.localeKey];

  @override
  Widget build(BuildContext context) {
    return ListTile(
      // key is expected by test driver
      key: const Key('tile-language'),
      title: Text(context.l10n.settingsLanguageTile),
      subtitle: Selector<Settings, ui.Locale?>(
        selector: (context, s) => settings.basicLocale,
        builder: (context, locale, child) {
          final String conditionalValue;
          if (locale == null) {
            conditionalValue = context.l10n.settingsSystemDefault;
          } else {
            conditionalValue = getLocaleName(locale);
          }
          return Text(conditionalValue);
        },
      ),
      onTap: () async {
        final value = await Navigator.maybeOf(context)?.push<ui.Locale>(
          MaterialPageRoute(
            settings: const RouteSettings(name: LocaleSelectionPage.routeName),
            builder: (context) => const LocaleSelectionPage(),
          ),
        );
        // wait for the dialog to hide
        await Future.pause(ADurations.pageTransitionLoose * timeDilation);
        if (value != null) {
          if (value == systemLocaleOption) {
            settings.basicLocale = null;
          } else {
            settings.basicLocale = value;
          }
        }
      },
    );
  }

  static String getLocaleName(ui.Locale locale) {
    // the package `flutter_localized_locales` has the answer for all locales
    // but it comes with 3 MB of assets
    final bcp47 = locale.toLanguageTag();
    return KnownLocale.all.firstWhereOrNull((v) => v.bcp47 == bcp47)?.endonym ?? bcp47;
  }
}
