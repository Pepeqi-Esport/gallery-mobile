import 'dart:io';

import 'package:gallery/app/models/filters/covered/stored_album.dart';
import 'package:gallery/app/models/source/collection_source.dart';
import 'package:gallery/app/services/common/services.dart';
import 'package:gallery/config/theme/durations.dart';
import 'package:gallery/config/theme/icons.dart';
import 'package:gallery/views/pages/collection/loading.dart';
import 'package:gallery/views/components/common/identity/filter_chip.dart';
import 'package:gallery/views/components/common/identity/empty.dart';
import 'package:gallery/views/pages/explorer/app_bar.dart';
import 'package:gallery/views/pages/explorer/notifications.dart';
import 'package:gallery/views/components/navigation/nav_bar/nav_bar.dart';
import 'package:model/model.dart';
import 'package:collection/collection.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class const ExplorerContentItem({
  required final Directory directory,
  required final bool hasChildren,
}) implements Comparable<ExplorerContentItem> {
  @override
  int compareTo(ExplorerContentItem other) {
    final nameA = pContext.split(directory.path).last;
    final nameB = pContext.split(other.directory.path).last;
    return compareAsciiUpperCaseNatural(nameA, nameB);
  }
}

class const ExplorerPageBody({
  super.key,
  required final ValueNotifier<VolumeRelativeDirectory?> directoryNotifier,
  required final ValueNotifier<VolumeRelativeDirectory?> contentsDirectoryNotifier,
  required final ValueNotifier<List<ExplorerContentItem>> contentsNotifier,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: ValueListenableBuilder<List<ExplorerContentItem>>(
            valueListenable: contentsNotifier,
            builder: (context, contents, child) {
              final durations = context.watch<DurationsData>();
              final NeverScrollableScrollPhysics? physicsValue;
              if (contents.isEmpty) {
                physicsValue = const NeverScrollableScrollPhysics();
              } else {
                physicsValue = null;
              }
              final Widget conditionalValue;
              if (contents.isEmpty) {
                conditionalValue = SliverFillRemaining(hasScrollBody: false, child: _buildEmptyContent(context));
              } else {
                conditionalValue = AnimationLimiter(key: ValueKey(contents), child: SliverList.builder(itemBuilder: (context, index) {return AnimationConfiguration.staggeredList(position: index, duration: durations.staggeredAnimation, delay: durations.staggeredAnimationDelay * timeDilation, child: SlideAnimation(verticalOffset: 50.0, child: FadeInAnimation(child: _ExplorerContentLine(item: contents[index]))));}, itemCount: contents.length));
              }
              return CustomScrollView(
                primary: true,
                // workaround to prevent scrolling the app bar away
                // when there is no content and we use `SliverFillRemaining`
                physics: physicsValue,
                slivers: [
                  ExplorerAppBar(
                    key: const Key('appbar'),
                    directoryNotifier: directoryNotifier,
                    goToDir: (dir) => GoToDirectoryNotification(dir).dispatch(context),
                  ),
                  conditionalValue,
                  const NavBarPaddingSliver(),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  static String? getAlbumPath(CollectionSource source, FileSystemEntity content) {
    final contentPath = content.path.toLowerCase();
    return source.rawAlbums.firstWhereOrNull((v) => v.toLowerCase() == contentPath);
  }

  Widget _buildEmptyContent(BuildContext context) {
    final source = context.read<CollectionSource>();
    return ValueListenableBuilder<SourceState>(
      valueListenable: source.stateNotifier,
      builder: (context, sourceState, child) {
        if (sourceState == SourceState.loading) {
          return LoadingEmptyContent(source: source);
        }

        Widget? bottom;
        final dirPath = contentsDirectoryNotifier.value?.dirPath;
        if (dirPath != null) {
          final album = getAlbumPath(source, Directory(dirPath));
          if (album != null) {
            bottom = GalleryFilterChip(
              filter: StoredAlbumFilter(album, source.getStoredAlbumDisplayName(context, album)),
              maxWidth: double.infinity,
              onTap: (filter) => GoToCollectionPageNotification(filter).dispatch(context),
              onLongPress: null,
            );
          }
        }

        return EmptyContent(
          icon: AIcons.folder,
          text: '',
          bottom: bottom,
        );
      },
    );
  }
}

class const _ExplorerContentLine({required final ExplorerContentItem item}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final entity = item.directory;
    final entityPath = entity.path;

    final source = context.read<CollectionSource>();
    final albumPath = ExplorerPageBody.getAlbumPath(source, entity);
    final baseIconTheme = IconTheme.of(context);

    const leadingDim = GalleryFilterChip.minChipWidth;
    final Widget leadingValue;
    if (albumPath != null) {
      leadingValue = IconTheme.merge(data: baseIconTheme, child: GalleryFilterChip(filter: StoredAlbumFilter(albumPath, source.getStoredAlbumDisplayName(context, albumPath)), showText: false, maxWidth: leadingDim, onTap: (filter) {if (!context.mounted) return; GoToCollectionPageNotification(filter).dispatch(context);}, onLongPress: null));
    } else {
      leadingValue = const SizedBox(width: leadingDim, height: leadingDim, child: Icon(AIcons.folder));
    }
    final Icon? trailingValue;
    if (item.hasChildren) {
      trailingValue = const Icon(AIcons.next);
    } else {
      trailingValue = null;
    }
    return ListTile(
      leading: leadingValue,
      title: Text('${Unicode.FSI}${pContext.split(entityPath).last}${Unicode.PDI}'),
      trailing: trailingValue,
      onTap: () => GoToPathNotification(entityPath).dispatch(context),
    );
  }
}
