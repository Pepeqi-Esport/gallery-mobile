import 'package:gallery/app/models/settings/settings.dart';
import 'package:gallery/views/components/common/basic/scaffold.dart';
import 'package:gallery/views/components/common/extensions/build_context.dart';
import 'package:gallery/views/pages/settings/settings_definition.dart';
import 'package:gallery/views/pages/settings/video/video.dart';
import 'package:material_ui/material_ui.dart';

class VideoSettingsPage extends StatefulWidget {
  static const routeName = '/settings/video';

  const new({super.key});

  @override
  State<VideoSettingsPage> createState() => _VideoSettingsPageState();
}

class _VideoSettingsPageState extends State<VideoSettingsPage> {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GalleryScaffold(
      appBar: AppBar(
        automaticallyImplyLeading: !settings.useTvLayout,
        title: Text(context.l10n.settingsVideoPageTitle),
      ),
      body: Theme(
        data: theme.copyWith(
          textTheme: theme.textTheme.copyWith(
            // dense style font for tile subtitles, without modifying title font
            bodyMedium: const TextStyle(fontSize: 12),
          ),
        ),
        child: SafeArea(
          child: FutureBuilder<List<SettingsTile>>(
            future: VideoSection(standalonePage: true).tiles(context),
            builder: (context, snapshot) {
              final tiles = snapshot.data;
              if (tiles == null) return const SizedBox();

              return ListView(
                children: tiles.map((v) => v.build(context)).toList(),
              );
            },
          ),
        ),
      ),
    );
  }
}
