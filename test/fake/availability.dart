import 'package:gallery/app/models/availability.dart';
import 'package:flutter/foundation.dart';
import 'package:test/fake.dart';

class FakeGalleryAvailability extends Fake implements GalleryAvailability {
  @override
  Future<bool> get canLocatePlaces => SynchronousFuture(false);
}
