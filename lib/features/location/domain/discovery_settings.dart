import 'package:freezed_annotation/freezed_annotation.dart';

part 'discovery_settings.freezed.dart';
part 'discovery_settings.g.dart';

/// The distances Discover can look within, in miles. The server refuses anything else (`set_max_distance`).
const distanceChoices = [5, 10, 25, 50, 100];

/// My private matching settings (the row `my_discovery_settings` returns). Whether the server has a location for me,
/// never the location itself.
@freezed
abstract class DiscoverySettings with _$DiscoverySettings {
  const factory DiscoverySettings({
    @Default(false) bool hasLocation,
    @Default(25) int maxDistanceMiles,

    /// Discover may look a step farther when there's nobody within [maxDistanceMiles].
    @Default(false) bool lookFarther,

    /// One of `lookingForKeys`, or null for someone who signed up before it was asked.
    String? lookingFor,
  }) = _DiscoverySettings;

  factory DiscoverySettings.fromJson(Map<String, Object?> json) => _$DiscoverySettingsFromJson(json);
}
