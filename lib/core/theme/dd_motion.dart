/// Motion tokens from DD-UXD-001 section 11. Every loop stops when Reduce Motion is on.
abstract final class DdMotion {
  /// One sparkle twinkle: grow, turn, glint at the peak, settle (3–4 s loop).
  static const twinkle = Duration(milliseconds: 3400);

  /// One small-heart loop: a soft double beat, then rest.
  static const heartbeat = Duration(milliseconds: 3600);
}
