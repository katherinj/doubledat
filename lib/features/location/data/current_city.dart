import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/errors/failure.dart';
import 'city_lookup.dart';
import 'device_location.dart';

part 'current_city.g.dart';

/// The city this phone is in, for "Use my current location".
class CurrentCity {
  const CurrentCity(this._device, this._lookup);

  final DeviceLocation _device;
  final CityLookup _lookup;

  static const _timeLimit = Duration(seconds: 15);

  /// Asks for permission if needed. Throws a [LocationFailure] if the person says no or the city can't be found.
  Future<CityPlace> find() async {
    var access = await _device.access();
    if (access == LocationAccess.askable) access = await _device.ask();
    if (access != LocationAccess.allowed) throw const LocationFailure(LocationProblem.denied);
    final coordinates = await _device.current(timeLimit: _timeLimit);
    return (name: await _lookup.nameAt(coordinates), coordinates: coordinates);
  }
}

@riverpod
CurrentCity currentCity(Ref ref) => CurrentCity(ref.watch(deviceLocationProvider), ref.watch(cityLookupProvider));
