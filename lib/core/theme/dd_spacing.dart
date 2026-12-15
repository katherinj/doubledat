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

  /// The small corner of a chat bubble, on the sender's side (DD-UXD-001 section 9, Chat bubble).
  static const bubbleTail = 6.0;

  /// The top corners of a bottom sheet (DD-UXD-001 D12).
  static const sheet = 28.0;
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

  /// One letter or digit of an invite code (DD-UXD-001 D03, invite code).
  static const codeTileWidth = 44.0;
  static const codeTileHeight = 56.0;

  /// Discover card photo area (DD-UXD-001 section 9, Duo card (Discover)).
  static const photoSlot = 260.0;

  /// One of the three photo slots on D02 Your profile.
  static const profilePhotoSlot = 120.0;

  /// Discover pass button and heart button (section 9, Action button).
  static const actionButton = 60.0;
  static const heartButton = 76.0;

  /// Duo switcher pill and its avatar (section 9, Duo switcher pill).
  static const switcherPill = 40.0;
  static const switcherAvatar = 28.0;

  /// Two-button rows inside cards, like Veto / I'm in.
  static const cardButtonHeight = 48.0;

  /// Group chat (D09): header avatars, the color pill's dots, the message box and send button.
  static const chatAvatar = 36.0;
  static const chatPillDot = 12.0;
  static const composerHeight = 48.0;

  /// A chat bubble's widest share of the screen.
  static const bubbleMaxWidthFactor = 0.72;

  /// Report sheet (D12): a reason row and its radio circle and dot.
  static const radioRow = 52.0;
  static const radio = 22.0;
  static const radioDot = 10.0;
}

abstract final class DdElevation {
  static const card = [BoxShadow(color: Color(0x122B2D42), offset: Offset(0, 6), blurRadius: 20)];
  static const raised = [BoxShadow(color: Color(0x1A2B2D42), offset: Offset(0, 10), blurRadius: 30)];
  static const small = [BoxShadow(color: Color(0x142B2D42), offset: Offset(0, 2), blurRadius: 10)];
}
