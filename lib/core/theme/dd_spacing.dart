import 'package:material_ui/material_ui.dart';

/// Spacing, radius, size and elevation tokens (DD-UXD-001 section 8).
abstract final class DdSpace {
  static const s1 = 4.0;
  static const s2 = 8.0;
  static const s3 = 12.0;
  static const s4 = 16.0;
  static const s5 = 20.0;
  static const s6 = 24.0;
  static const s8 = 32.0;
}

abstract final class DdRadius {
  static const sm = 14.0;
  static const md = 16.0;
  static const lg = 24.0;
  static const pill = 999.0;
}

abstract final class DdSize {
  /// Minimum touch target for every control.
  static const minTouch = 44.0;
  static const buttonHeight = 56.0;
  static const inputHeight = 50.0;
  static const chipHeight = 36.0;
  static const swatch = 52.0;
  static const unlockSwatch = 140.0;
  static const iconSmall = 18.0;
  static const iconMedium = 20.0;
}

abstract final class DdElevation {
  static const card = [BoxShadow(color: Color(0x122B2D42), offset: Offset(0, 6), blurRadius: 20)];
  static const raised = [BoxShadow(color: Color(0x1A2B2D42), offset: Offset(0, 10), blurRadius: 30)];
  static const small = [BoxShadow(color: Color(0x142B2D42), offset: Offset(0, 2), blurRadius: 10)];
}
