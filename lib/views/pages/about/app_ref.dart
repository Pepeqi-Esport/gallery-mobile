import 'package:gallery/app/models/device.dart';
import 'package:gallery/config/theme/icons.dart';
import 'package:gallery/config/theme/styles.dart';
import 'package:gallery/views/pages/about/policy_page.dart';
import 'package:gallery/views/components/common/basic/link_chip.dart';
import 'package:gallery/views/components/common/extensions/build_context.dart';
import 'package:gallery/views/components/common/identity/logo.dart';
import 'package:material_ui/material_ui.dart';

class AppReference extends StatelessWidget {
  /// Upstream docs still useful for FAQ / troubleshooting (this fork is Gallery).
  static const docsBase = 'https://github.com/deckerst/aves';
  static const faq = '$docsBase/wiki/FAQ';

  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        children: [
          _buildAppLine(context),
          const SizedBox(height: 16),
          Wrap(
            alignment: .center,
            spacing: 16,
            crossAxisAlignment: .center,
            children: AppReference.buildLinks(context),
          ),
        ],
      ),
    );
  }

  Widget _buildAppLine(BuildContext context) {
    final textScaler = MediaQuery.textScalerOf(context);
    final appName = context.l10n.appName;
    const fontSize = 20.0;
    final appTitleStyle = AStyles.appNameStyle(context, appName).copyWith(
      fontSize: fontSize,
      fontWeight: .normal,
    );

    return Row(
      mainAxisSize: .min,
      spacing: 8,
      children: [
        GalleryLogo(
          size: textScaler.scale(fontSize) * 1.3,
        ),
        Text(
          appName,
          style: appTitleStyle,
        ),
        Text(
          device.packageVersion,
          style: appTitleStyle,
        ),
      ],
    );
  }

  static List<Widget> buildLinks(BuildContext context) {
    final l10n = context.l10n;
    return [
      LinkChip(
        leading: const Icon(
          AIcons.privacy,
          size: 22,
        ),
        text: l10n.aboutLinkPolicy,
        onTap: () => _goToPolicyPage(context),
      ),
    ];
  }

  static void _goToPolicyPage(BuildContext context) {
    Navigator.maybeOf(context)?.push(
      MaterialPageRoute(
        settings: const RouteSettings(name: PolicyPage.routeName),
        builder: (context) => const PolicyPage(),
      ),
    );
  }
}
