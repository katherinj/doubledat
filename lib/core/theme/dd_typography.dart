import 'package:material_ui/material_ui.dart';

import 'dd_colors.dart';

/// Type styles (DD-UXD-001 section 7). Fredoka for headings and buttons, Nunito for everything else.
abstract final class DdText {
  static const display = 'Fredoka';
  static const body = 'Nunito';

  static const h1 = TextStyle(
    fontFamily: display,
    fontWeight: FontWeight.w600,
    fontSize: 34,
    height: 39 / 34,
    color: DdColors.ink,
  );
  static const h2 = TextStyle(
    fontFamily: display,
    fontWeight: FontWeight.w600,
    fontSize: 28,
    height: 32 / 28,
    color: DdColors.ink,
  );
  static const h3 = TextStyle(
    fontFamily: display,
    fontWeight: FontWeight.w600,
    fontSize: 24,
    height: 28 / 24,
    color: DdColors.ink,
  );
  static const title = TextStyle(
    fontFamily: display,
    fontWeight: FontWeight.w600,
    fontSize: 18,
    height: 24 / 18,
    color: DdColors.ink,
  );
  static const button = TextStyle(
    fontFamily: display,
    fontWeight: FontWeight.w600,
    fontSize: 18,
    height: 22 / 18,
    color: DdColors.ink,
  );
  static const logo = TextStyle(
    fontFamily: display,
    fontWeight: FontWeight.w700,
    fontSize: 26,
    height: 30 / 26,
    letterSpacing: -0.5,
    color: DdColors.ink,
  );
  static const bodyText = TextStyle(
    fontFamily: body,
    fontWeight: FontWeight.w400,
    fontSize: 16,
    height: 24 / 16,
    color: DdColors.ink,
  );
  static const bodySmall = TextStyle(
    fontFamily: body,
    fontWeight: FontWeight.w400,
    fontSize: 15,
    height: 21 / 15,
    color: DdColors.ink,
  );
  static const label = TextStyle(
    fontFamily: body,
    fontWeight: FontWeight.w700,
    fontSize: 14,
    height: 20 / 14,
    color: DdColors.ink,
  );
  static const caption = TextStyle(
    fontFamily: body,
    fontWeight: FontWeight.w600,
    fontSize: 13,
    height: 18 / 13,
    color: DdColors.inkMuted,
  );
  static const overline = TextStyle(
    fontFamily: body,
    fontWeight: FontWeight.w700,
    fontSize: 12,
    height: 16 / 12,
    letterSpacing: 0.6,
    color: DdColors.inkMuted,
  );
}
