import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'dd_colors.dart';
import 'dd_spacing.dart';
import 'dd_typography.dart';

/// App theme. The app starts white: primary actions use ink until a color is unlocked
/// (DD-UXD-001 6.1). [background] is the user's chosen background color.
ThemeData ddTheme({DdAppColor background = DdAppColors.white}) {
  final isWhite = background.key == DdAppColors.white.key;
  final primary = isWhite ? DdColors.ink : background.color;
  final onPrimary = isWhite ? DdColors.surface : DdColors.ink;

  OutlineInputBorder border(Color color) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(DdRadius.md),
    borderSide: BorderSide(color: color, width: 2),
  );

  return ThemeData(
    useMaterial3: true,
    fontFamily: DdText.body,
    scaffoldBackgroundColor: background.tint,
    colorScheme: ColorScheme.light(
      primary: primary,
      onPrimary: onPrimary,
      secondary: DdColors.blue,
      onSecondary: DdColors.ink,
      surface: DdColors.surface,
      onSurface: DdColors.ink,
      error: DdColors.danger,
    ),
    // Every background is white or a light pastel, so status bar icons stay dark (ink).
    appBarTheme: const AppBarTheme(systemOverlayStyle: SystemUiOverlayStyle.dark),
    textTheme: const TextTheme(
      headlineLarge: DdText.h1,
      headlineMedium: DdText.h2,
      headlineSmall: DdText.h3,
      titleMedium: DdText.title,
      bodyLarge: DdText.bodyText,
      bodyMedium: DdText.bodySmall,
      labelLarge: DdText.button,
      labelMedium: DdText.label,
      bodySmall: DdText.caption,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: primary,
        foregroundColor: onPrimary,
        disabledBackgroundColor: primary.withValues(alpha: 0.4),
        disabledForegroundColor: onPrimary.withValues(alpha: 0.7),
        minimumSize: const Size.fromHeight(DdSize.buttonHeight),
        shape: const StadiumBorder(),
        textStyle: DdText.button,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: DdColors.ink,
        backgroundColor: DdColors.surface,
        minimumSize: const Size.fromHeight(DdSize.buttonHeight),
        shape: const StadiumBorder(),
        side: const BorderSide(color: DdColors.blue, width: 2),
        textStyle: DdText.button,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: DdColors.ink,
        minimumSize: const Size(DdSize.minTouch, DdSize.minTouch),
        textStyle: DdText.label,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: DdColors.surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: DdSpace.s4, vertical: DdSpace.s3),
      hintStyle: DdText.bodyText.copyWith(color: DdColors.inkMuted),
      errorStyle: DdText.caption.copyWith(color: DdColors.danger),
      enabledBorder: border(DdColors.border),
      focusedBorder: border(DdColors.pinkStrong),
      errorBorder: border(DdColors.danger),
      focusedErrorBorder: border(DdColors.danger),
      disabledBorder: border(DdColors.border),
    ),
    snackBarTheme: const SnackBarThemeData(
      backgroundColor: DdColors.ink,
      contentTextStyle: TextStyle(
        fontFamily: DdText.body,
        fontWeight: FontWeight.w700,
        fontSize: 14,
        color: DdColors.surface,
      ),
      behavior: SnackBarBehavior.floating,
      shape: StadiumBorder(),
    ),
  );
}
