import 'package:material_ui/material_ui.dart';

import 'dd_typography.dart';

/// Tokens for the sticker look: bright fills, thick ink outlines and hard offset shadows
/// (DD-UXD-001 section 6.5). Used from the splash through profile setup, and by Edit profile.
abstract final class DdSticker {
  static const blue = Color(0xFF0A50FF);
  static const pink = Color(0xFFFF2E93);
  static const yellow = Color(0xFFFFD23F);
  static const cream = Color(0xFFFFF6EC);
  static const ink = Color(0xFF16172B);
  static const onBlue = Color(0xFFFFFFFF);

  /// A picked choice, chip, progress step or slider thumb.
  static const selected = Color(0xFFFFCC24);

  /// A chip that can't be picked right now.
  static const dimmed = Color(0xFF9FB6F2);

  /// Small text on cream: hints, and prompt questions in a pink dark enough to read.
  static const hint = Color(0xFF66677A);
  static const pinkText = Color(0xFFBF1566);

  static const borderWidth = 3.0;
  static const buttonRadius = 18.0;

  /// Chips, checkboxes and the smaller shapes inside a card.
  static const thinBorder = 2.5;
  static const fieldRadius = 16.0;
  static const digitRadius = 12.0;
  static const checkRadius = 7.0;
  static const wheelRadius = 22.0;
  static const bandRadius = 14.0;

  static const fieldHeight = 58.0;
  static const backButton = 42.0;
  static const progressHeight = 10.0;
  static const checkbox = 24.0;
  static const mark = 22.0;
  static const plus = 34.0;
  static const chipHeight = 38.0;
  static const wheelHeight = 230.0;
  static const wheelRow = 44.0;
  static const thumb = 26.0;
  static const headingTilt = -3.0;
  static const photoRatio = 3 / 4;

  /// How far a button's hard shadow sits down and to the right, at rest and while pressed.
  static const shadowOffset = Offset(4, 4);
  static const pressedShadowOffset = Offset(1, 1);

  /// The shadow of smaller things: chips, photo slots and the back button.
  static const smallShadowOffset = Offset(3, 3);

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
  static const heading = TextStyle(
    fontFamily: DdText.display,
    fontWeight: FontWeight.w700,
    fontSize: 38,
    letterSpacing: 0,
    height: 1.2,
  );
  static const choice = TextStyle(
    fontFamily: DdText.display,
    fontWeight: FontWeight.w600,
    fontSize: 19,
    letterSpacing: 0,
    height: 24 / 19,
    color: ink,
  );
  static const chip = TextStyle(
    fontFamily: DdText.display,
    fontWeight: FontWeight.w600,
    fontSize: 15,
    letterSpacing: 0,
    height: 20 / 15,
    color: ink,
  );
  static const tag = TextStyle(
    fontFamily: DdText.display,
    fontWeight: FontWeight.w700,
    fontSize: 13,
    letterSpacing: 0.5,
    height: 18 / 13,
    color: selected,
  );
  static const wheel = TextStyle(
    fontFamily: DdText.display,
    fontWeight: FontWeight.w700,
    fontSize: 30,
    letterSpacing: 0,
    height: 1.2,
    color: ink,
  );

  /// The digits in the code boxes.
  static const digit = TextStyle(
    fontFamily: DdText.display,
    fontWeight: FontWeight.w700,
    fontSize: 23,
    letterSpacing: 0,
    height: 1.2,
    color: ink,
  );
  static const subtitle = TextStyle(
    fontFamily: DdText.body,
    fontWeight: FontWeight.w800,
    fontSize: 17,
    letterSpacing: 0,
    height: 1.4,
    color: onBlue,
  );
  static const label = TextStyle(
    fontFamily: DdText.body,
    fontWeight: FontWeight.w800,
    fontSize: 14,
    letterSpacing: 0,
    height: 20 / 14,
    color: onBlue,
  );
  static const input = TextStyle(
    fontFamily: DdText.body,
    fontWeight: FontWeight.w700,
    fontSize: 18,
    letterSpacing: 0,
    height: 24 / 18,
    color: ink,
  );
  static const note = TextStyle(
    fontFamily: DdText.body,
    fontWeight: FontWeight.w600,
    fontSize: 13.5,
    letterSpacing: 0,
    height: 1.4,
    color: Color(0xE6FFFFFF),
  );
  static const small = TextStyle(
    fontFamily: DdText.body,
    fontWeight: FontWeight.w700,
    fontSize: 13,
    letterSpacing: 0,
    height: 18 / 13,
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

  /// A filled shape with the ink outline and hard shadow. [focused] adds a white ring for keyboard focus.
  static BoxDecoration box({
    Color color = cream,
    double radius = buttonRadius,
    double border = borderWidth,
    Offset shadow = shadowOffset,
    bool focused = false,
  }) => BoxDecoration(
    color: color,
    border: Border.all(color: ink, width: border),
    borderRadius: BorderRadius.circular(radius),
    boxShadow: [
      if (focused) const BoxShadow(color: onBlue, spreadRadius: borderWidth),
      BoxShadow(color: ink, offset: shadow),
    ],
  );

  /// A text field's own look: none, because [box] around it is the look. The app theme's outlines are switched off.
  static InputDecoration fieldDecoration({String? hint}) => InputDecoration(
    isCollapsed: true,
    filled: false,
    contentPadding: EdgeInsets.zero,
    border: InputBorder.none,
    enabledBorder: InputBorder.none,
    focusedBorder: InputBorder.none,
    // Not read out: the field's label already says what goes in it.
    hint: hint == null
        ? null
        : ExcludeSemantics(
            child: Text(
              hint,
              style: input.copyWith(color: DdSticker.hint),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
  );
}
