import 'dart:math';

import 'package:gallery/app/helpers/geo/countries.dart';
import 'package:gallery/app/models/entry/entry.dart';
import 'package:gallery/app/models/entry/extensions/location.dart';
import 'package:gallery/app/models/filters/covered/location.dart';
import 'package:gallery/app/models/metadata/address.dart';
import 'package:gallery/app/models/settings/settings.dart';
import 'package:gallery/app/models/source/analysis_controller.dart';
import 'package:gallery/app/models/source/location/country.dart';
import 'package:gallery/app/models/source/location/place.dart';
import 'package:gallery/app/models/source/location/state.dart';
import 'package:gallery/app/services/common/service_policy.dart';
import 'package:gallery/app/services/common/services.dart';
import 'package:model/model.dart';
import 'package:collection/collection.dart';

mixin LocationMixin on CountryMixin, StateMixin, PlaceMixin {
  static const commitCountThreshold = 500;
  static const _stopCheckCountThreshold = 50;

  List<String>? _sortedCountries;
  List<String>? _sortedStates;
  List<String>? _sortedPlaces;

  List<String> get sortedCountries {
    if (_sortedCountries == null) _computeLocations();
    return _sortedCountries!;
  }

  List<String> get sortedStates {
    if (_sortedStates == null) _computeLocations();
    return _sortedStates!;
  }

  List<String> get sortedPlaces {
    if (_sortedPlaces == null) _computeLocations();
    return _sortedPlaces!;
  }

  Future<void> loadAddresses({Set<int>? ids}) async {
    final Future<Set<AddressDetails>> conditionalValue;
    if (ids != null) {
      conditionalValue = localMediaDb.loadAddressesById(ids);
    } else {
      conditionalValue = localMediaDb.loadAddresses();
    }
    final saved = await (conditionalValue);
    saved.forEach((metadata) => getEntryById(metadata.id)?.addressDetails = metadata);
    invalidateEntries();
    onAddressMetadataChanged();
  }

  // returns whether some entries got processed
  Future<bool> locateEntries(AnalysisController controller, Set<GalleryEntry> candidateEntries) async {
    var processed = await _locateCountries(controller, candidateEntries);
    processed |= await _locatePlaces(controller, candidateEntries);

    final unlocatedIds = candidateEntries.where((entry) => !entry.hasGps).map((entry) => entry.id).toSet();
    if (unlocatedIds.isNotEmpty) {
      await localMediaDb.removeIds(unlocatedIds, dataTypes: {EntryDataType.address});
      onAddressMetadataChanged();
    }
    return processed;
  }

  static bool locateCountriesTest(GalleryEntry entry) => entry.hasGps && !entry.hasAddress;

  static bool locatePlacesTest(GalleryEntry entry) => entry.hasGps && !entry.hasFineAddress;

  // quick reverse geocoding to find the countries, using an offline asset
  // returns whether some entries got processed
  Future<bool> _locateCountries(AnalysisController controller, Set<GalleryEntry> candidateEntries) async {
    if (controller.isStopping) return false;

    final force = controller.force;
    final Iterable<GalleryEntry> conditionalValue2;
    if (force) {
      conditionalValue2 = candidateEntries.where((entry) => entry.hasGps);
    } else {
      conditionalValue2 = candidateEntries.where(locateCountriesTest);
    }
    candidateEntries = (conditionalValue2).toSet();
    if (candidateEntries.isEmpty) return false;

    state = SourceState.locatingCountries;
    var progressDone = 0;
    final progressTotal = candidateEntries.length;
    setProgress(done: progressDone, total: progressTotal);

    Future<void> commitPendingData(Set<AddressDetails> addresses) async {
      if (addresses.isEmpty) return;
      await localMediaDb.saveAddresses(Set.unmodifiable(addresses));
      onAddressMetadataChanged();
    }

    final countryCodeMap = await countryTopology.countryCodeMap(candidateEntries.map((entry) => entry.latLng!).toSet());
    final newAddresses = <AddressDetails>{};

    var stopCheckCount = 0;
    await Future.wait(
      candidateEntries.map((entry) async {
        await scanServicePolicy.call(() async {
          if (++stopCheckCount >= _stopCheckCountThreshold) {
            stopCheckCount = 0;
            if (controller.isStopping) return;
          }

          final position = entry.latLng;
          final countryCode = countryCodeMap.entries.firstWhereOrNull((kv) => kv.value.contains(position))?.key;
          entry.setCountry(countryCode);
          if (entry.hasAddress) {
            newAddresses.add(entry.addressDetails!);
            if (newAddresses.length >= commitCountThreshold) {
              final todo = Set.of(newAddresses);
              newAddresses.clear();
              await commitPendingData(todo);
            }
          }
          setProgress(done: ++progressDone, total: progressTotal);
        });
      }),
    );

    await commitPendingData(newAddresses);
    return true;
  }

  // full reverse geocoding, requiring geocoder and some connectivity
  // returns whether some entries got processed
  Future<bool> _locatePlaces(AnalysisController controller, Set<GalleryEntry> candidateEntries) async {
    if (controller.isStopping) return false;
    if (!await availability.canLocatePlaces) return false;

    final force = controller.force;
    final Iterable<GalleryEntry> conditionalValue3;
    if (force) {
      conditionalValue3 = candidateEntries.where((entry) => entry.hasGps);
    } else {
      conditionalValue3 = candidateEntries.where(locatePlacesTest);
    }
    candidateEntries = (conditionalValue3).toSet();
    if (candidateEntries.isEmpty) return false;

    // geocoder calls take between 150ms and 250ms
    // approximation and caching can reduce geocoder usage
    // for example, for a set of 2932 entries:
    // - 2476 calls (84%) when approximating to 6 decimal places (~10cm - individual humans)
    // - 2433 calls (83%) when approximating to 5 decimal places (~1m - individual trees, houses)
    // - 2277 calls (78%) when approximating to 4 decimal places (~10m - individual street, large buildings)
    // - 1521 calls (52%) when approximating to 3 decimal places (~100m - neighborhood, street)
    // -  652 calls (22%) when approximating to 2 decimal places (~1km - town or village)
    // cf https://en.wikipedia.org/wiki/Decimal_degrees#Precision
    final latLngFactor = pow(10, 2);
    (int latitude, int longitude) approximateLatLng(GalleryEntry entry) {
      // entry has coordinates
      final catalogMetadata = entry.catalogMetadata!;
      final lat = catalogMetadata.latitude!;
      final lng = catalogMetadata.longitude!;
      return ((lat * latLngFactor).round(), (lng * latLngFactor).round());
    }

    final located = visibleEntries.where((entry) => entry.hasGps).toSet().difference(candidateEntries);
    final knownLocations = <(int, int), AddressDetails?>{};
    located.forEach((entry) {
      final address = entry.addressDetails;
      if (address != null && address.isValid) {
        knownLocations.putIfAbsent(approximateLatLng(entry), () => address);
      }
    });

    state = SourceState.locatingPlaces;
    var progressDone = 0;
    final progressTotal = candidateEntries.length;
    setProgress(done: progressDone, total: progressTotal);

    Future<void> commitPendingData(Set<AddressDetails> addresses) async {
      if (addresses.isEmpty) return;
      await localMediaDb.saveAddresses(Set.unmodifiable(addresses));
      onAddressMetadataChanged();
    }

    final newAddresses = <AddressDetails>{};

    var stopCheckCount = 0;
    await Future.wait(
      candidateEntries.map((entry) async {
        await scanServicePolicy.call(() async {
          if (++stopCheckCount >= _stopCheckCountThreshold) {
            stopCheckCount = 0;
            if (controller.isStopping) return;
          }

          final latLng = approximateLatLng(entry);
          if (knownLocations.containsKey(latLng)) {
            entry.addressDetails = knownLocations[latLng]?.copyWith(id: entry.id);
          } else {
            await entry.locatePlace(background: true, force: force, geocoderLocale: settings.galleryLocale);
            // it is intended to insert `null` if the geocoder failed,
            // so that we skip geocoding of following entries with the same coordinates
            knownLocations[latLng] = entry.addressDetails;
          }
          if (entry.hasFineAddress) {
            newAddresses.add(entry.addressDetails!);
            if (newAddresses.length >= commitCountThreshold) {
              final todo = Set.of(newAddresses);
              newAddresses.clear();
              await commitPendingData(todo);
            }
          }
          setProgress(done: ++progressDone, total: progressTotal);
        });
      }),
    );

    await commitPendingData(newAddresses);
    return true;
  }

  void onAddressMetadataChanged() {
    invalidateLocations();
    eventBus.fire(AddressMetadataChangedEvent());
  }

  void invalidateLocations() {
    _sortedCountries = null;
    _sortedStates = null;
    _sortedPlaces = null;

    invalidateCountryFilterSummary();
    invalidateStateFilterSummary();
    invalidatePlaceFilterSummary();

    eventBus.fire(CountriesChangedEvent());
    eventBus.fire(StatesChangedEvent());
    eventBus.fire(PlacesChangedEvent());
  }

  void _computeLocations() {
    final locations = visibleEntries.map((entry) => entry.addressDetails).nonNulls.toSet();

    _sortedCountries = List.unmodifiable(
      _getAreaByCode(
        locations: locations,
        getCode: (v) => v.countryCode,
        getName: (v) => v.countryName,
      ),
    );
    _sortedStates = List.unmodifiable(
      _getAreaByCode(
        locations: locations,
        getCode: (v) => v.stateCode,
        getName: (v) => v.stateName,
      ),
    );
    _sortedPlaces = List.unmodifiable(locations.map((v) => v.place).nonNulls.where((v) => v.isNotEmpty).toSet().toList()..sort(compareAsciiUpperCase));
  }

  // the same country/state code could be found with different country/state names
  // e.g. if the locale changed between geocoding calls
  // so we merge countries/states by code, keeping only one name for each code
  List<String> _getAreaByCode({
    required Set<AddressDetails> locations,
    required String? Function(AddressDetails address) getCode,
    required String? Function(AddressDetails address) getName,
  }) {
    final namesByCode = Map.fromEntries(
      locations.map((address) {
        final code = getCode(address);
        if (code == null || code.isEmpty) return null;
        return MapEntry(code, getName(address));
      }).nonNulls,
    );
    return namesByCode.entries.map((kv) {
      final code = kv.key;
      final name = kv.value;
      final String conditionalValue4;
      if (name != null && name.isNotEmpty) {
        conditionalValue4 = name;
      } else {
        conditionalValue4 = code;
      }
      return '${conditionalValue4}${LocationFilter.locationSeparator}$code';
    }).toList()..sort(compareAsciiUpperCase);
  }
}

class AddressMetadataChangedEvent;
