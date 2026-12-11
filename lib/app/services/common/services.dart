import 'package:gallery/app/models/availability.dart';
import 'package:gallery/config/database/db.dart';
import 'package:gallery/config/database/db_sqflite.dart';
import 'package:gallery/app/models/settings/store_shared_pref.dart';
import 'package:gallery/app/services/app_profile_service.dart';
import 'package:gallery/app/services/app_service.dart';
import 'package:gallery/app/services/device_service.dart';
import 'package:gallery/app/services/geocoding_service.dart';
import 'package:gallery/app/services/media/embedded_data_service.dart';
import 'package:gallery/app/services/media/media_edit_service.dart';
import 'package:gallery/app/services/media/media_fetch_service.dart';
import 'package:gallery/app/services/media/media_session_service.dart';
import 'package:gallery/app/services/media/media_store_service.dart';
import 'package:gallery/app/services/metadata/metadata_edit_service.dart';
import 'package:gallery/app/services/metadata/metadata_fetch_service.dart';
import 'package:gallery/app/services/security_service.dart';
import 'package:gallery/app/services/storage_permission_service.dart';
import 'package:gallery/app/services/storage_service.dart';
import 'package:gallery/app/services/window_service.dart';
import 'package:model/model.dart';
import 'package:report/report.dart';
import 'package:report_platform/report_platform.dart';
import 'package:services/services.dart';
import 'package:services_platform/services_platform.dart';
import 'package:video/video.dart';
import 'package:video_mpv/video_mpv.dart';
import 'package:get_it/get_it.dart';
import 'package:path/path.dart' as p;

final getIt = GetIt.instance;

// fixed implementation is easier for test driver setup
final SettingsStore settingsStore = SharedPrefSettingsStore();

final p.Context pContext = getIt<p.Context>();
final GalleryAvailability availability = getIt<GalleryAvailability>();
final LocalMediaDb localMediaDb = getIt<LocalMediaDb>();
final GalleryAudioControllerFactory audioControllerFactory = getIt<GalleryAudioControllerFactory>();
final GalleryVideoControllerFactory videoControllerFactory = getIt<GalleryVideoControllerFactory>();
final GalleryVideoMetadataFetcher videoMetadataFetcher = getIt<GalleryVideoMetadataFetcher>();
final GalleryVideoThumbnailFetcher videoThumbnailFetcher = getIt<GalleryVideoThumbnailFetcher>();

final AppService appService = getIt<AppService>();
final AppProfileService appProfileService = getIt<AppProfileService>();
final DeviceService deviceService = getIt<DeviceService>();
final EmbeddedDataService embeddedDataService = getIt<EmbeddedDataService>();
final GeocodingService geocodingService = getIt<GeocodingService>();
final MediaEditService mediaEditService = getIt<MediaEditService>();
final MediaFetchService mediaFetchService = getIt<MediaFetchService>();
final MediaSessionService mediaSessionService = getIt<MediaSessionService>();
final MediaStoreService mediaStoreService = getIt<MediaStoreService>();
final MetadataEditService metadataEditService = getIt<MetadataEditService>();
final MetadataFetchService metadataFetchService = getIt<MetadataFetchService>();
final MobileServices mobileServices = getIt<MobileServices>();
final ReportService reportService = getIt<ReportService>();
final SecurityService securityService = getIt<SecurityService>();
final StorageService storageService = getIt<StorageService>();
final StoragePermissionService storagePermissionService = getIt<StoragePermissionService>();
final WindowService windowService = getIt<WindowService>();

void initPlatformServices() {
  getIt.registerLazySingleton<p.Context>(p.Context.new);
  getIt.registerLazySingleton<GalleryAvailability>(LiveGalleryAvailability.new);
  getIt.registerLazySingleton<LocalMediaDb>(SqfliteLocalMediaDb.new);
  getIt.registerLazySingleton<GalleryAudioControllerFactory>(MpvAudioControllerFactory.new);
  getIt.registerLazySingleton<GalleryVideoControllerFactory>(MpvVideoControllerFactory.new);
  getIt.registerLazySingleton<GalleryVideoMetadataFetcher>(MpvVideoMetadataFetcher.new);
  getIt.registerLazySingleton<GalleryVideoThumbnailFetcher>(MpvVideoThumbnailFetcher.new);

  getIt.registerLazySingleton<AppService>(PlatformAppService.new);
  getIt.registerLazySingleton<AppProfileService>(PlatformAppProfileService.new);
  getIt.registerLazySingleton<DeviceService>(PlatformDeviceService.new);
  getIt.registerLazySingleton<EmbeddedDataService>(PlatformEmbeddedDataService.new);
  getIt.registerLazySingleton<GeocodingService>(PlatformGeocodingService.new);
  getIt.registerLazySingleton<MediaEditService>(PlatformMediaEditService.new);
  getIt.registerLazySingleton<MediaFetchService>(PlatformMediaFetchService.new);
  getIt.registerLazySingleton<MediaSessionService>(PlatformMediaSessionService.new);
  getIt.registerLazySingleton<MediaStoreService>(PlatformMediaStoreService.new);
  getIt.registerLazySingleton<MetadataEditService>(PlatformMetadataEditService.new);
  getIt.registerLazySingleton<MetadataFetchService>(PlatformMetadataFetchService.new);
  getIt.registerLazySingleton<MobileServices>(PlatformMobileServices.new);
  getIt.registerLazySingleton<ReportService>(PlatformReportService.new);
  getIt.registerLazySingleton<SecurityService>(PlatformSecurityService.new);
  getIt.registerLazySingleton<StorageService>(PlatformStorageService.new);
  getIt.registerLazySingleton<StoragePermissionService>(PlatformStoragePermissionService.new);
  getIt.registerLazySingleton<WindowService>(PlatformWindowService.new);
}
