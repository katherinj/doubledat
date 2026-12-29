/// Motion tokens from DD-UXD-001 section 11. Every loop stops when Reduce Motion is on.
abstract final class DdMotion {
  /// One beat of the splash screen's heart: two soft pulses, then rest.
  static const heartbeat = Duration(milliseconds: 1100);

  /// The splash fading into the next screen.
  static const screenFade = Duration(milliseconds: 450);

  /// One loop of the Welcome sparkles. Each twinkles 8 to 10 times in it, so every 7 to 9 seconds.
  static const sparkles = Duration(seconds: 72);

  /// How far a sparkle drifts up and down, and grows or shrinks (as a share of its size), as it twinkles. It never turns.
  static const sparkleDrift = 1.0;
  static const sparkleGrow = 0.05;
}
