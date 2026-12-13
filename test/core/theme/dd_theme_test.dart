import 'package:double_dat/core/theme/dd_colors.dart';
import 'package:double_dat/core/theme/dd_theme.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('app bars keep dark status bar icons on white and on every unlockable color', () {
    for (final background in DdAppColors.all) {
      expect(
        ddTheme(background: background).appBarTheme.systemOverlayStyle?.statusBarIconBrightness,
        Brightness.dark,
        reason: background.key,
      );
    }
  });
}
