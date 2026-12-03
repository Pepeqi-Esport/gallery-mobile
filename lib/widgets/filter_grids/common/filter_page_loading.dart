import 'package:aves/app_mode.dart';
import 'package:aves/model/settings/settings.dart';
import 'package:aves/widgets/common/basic/scaffold.dart';
import 'package:aves/widgets/common/extensions/build_context.dart';
import 'package:aves/widgets/navigation/nav_bar/nav_bar.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

/// Lightweight first-frame shell for filter pages (Albums/Tags/…).
/// Avoids building the full filter grid while data is still being prepared.
class FilterPageLoadingShell extends StatelessWidget {
  final String title;

  const new({
    super.key,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary.withValues(alpha: .5);
    final canNavigate = context.select<ValueNotifier<AppMode>, bool>((v) => v.value.canNavigate);
    final showBottomNav = context.select<Settings, bool>((s) => s.enableBottomNavigationBar);

    return AvesScaffold(
      appBar: AppBar(
        title: Text(title),
        automaticallyImplyLeading: false,
      ),
      body: Center(
        child: Column(
          mainAxisSize: .min,
          children: [
            CircularProgressIndicator(
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: 20),
            Text(
              context.l10n.sourceStateLoading,
              style: TextStyle(
                color: primary,
                fontSize: 18,
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: (canNavigate && showBottomNav)
          ? const AppBottomNavBar(
              events: Stream.empty(),
            )
          : null,
      resizeToAvoidBottomInset: false,
      extendBody: true,
    );
  }
}
