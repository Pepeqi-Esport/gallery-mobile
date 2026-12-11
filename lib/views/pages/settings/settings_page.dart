import 'package:gallery/app/models/settings/settings.dart';
import 'package:gallery/config/theme/durations.dart';
import 'package:gallery/views/components/common/extensions/media_query.dart';
import 'package:gallery/views/pages/settings/accessibility/accessibility.dart';
import 'package:gallery/views/pages/settings/display/display.dart';
import 'package:gallery/views/pages/settings/language/language.dart';
import 'package:gallery/views/pages/settings/navigation/navigation.dart';
import 'package:gallery/views/pages/settings/permissions/app_permissions.dart';
import 'package:gallery/views/pages/settings/privacy/privacy.dart';
import 'package:gallery/views/pages/settings/settings_definition.dart';
import 'package:gallery/views/pages/settings/settings_mobile_page.dart';
import 'package:gallery/views/pages/settings/settings_tv_page.dart';
import 'package:gallery/views/pages/settings/thumbnails/thumbnails.dart';
import 'package:gallery/views/pages/settings/video/video.dart';
import 'package:gallery/views/pages/settings/viewer/viewer.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class SettingsPage extends StatelessWidget {
  static const routeName = '/settings';

  static final List<SettingsSection> sections = [
    NavigationSection(),
    ThumbnailsSection(),
    ViewerSection(),
    VideoSection(),
    PrivacySection(),
    AppPermissionsSection(),
    AccessibilitySection(),
    DisplaySection(),
    LanguageSection(),
  ];

  const new({super.key});

  @override
  Widget build(BuildContext context) {
    if (settings.useTvLayout) {
      return const SettingsTvPage();
    } else {
      return const SettingsMobilePage();
    }
  }
}

class const SettingsListView({
  super.key,
  required final List<Widget> children,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Theme(
      data: theme.copyWith(
        textTheme: theme.textTheme.copyWith(
          // dense style font for tile subtitles, without modifying title font
          bodyMedium: const TextStyle(fontSize: 12),
        ),
      ),
      child: Selector<MediaQueryData, double>(
        selector: (context, mq) => mq.safeBottomPadding,
        builder: (context, safeBottomPadding, child) {
          final durations = context.watch<DurationsData>();
          return ListView(
            padding: const EdgeInsets.all(8) + EdgeInsets.only(bottom: safeBottomPadding),
            children: AnimationConfiguration.toStaggeredList(
              duration: durations.staggeredAnimation,
              delay: durations.staggeredAnimationDelay * timeDilation,
              childAnimationBuilder: (child) => SlideAnimation(
                verticalOffset: 50.0,
                child: FadeInAnimation(
                  child: child,
                ),
              ),
              children: children,
            ),
          );
        },
      ),
    );
  }
}
