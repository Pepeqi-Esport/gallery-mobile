import 'package:gallery/views/pages/about/app_ref.dart';
import 'package:gallery/views/pages/about/bug_report.dart';
import 'package:gallery/views/pages/about/credits.dart';
import 'package:gallery/views/pages/about/data_usage.dart';
import 'package:gallery/views/pages/about/licenses.dart';
import 'package:gallery/views/pages/about/translators.dart';
import 'package:gallery/views/components/common/basic/insets.dart';
import 'package:gallery/views/components/common/basic/scaffold.dart';
import 'package:gallery/views/components/common/extensions/build_context.dart';
import 'package:material_ui/material_ui.dart';

class AboutMobilePage extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return GalleryScaffold(
      appBar: AppBar(
        title: Text(context.l10n.aboutPageTitle),
      ),
      body: GestureAreaProtectorStack(
        child: SafeArea(
          bottom: false,
          child: CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.only(top: 16),
                sliver: SliverList(
                  delegate: SliverChildListDelegate(
                    [
                      const AppReference(),
                      const Divider(),
                      const BugReport(),
                      const Divider(),
                      const AboutDataUsage(),
                      const Divider(),
                      const AboutCredits(),
                      const Divider(),
                      const AboutTranslators(),
                      const Divider(),
                    ],
                  ),
                ),
              ),
              const Licenses(),
              const SafeBottomPaddingSliver(),
            ],
          ),
        ),
      ),
    );
  }
}
