/// Motion tokens from DD-UXD-001 section 11. Every loop stops when Reduce Motion is on.
abstract final class DdMotion {
  /// One beat of the splash screen's heart: two soft pulses, then rest.
  static const heartbeat = Duration(milliseconds: 1100);
}
