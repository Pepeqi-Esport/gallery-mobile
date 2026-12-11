import 'package:gallery/app/models/entry/entry.dart';
import 'package:gallery/app/models/entry/extensions/favourites.dart';
import 'package:gallery/app/models/favourites.dart';
import 'package:gallery/app/models/settings/settings.dart';
import 'package:gallery/config/theme/colors.dart';
import 'package:gallery/config/theme/icons.dart';
import 'package:gallery/views/components/common/basic/popup/menu_row.dart';
import 'package:gallery/views/components/common/extensions/build_context.dart';
import 'package:gallery/views/components/common/fx/sweeper.dart';
import 'package:gallery/views/components/common/identity/buttons/captioned_button.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class const FavouriteToggler({
  super.key,
  required final Set<GalleryEntry> entries,
  final bool isMenuItem = false,
  final FocusNode? focusNode,
  final VoidCallback? onPressed,
}) extends StatefulWidget {
  @override
  State<FavouriteToggler> createState() => _FavouriteTogglerState();
}

class _FavouriteTogglerState extends State<FavouriteToggler> {
  final ValueNotifier<bool> _isFavouriteNotifier = ValueNotifier(false);

  Set<GalleryEntry> get entries => widget.entries;

  static const isFavouriteIcon = Icon(AIcons.favourite, fill: 1);
  static const isNotFavouriteIcon = Icon(AIcons.favourite, fill: 0);

  @override
  void initState() {
    super.initState();
    favourites.addListener(_onChanged);
    _onChanged();
  }

  @override
  void didUpdateWidget(covariant FavouriteToggler oldWidget) {
    super.didUpdateWidget(oldWidget);
    _onChanged();
  }

  @override
  void dispose() {
    favourites.removeListener(_onChanged);
    _isFavouriteNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: _isFavouriteNotifier,
      builder: (context, isFavourite, child) {
        if (widget.isMenuItem) {
          if (isFavourite) {
            return MenuRow(text: context.l10n.entryActionRemoveFavourite, icon: isFavouriteIcon);
          } else {
            return MenuRow(text: context.l10n.entryActionAddFavourite, icon: isNotFavouriteIcon);
          }
        }
        final animate = context.select<Settings, bool>((v) => v.animate);
        final Icon iconValue;
        if (isFavourite) {
          iconValue = isFavouriteIcon;
        } else {
          iconValue = isNotFavouriteIcon;
        }
        final String tooltipValue;
        if (isFavourite) {
          tooltipValue = context.l10n.entryActionRemoveFavourite;
        } else {
          tooltipValue = context.l10n.entryActionAddFavourite;
        }
        return Stack(
          alignment: .center,
          children: [
            IconButton(
              icon: iconValue,
              onPressed: widget.onPressed,
              focusNode: widget.focusNode,
              tooltip: tooltipValue,
            ),
            if (animate)
              Sweeper(
                key: ValueKey(entries.length == 1 ? entries.first : entries.length),
                builder: (context) => Icon(
                  AIcons.favourite,
                  fill: 0,
                  color: context.select<GalleryColorsData, Color>((v) => v.favourite),
                ),
                toggledNotifier: _isFavouriteNotifier,
              ),
          ],
        );
      },
    );
  }

  void _onChanged() {
    _isFavouriteNotifier.value = entries.isNotEmpty && entries.every((entry) => entry.isFavourite);
  }
}

class const FavouriteTogglerCaption({
  super.key,
  required final Set<GalleryEntry> entries,
  required final bool enabled,
}) extends StatefulWidget {
  @override
  State<FavouriteTogglerCaption> createState() => _FavouriteTogglerCaptionState();
}

class _FavouriteTogglerCaptionState extends State<FavouriteTogglerCaption> {
  final ValueNotifier<bool> _isFavouriteNotifier = ValueNotifier(false);

  Set<GalleryEntry> get entries => widget.entries;

  @override
  void initState() {
    super.initState();
    favourites.addListener(_onChanged);
    _onChanged();
  }

  @override
  void didUpdateWidget(covariant FavouriteTogglerCaption oldWidget) {
    super.didUpdateWidget(oldWidget);
    _onChanged();
  }

  @override
  void dispose() {
    favourites.removeListener(_onChanged);
    _isFavouriteNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: _isFavouriteNotifier,
      builder: (context, isFavourite, child) {
        final String textValue;
        if (isFavourite) {
          textValue = context.l10n.entryActionRemoveFavourite;
        } else {
          textValue = context.l10n.entryActionAddFavourite;
        }
        return CaptionedButtonText(
          text: textValue,
          enabled: widget.enabled,
        );
      },
    );
  }

  void _onChanged() {
    _isFavouriteNotifier.value = entries.isNotEmpty && entries.every((entry) => entry.isFavourite);
  }
}
