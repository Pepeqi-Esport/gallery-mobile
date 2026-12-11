import 'package:gallery/app/utils/locale/app_locale.dart';
import 'package:gallery/app/models/filters/aspect_ratio.dart';
import 'package:gallery/app/models/filters/container/album_group.dart';
import 'package:gallery/app/models/filters/container/dynamic_album.dart';
import 'package:gallery/app/models/filters/container/set_and.dart';
import 'package:gallery/app/models/filters/container/set_or.dart';
import 'package:gallery/app/models/filters/coordinate.dart';
import 'package:gallery/app/models/filters/covered/location.dart';
import 'package:gallery/app/models/filters/covered/stored_album.dart';
import 'package:gallery/app/models/filters/covered/tag.dart';
import 'package:gallery/app/models/filters/credentials.dart';
import 'package:gallery/app/models/filters/date.dart';
import 'package:gallery/app/models/filters/favourite.dart';
import 'package:gallery/app/models/filters/filters.dart';
import 'package:gallery/app/models/filters/mime.dart';
import 'package:gallery/app/models/filters/missing.dart';
import 'package:gallery/app/models/filters/path.dart';
import 'package:gallery/app/models/filters/placeholder.dart';
import 'package:gallery/app/models/filters/query.dart';
import 'package:gallery/app/models/filters/rating.dart';
import 'package:gallery/app/models/filters/recent.dart';
import 'package:gallery/app/models/filters/type.dart';
import 'package:gallery/app/models/filters/weekday.dart';
import 'package:gallery/app/models/grouping/common.dart';
import 'package:latlong2/latlong.dart';
import 'package:test/test.dart';

import '../common.dart';
import '../fake/media_store_service.dart';
import '../fake/storage_service.dart';

void main() {
  setUpAll(() async {
    await setUpAllServices();
  });

  setUp(() async {
    await setUpServices();
  });

  tearDownAll(() async {
    await tearDownAllServices();
  });

  test('Filter serialization', () {
    CollectionFilter? jsonMapRoundTrip(CollectionFilter filter) => CollectionFilter.fromJson(filter.toJsonMap());
    CollectionFilter? jsonStringRoundTrip(CollectionFilter filter) => CollectionFilter.fromJson(filter.toJsonString());

    const aspectRatio = AspectRatioFilter.landscape;
    expect(aspectRatio, jsonMapRoundTrip(aspectRatio));
    expect(aspectRatio, jsonStringRoundTrip(aspectRatio));

    const bounds = CoordinateFilter(LatLng(29.979167, 28.223615), LatLng(36.451000, 31.134167));
    expect(bounds, jsonMapRoundTrip(bounds));
    expect(bounds, jsonStringRoundTrip(bounds));

    const credentials = ContentCredentialsFilter(.valid);
    expect(credentials, jsonMapRoundTrip(credentials));
    expect(credentials, jsonStringRoundTrip(credentials));

    const calendar = ACalendar.gregorian;
    final date = DateFilter(calendar, DateLevel.ym, DateTime(1969, 7));
    expect(date, jsonMapRoundTrip(date));
    expect(date, jsonStringRoundTrip(date));

    final onThisDay = DateFilter.onThisDay;
    expect(onThisDay, jsonMapRoundTrip(onThisDay));
    expect(onThisDay, jsonStringRoundTrip(onThisDay));

    const fav = FavouriteFilter.instance;
    expect(fav, jsonMapRoundTrip(fav));
    expect(fav, jsonStringRoundTrip(fav));

    final mime = MimeFilter.video;
    expect(mime, jsonMapRoundTrip(mime));
    expect(mime, jsonStringRoundTrip(mime));

    final missing = MissingFilter.title;
    expect(missing, jsonMapRoundTrip(missing));
    expect(missing, jsonStringRoundTrip(missing));

    final path = PathFilter('/some/path/');
    expect(path, jsonMapRoundTrip(path));
    expect(path, jsonStringRoundTrip(path));

    const placeholder = PlaceholderFilter.country;
    expect(placeholder, jsonMapRoundTrip(placeholder));
    expect(placeholder, jsonStringRoundTrip(placeholder));

    final query = QueryFilter('some query', calendar);
    expect(query, jsonMapRoundTrip(query));
    expect(query, jsonStringRoundTrip(query));

    final rating = RatingFilter(3);
    expect(rating, jsonMapRoundTrip(rating));
    expect(rating, jsonStringRoundTrip(rating));

    final recent = RecentlyAddedFilter.instance;
    expect(recent, jsonMapRoundTrip(recent));
    expect(recent, jsonStringRoundTrip(recent));

    final type = TypeFilter.sphericalVideo;
    expect(type, jsonMapRoundTrip(type));
    expect(type, jsonStringRoundTrip(type));

    final weekday = WeekDayFilter(5);
    expect(weekday, jsonMapRoundTrip(weekday));
    expect(weekday, jsonStringRoundTrip(weekday));

    // covered

    final album = StoredAlbumFilter('path/to/album', 'album');
    expect(album, jsonMapRoundTrip(album));
    expect(album, jsonStringRoundTrip(album));

    final location = LocationFilter(LocationLevel.country, 'France${LocationFilter.locationSeparator}FR');
    expect(location, jsonMapRoundTrip(location));
    expect(location, jsonStringRoundTrip(location));

    final tag = TagFilter('some tag');
    expect(tag, jsonMapRoundTrip(tag));
    expect(tag, jsonStringRoundTrip(tag));

    // combinations

    final setAnd = SetAndFilter({album, location, tag});
    expect(setAnd, jsonMapRoundTrip(setAnd));
    expect(setAnd, jsonStringRoundTrip(setAnd));

    final setOr = SetOrFilter({album, location, tag});
    expect(setOr, jsonMapRoundTrip(setOr));
    expect(setOr, jsonStringRoundTrip(setOr));

    final dynamicAlbum = DynamicAlbumFilter('dynamic album', setAnd);
    expect(dynamicAlbum, jsonMapRoundTrip(dynamicAlbum));
    expect(dynamicAlbum, jsonStringRoundTrip(dynamicAlbum));

    // groups

    final albumGroup = AlbumGroupFilter(albumGrouping.buildGroupUri(null, 'some group'), setOr);
    expect(albumGroup, jsonMapRoundTrip(albumGroup));
    expect(albumGroup, jsonStringRoundTrip(albumGroup));
  });

  test('Path filter', () {
    const rootAlbum = '${FakeStorageService.primaryPath}Pictures/test';
    const subAlbum = '${FakeStorageService.primaryPath}Pictures/test/sub';
    const siblingAlbum = '${FakeStorageService.primaryPath}Pictures/test sibling';

    final rootImage = FakeMediaStoreService.newImage(rootAlbum, 'image1');
    final subImage = FakeMediaStoreService.newImage(subAlbum, 'image1');
    final siblingImage = FakeMediaStoreService.newImage(siblingAlbum, 'image1');

    final untrailedPath = PathFilter(rootAlbum);
    expect(untrailedPath.test(rootImage), true);
    expect(untrailedPath.test(subImage), true);
    expect(untrailedPath.test(siblingImage), false);

    final trailedPath = PathFilter('$rootAlbum/');
    expect(trailedPath.test(rootImage), true);
    expect(trailedPath.test(subImage), true);
    expect(trailedPath.test(siblingImage), false);
  });
}
