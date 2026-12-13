import 'package:double_dat/core/theme/dd_colors.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('DdAppColors', () {
    test('has white, 6 duo colors and 15 mixes', () {
      expect(DdAppColors.all, hasLength(22));
      expect(DdAppColors.duoColors, hasLength(6));
      expect(DdAppColors.mixes, hasLength(15));
      expect(DdAppColors.all.map((c) => c.key).toSet(), hasLength(22));
      expect(DdAppColors.all.map((c) => c.name).toSet(), hasLength(22));
    });

    test('every pair of different duo colors has exactly one named mix', () {
      final keys = DdAppColors.duoColors.map((c) => c.key).toList();
      final found = <String>{};
      for (var i = 0; i < keys.length; i++) {
        for (var j = i + 1; j < keys.length; j++) {
          final mix = DdAppColors.mixOf(keys[i], keys[j]);
          expect(mix, isNotNull, reason: '${keys[i]} + ${keys[j]}');
          expect(mix!.kind, DdColorKind.mix);
          found.add(mix.key);
        }
      }
      expect(found, hasLength(15));
    });

    test('every mix color is the rounded average of its two duo colors', () {
      for (final mix in DdAppColors.mixes) {
        final (low, high) = mix.parents!;
        final expected = DdAppColors.average(DdAppColors.byKey(low).color, DdAppColors.byKey(high).color);
        expect(mix.color.toARGB32(), expected.toARGB32(), reason: mix.name);
      }
    });

    test('pink and blue mix to Cotton candy in either order', () {
      expect(DdAppColors.mixOf('pink', 'blue')?.name, 'Cotton candy');
      expect(DdAppColors.mixOf('blue', 'pink')?.name, 'Cotton candy');
      expect(DdAppColors.mixOf('pink', 'blue')?.color, const Color(0xFFDCD3E9));
    });

    test('two duos with the same color keep that color', () {
      expect(DdAppColors.mixOf('mint', 'mint')?.key, 'mint');
    });

    test('mixing a non-duo color returns null', () {
      expect(DdAppColors.mixOf('pink', 'cotton_candy'), isNull);
      expect(DdAppColors.mixOf('white', 'pink'), isNull);
    });

    test('unknown keys fall back to white', () {
      expect(DdAppColors.byKey('rainbow'), DdAppColors.white);
    });
  });
}
