import 'package:gallery/app/models/app_inventory.dart';
import 'package:gallery/app/services/app_service.dart';
import 'package:flutter/foundation.dart';
import 'package:test/fake.dart';

class FakeAppService extends Fake implements AppService {
  @override
  Future<Set<Package>> getPackages() => SynchronousFuture({});
}
