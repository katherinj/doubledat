import 'package:freezed_annotation/freezed_annotation.dart';

part 'discovery_settings.freezed.dart';
part 'discovery_settings.g.dart';

/// The distances Discover can look within, in miles. The server refuses anything else (`set_max_distance`).
const distanceChoices = [5, 10, 25, 50, 100];

/// My Discover settings (the row `my_discovery_settings` returns). Whether the server has a location for me,
/// never the location itself.
@freezed
abstract class DiscoverySettings with _$DiscoverySettings {
  const factory DiscoverySettings({@Default(false) bool hasLocation, @Default(25) int maxDistanceMiles}) =
      _DiscoverySettings;

  factory DiscoverySettings.fromJson(Map<String, Object?> json) => _$DiscoverySettingsFromJson(json);
}
