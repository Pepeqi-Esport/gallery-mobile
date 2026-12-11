import 'dart:io';

import 'package:gallery/app/models/entry/entry.dart';
import 'package:gallery/app/models/entry/extensions/props.dart';
import 'package:gallery/config/theme/icons.dart';
import 'package:gallery/views/components/common/extensions/build_context.dart';
import 'package:gallery/views/components/common/identity/empty.dart';
import 'package:gallery/views/pages/viewer/entry_viewer_page.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

class ErrorView extends StatefulWidget {
  final GalleryEntry entry;
  final VoidCallback onTap;

  const new({
    super.key,
    required this.entry,
    required this.onTap,
  });

  @override
  State<ErrorView> createState() => _ErrorViewState();
}

class _ErrorViewState extends State<ErrorView> {
  late Future<bool> _exists;

  GalleryEntry get entry => widget.entry;

  @override
  void initState() {
    super.initState();
    final path = entry.storagePath;
    if (path != null) {
      _exists = File(path).exists();
    } else {
      _exists = SynchronousFuture(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => widget.onTap(),
      // use container to expand constraints, so that the user can tap anywhere
      child: Container(
        // opaque to cover potential lower quality layer below
        color: EntryViewerPage.getBackground(context),
        child: FutureBuilder<bool>(
          future: _exists,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) return const SizedBox();
            final exists = snapshot.data!;
            final IconData iconValue;
            if (exists) {
              iconValue = AIcons.error;
            } else {
              iconValue = AIcons.broken;
            }
            final String textValue;
            if (exists) {
              textValue = context.l10n.viewerErrorUnknown;
            } else {
              textValue = context.l10n.viewerErrorDoesNotExist;
            }
            return EmptyContent(
              icon: iconValue,
              text: textValue,
              alignment: .center,
              safeBottom: false,
            );
          },
        ),
      ),
    );
  }
}
