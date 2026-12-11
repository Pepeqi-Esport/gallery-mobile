import 'package:gallery/app/models/availability.dart';
import 'package:gallery/config/database/db.dart';
import 'package:gallery/app/models/device.dart';
import 'package:gallery/app/models/dynamic_albums.dart';
import 'package:gallery/app/models/grouping/common.dart';
import 'package:gallery/app/models/settings/settings.dart';
import 'package:gallery/app/services/app_service.dart';
import 'package:gallery/app/services/common/services.dart';
import 'package:gallery/app/services/device_service.dart';
import 'package:gallery/app/services/media/media_fetch_service.dart';
import 'package:gallery/app/services/media/media_store_service.dart';
import 'package:gallery/app/services/metadata/metadata_fetch_service.dart';
import 'package:gallery/app/services/storage_service.dart';
import 'package:gallery/app/services/window_service.dart';
import 'package:gallery/app/utils/android_file_utils.dart';
import 'package:report/report.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences_platform_interface/shared_preferences_platform_interface.dart';

import 'fake/android_app_service.dart';
import 'fake/availability.dart';
import 'fake/db.dart';
import 'fake/device_service.dart';
import 'fake/media_fetch_service.dart';
import 'fake/media_store_service.dart';
import 'fake/metadata_fetch_service.dart';
import 'fake/report_service.dart';
import 'fake/storage_service.dart';
import 'fake/window_service.dart';

Future<void> setUpAllServices() async {
  // specify Posix style path context for consistent behaviour when running tests on Windows
  getIt.registerLazySingleton<p.Context>(() => p.Context(style: p.Style.posix));
  getIt.registerLazySingleton<GalleryAvailability>(FakeGalleryAvailability.new);
  getIt.registerLazySingleton<LocalMediaDb>(FakeGalleryDb.new);

  getIt.registerLazySingleton<AppService>(FakeAppService.new);
  getIt.registerLazySingleton<DeviceService>(FakeDeviceService.new);
  getIt.registerLazySingleton<MediaFetchService>(FakeMediaFetchService.new);
  getIt.registerLazySingleton<MediaStoreService>(FakeMediaStoreService.new);
  getIt.registerLazySingleton<MetadataFetchService>(FakeMetadataFetchService.new);
  getIt.registerLazySingleton<ReportService>(FakeReportService.new);
  getIt.registerLazySingleton<StorageService>(FakeStorageService.new);
  getIt.registerLazySingleton<WindowService>(FakeWindowService.new);

  SharedPreferencesStorePlatform.instance = InMemorySharedPreferencesStore.empty();
  await settings.init(monitorPlatformSettings: false, shouldSanitize: false);
  await androidFileUtils.init();
  await device.init();

  albumGrouping.init();
  tagGrouping.init();
}

Future<void> setUpServices() async {
  (getIt<MediaStoreService>() as FakeMediaStoreService).reset();

  await settings.reset(includeInternalKeys: true);
  settings.canUseAnalysisService = false;

  albumGrouping.setGroups({});
  tagGrouping.setGroups({});

  await dynamicAlbums.clear();
}

Future<void> tearDownAllServices() async {
  await getIt.reset();
}
