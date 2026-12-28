import 'package:material_ui/material_ui.dart';

import 'dd_typography.dart';

/// Tokens for the sticker look: bright fills, thick ink outlines and hard offset shadows
/// (DD-UXD-001 section 6.5). Only the splash and Welcome screens use it so far.
abstract final class DdSticker {
  static const blue = Color(0xFF0A50FF);
  static const pink = Color(0xFFFF2E93);
  static const yellow = Color(0xFFFFD23F);
  static const cream = Color(0xFFFFF6EC);
  static const ink = Color(0xFF16172B);
  static const onBlue = Color(0xFFFFFFFF);

  static const borderWidth = 3.0;
  static const buttonRadius = 18.0;

  /// How far a button's hard shadow sits down and to the right, at rest and while pressed.
  static const shadowOffset = Offset(4, 4);
  static const pressedShadowOffset = Offset(1, 1);

  /// How far a pressed button moves toward its shadow.
  static const pressShift = Offset(3, 3);

  /// The splash badge, and the least space kept above and below the Welcome content.
  static const splashBadge = 150.0;
  static const logoWidth = 304.0;
  static const screenTop = 64.0;
  static const screenBottom = 36.0;

  static const button = TextStyle(
    fontFamily: DdText.display,
    fontWeight: FontWeight.w700,
    fontSize: 20,
    letterSpacing: 0,
    height: 24 / 20,
    color: ink,
  );
  static const tagline = TextStyle(
    fontFamily: DdText.display,
    fontWeight: FontWeight.w600,
    fontSize: 20,
    letterSpacing: 0,
    height: 26 / 20,
    color: cream,
  );
  static const legal = TextStyle(
    fontFamily: DdText.body,
    fontWeight: FontWeight.w600,
    fontSize: 12,
    letterSpacing: 0,
    height: 1.45,
    color: Color(0xD9FFFFFF),
  );
  static const legalLink = TextStyle(
    fontWeight: FontWeight.w800,
    color: onBlue,
    decoration: TextDecoration.underline,
    decorationColor: onBlue,
  );
}
