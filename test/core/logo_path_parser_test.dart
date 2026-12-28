import 'dart:ui';

import 'package:double_dat/core/widgets/sticker/logo_path_parser.dart';
import 'package:double_dat/core/widgets/sticker/logo_paths.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('follows lines and leaves the outside empty', () {
    final path = parseLogoPath('M10 10H30V30L10 30Z');
    expect(path.getBounds(), const Rect.fromLTRB(10, 10, 30, 30));
    expect(path.contains(const Offset(20, 20)), isTrue);
    expect(path.contains(const Offset(40, 20)), isFalse);
  });

  test('the solid lettering fills the holes the letters have', () {
    const holeOfFirstD = Offset(37, 83.7);
    expect(parseLogoPath(logoDouble).contains(holeOfFirstD), isFalse);
    expect(parseLogoPath(logoDoubleSolid).contains(holeOfFirstD), isTrue);
  });

  test('refuses commands it does not know', () {
    expect(() => parseLogoPath('M0 0C1 1 2 2 3 3'), throwsFormatException);
  });
}
