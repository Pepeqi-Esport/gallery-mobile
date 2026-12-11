import 'package:gallery/app/models/entry/entry.dart';
import 'package:model/model.dart';
import 'package:flutter/foundation.dart';

@immutable
class const EntryAddedEvent([final Set<GalleryEntry>? entries]);

@immutable
class const EntryRemovedEvent(final Set<GalleryEntry> entries);

@immutable
class const EntryMovedEvent(final MoveType type, final Set<GalleryEntry> entries);

@immutable
class const EntryRefreshedEvent(final Set<GalleryEntry> entries);

@immutable
class const EntryDisposedEvent(final Set<GalleryEntry> entries);

@immutable
class const FilterVisibilityChangedEvent();

@immutable
class const ProgressEvent({required final int done, required final int total});
