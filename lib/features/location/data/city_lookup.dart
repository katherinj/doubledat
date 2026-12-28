import 'package:flutter/services.dart';
import 'package:geocoding/geocoding.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/errors/failure.dart';
import 'device_location.dart';

part 'city_lookup.g.dart';

typedef CityPlace = ({String name, Coordinates coordinates});

/// Turns a typed city into a place and back, with the phone's own lookup (Apple or Google). Wraps the plugin so
/// the rest can be tested without a device.
abstract interface class CityLookup {
  /// The place called [city]. Throws a [LocationFailure] if there isn't one or the lookup didn't work.
  Future<CityPlace> find(String city);

  /// The city at [coordinates], like "Austin, TX". Throws a [LocationFailure] if there isn't one.
  Future<String> nameAt(Coordinates coordinates);
}

class SystemCityLookup implements CityLookup {
  const SystemCityLookup();

  @override
  Future<CityPlace> find(String city) => _guard(() async {
    final locations = await Geocoding().locationFromAddress(city);
    if (locations.isEmpty) throw const LocationFailure(LocationProblem.cityNotFound);
    final coordinates = (latitude: locations.first.latitude, longitude: locations.first.longitude);
    return (name: await nameAt(coordinates), coordinates: coordinates);
  });

  @override
  Future<String> nameAt(Coordinates coordinates) => _guard(() async {
    // Rounded first: a city doesn't need the exact spot.
    final places = await Geocoding().placemarkFromCoordinates(
      (coordinates.latitude * 100).round() / 100,
      (coordinates.longitude * 100).round() / 100,
    );
    for (final place in places) {
      final name = cityName(
        locality: place.locality,
        county: place.subAdministrativeArea,
        region: place.administrativeArea,
      );
      if (name != null) return name;
    }
    throw const LocationFailure(LocationProblem.cityNotFound);
  });

  Future<T> _guard<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on PlatformException {
      throw const LocationFailure(LocationProblem.cityNotFound);
    }
  }
}

/// "Austin, TX" from the parts of an address, or null when it has no town or county.
String? cityName({String? locality, String? county, String? region}) {
  String? filled(String? part) => part == null || part.trim().isEmpty ? null : part.trim();
  final town = filled(locality) ?? filled(county);
  if (town == null) return null;
  final area = filled(region);
  return area == null || area == town ? town : '$town, $area';
}

@Riverpod(keepAlive: true)
CityLookup cityLookup(Ref ref) => const SystemCityLookup();
