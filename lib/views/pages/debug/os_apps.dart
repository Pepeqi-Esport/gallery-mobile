import 'package:gallery/app/providers/image/app_icon_image_provider.dart';
import 'package:gallery/app/models/app_inventory.dart';
import 'package:gallery/app/services/common/services.dart';
import 'package:gallery/config/theme/colors.dart';
import 'package:gallery/views/components/common/basic/query_bar.dart';
import 'package:gallery/views/components/common/identity/expansion_tile.dart';
import 'package:gallery/views/pages/settings/language/locales.dart';
import 'package:gallery/views/pages/viewer/info/common.dart';
import 'package:collection/collection.dart';
import 'package:material_ui/material_ui.dart';

class const DebugOSAppSection({super.key}) extends StatefulWidget {
  @override
  State<DebugOSAppSection> createState() => _DebugOSAppSectionState();
}

class _DebugOSAppSectionState extends State<DebugOSAppSection> with AutomaticKeepAliveClientMixin {
  late Future<Set<Package>> _loader;
  final ValueNotifier<String> _queryNotifier = ValueNotifier('');
  final Map<String, Future<Color>> _colorLoaders = {};

  static const iconSize = 20.0;

  @override
  void initState() {
    super.initState();
    _loader = appService.getPackages();
  }

  @override
  void dispose() {
    _queryNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    return GalleryExpansionTile(
      title: 'OS Apps',
      locale: KnownLocale.english,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 8, right: 8, bottom: 8),
          child: FutureBuilder<Set<Package>>(
            future: _loader,
            builder: (context, snapshot) {
              if (snapshot.hasError) return Text(snapshot.error.toString());
              if (snapshot.connectionState != ConnectionState.done) return const SizedBox();
              final packages = snapshot.data!.toList()..sort((a, b) => compareAsciiUpperCase(a.packageName, b.packageName));
              final enabledTheme = IconTheme.of(context);
              final disabledTheme = enabledTheme.merge(const IconThemeData(opacity: .2));
              return Column(
                crossAxisAlignment: .start,
                children: [
                  QueryBar(queryNotifier: _queryNotifier),
                  ...packages.map((package) {
                    return ValueListenableBuilder<String>(
                      valueListenable: _queryNotifier,
                      builder: (context, query, child) {
                        if ({package.packageName, ...package.potentialDirs}.none((v) => v.toLowerCase().contains(query.toLowerCase()))) {
                          return const SizedBox();
                        }
                        final colorLoader = _colorLoaders.putIfAbsent(
                          package.packageName,
                          () async => await GalleryColorsData.appColorFromPackageName(package.packageName),
                        );
                        final IconThemeData dataValue;
                        if (package.categoryLauncher) {
                          dataValue = enabledTheme;
                        } else {
                          dataValue = disabledTheme;
                        }
                        final IconThemeData dataValue2;
                        if (package.isSystem) {
                          dataValue2 = enabledTheme;
                        } else {
                          dataValue2 = disabledTheme;
                        }
                        return Text.rich(
                          TextSpan(
                            children: [
                              WidgetSpan(
                                alignment: .middle,
                                child: Image(
                                  image: AppIconImage(
                                    packageName: package.packageName,
                                    size: iconSize,
                                  ),
                                  width: iconSize,
                                  height: iconSize,
                                ),
                              ),
                              TextSpan(
                                text: ' ${package.packageName}\n',
                                style: InfoRowGroup.keyStyle(context),
                              ),
                              WidgetSpan(
                                alignment: .middle,
                                child: FutureBuilder<Color>(
                                  future: colorLoader,
                                  builder: (context, snapshot) {
                                    return Container(
                                      foregroundDecoration: BoxDecoration(
                                        border: Border.all(
                                          color: snapshot.data ?? Colors.transparent,
                                          width: 2,
                                        ),
                                        borderRadius: const BorderRadius.all(Radius.circular(6)),
                                      ),
                                      width: 20,
                                      height: 20,
                                    );
                                  },
                                ),
                              ),
                              WidgetSpan(
                                alignment: .middle,
                                child: IconTheme(
                                  data: dataValue,
                                  child: const Icon(
                                    Icons.launch_outlined,
                                    size: iconSize,
                                  ),
                                ),
                              ),
                              WidgetSpan(
                                alignment: .middle,
                                child: IconTheme(
                                  data: dataValue2,
                                  child: const Icon(
                                    Icons.android,
                                    size: iconSize,
                                  ),
                                ),
                              ),
                              TextSpan(
                                text: ' ${package.potentialDirs.join(', ')}\n',
                                style: InfoRowGroup.valueStyle,
                              ),
                            ],
                          ),
                        );
                      },
                    );
                  }),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  @override
  bool get wantKeepAlive => true;
}
