import 'package:material_ui/material_ui.dart';

/// Core color tokens (DD-UXD-001 section 6.1). Widgets use these, never raw hex.
abstract final class DdColors {
  static const bg = Color(0xFFFFF8FB);
  static const surface = Color(0xFFFFFFFF);
  static const ink = Color(0xFF2B2D42);
  static const inkMuted = Color(0xFF5C5F73);
  static const pink = Color(0xFFF8C8DC);
  static const pinkSoft = Color(0xFFFDE7EF);
  static const pinkStrong = Color(0xFFF4B6C9);
  static const pinkText = Color(0xFFC9507F);
  static const blue = Color(0xFFBFDDF5);
  static const blueSoft = Color(0xFFE4F1FB);
  static const blueStrong = Color(0xFFA9D1F0);
  static const blueText = Color(0xFF3D7DB5);
  static const lavender = Color(0xFFDCD2E8);
  static const lavenderBg = Color(0xFFF3EEF8);
  static const border = Color(0xFFF1E4EA);
  static const borderDashed = Color(0xFFE7D3DC);
  static const success = Color(0xFF2E7D5B);
  static const danger = Color(0xFFC0392B);

  /// D02 photo slots: a filled slot's backdrop, an empty slot's dashed border and its plus sign.
  static const photoSlotFill = Color(0xFFF4F4F6);
  static const photoSlotBorder = Color(0xFFD9D9DE);
  static const photoSlotIcon = Color(0xFF9A9BA6);
}

/// Kind of app color, matching `public.color_kind` in the database.
enum DdColorKind { base, duo, mix }

/// One entry of the app's color list: white, the 6 duo colors and the 15 named mixes
/// (DD-UXD-001 sections 6.2 and 6.4; same keys as `public.colors`).
@immutable
class DdAppColor {
  const DdAppColor({
    required this.key,
    required this.name,
    required this.kind,
    required this.color,
    required this.tint,
    this.parents,
  });

  final String key;
  final String name;
  final DdColorKind kind;

  /// Full color: duo cards, buttons, chat header.
  final Color color;

  /// Light tint used when this color is the app background.
  final Color tint;

  /// For mixes: the keys of the two duo colors, in sorted order.
  final (String, String)? parents;
}

abstract final class DdAppColors {
  static const white = DdAppColor(
    key: 'white',
    name: 'White',
    kind: DdColorKind.base,
    color: Color(0xFFFFFFFF),
    tint: Color(0xFFFFFFFF),
  );

  static const duoColors = <DdAppColor>[
    DdAppColor(key: 'pink', name: 'Pink', kind: DdColorKind.duo, color: Color(0xFFF8C8DC), tint: Color(0xFFFDE7EF)),
    DdAppColor(key: 'blue', name: 'Blue', kind: DdColorKind.duo, color: Color(0xFFBFDDF5), tint: Color(0xFFE4F1FB)),
    DdAppColor(key: 'mint', name: 'Mint', kind: DdColorKind.duo, color: Color(0xFFC8EBD9), tint: Color(0xFFE6F6EE)),
    DdAppColor(key: 'peach', name: 'Peach', kind: DdColorKind.duo, color: Color(0xFFFBD9C4), tint: Color(0xFFFDEDE3)),
    DdAppColor(
      key: 'lavender',
      name: 'Lavender',
      kind: DdColorKind.duo,
      color: Color(0xFFDCD2F0),
      tint: Color(0xFFEFEAF9),
    ),
    DdAppColor(key: 'butter', name: 'Butter', kind: DdColorKind.duo, color: Color(0xFFFBEFB8), tint: Color(0xFFFDF7DC)),
  ];

  static const mixes = <DdAppColor>[
    DdAppColor(
      key: 'cotton_candy',
      name: 'Cotton candy',
      kind: DdColorKind.mix,
      color: Color(0xFFDCD3E9),
      tint: Color(0xFFF0EDF6),
      parents: ('blue', 'pink'),
    ),
    DdAppColor(
      key: 'rose_quartz',
      name: 'Rose quartz',
      kind: DdColorKind.mix,
      color: Color(0xFFE0DADB),
      tint: Color(0xFFF2EFF0),
      parents: ('mint', 'pink'),
    ),
    DdAppColor(
      key: 'peach_blossom',
      name: 'Peach blossom',
      kind: DdColorKind.mix,
      color: Color(0xFFFAD1D0),
      tint: Color(0xFFFDECEB),
      parents: ('peach', 'pink'),
    ),
    DdAppColor(
      key: 'orchid',
      name: 'Orchid',
      kind: DdColorKind.mix,
      color: Color(0xFFEACDE6),
      tint: Color(0xFFF6EAF4),
      parents: ('lavender', 'pink'),
    ),
    DdAppColor(
      key: 'strawberry_shortcake',
      name: 'Strawberry shortcake',
      kind: DdColorKind.mix,
      color: Color(0xFFFADCCA),
      tint: Color(0xFFFDF0E9),
      parents: ('butter', 'pink'),
    ),
    DdAppColor(
      key: 'sea_glass',
      name: 'Sea glass',
      kind: DdColorKind.mix,
      color: Color(0xFFC4E4E7),
      tint: Color(0xFFE6F4F5),
      parents: ('blue', 'mint'),
    ),
    DdAppColor(
      key: 'morning_mist',
      name: 'Morning mist',
      kind: DdColorKind.mix,
      color: Color(0xFFDDDBDD),
      tint: Color(0xFFF1F0F1),
      parents: ('blue', 'peach'),
    ),
    DdAppColor(
      key: 'periwinkle',
      name: 'Periwinkle',
      kind: DdColorKind.mix,
      color: Color(0xFFCED8F3),
      tint: Color(0xFFEAEFFA),
      parents: ('blue', 'lavender'),
    ),
    DdAppColor(
      key: 'sage',
      name: 'Sage',
      kind: DdColorKind.mix,
      color: Color(0xFFDDE6D7),
      tint: Color(0xFFF1F4EE),
      parents: ('blue', 'butter'),
    ),
    DdAppColor(
      key: 'chamomile',
      name: 'Chamomile',
      kind: DdColorKind.mix,
      color: Color(0xFFE2E2CF),
      tint: Color(0xFFF3F3EB),
      parents: ('mint', 'peach'),
    ),
    DdAppColor(
      key: 'cloud',
      name: 'Cloud',
      kind: DdColorKind.mix,
      color: Color(0xFFD2DFE5),
      tint: Color(0xFFECF2F4),
      parents: ('lavender', 'mint'),
    ),
    DdAppColor(
      key: 'honeydew',
      name: 'Honeydew',
      kind: DdColorKind.mix,
      color: Color(0xFFE2EDC9),
      tint: Color(0xFFF3F7E8),
      parents: ('butter', 'mint'),
    ),
    DdAppColor(
      key: 'rosewater',
      name: 'Rosewater',
      kind: DdColorKind.mix,
      color: Color(0xFFECD6DA),
      tint: Color(0xFFF7EEEF),
      parents: ('lavender', 'peach'),
    ),
    DdAppColor(
      key: 'apricot',
      name: 'Apricot',
      kind: DdColorKind.mix,
      color: Color(0xFFFBE4BE),
      tint: Color(0xFFFDF4E4),
      parents: ('butter', 'peach'),
    ),
    DdAppColor(
      key: 'oat_milk',
      name: 'Oat milk',
      kind: DdColorKind.mix,
      color: Color(0xFFECE1D4),
      tint: Color(0xFFF7F2ED),
      parents: ('butter', 'lavender'),
    ),
  ];

  static const all = <DdAppColor>[white, ...duoColors, ...mixes];

  /// Looks up a color by its database key; unknown keys fall back to white.
  static DdAppColor byKey(String key) => all.firstWhere((c) => c.key == key, orElse: () => white);

  /// The named mix of two duo colors, or the duo color itself when both are the same
  /// (DD-UXD-001 6.3). Returns null if either key is not a duo color.
  static DdAppColor? mixOf(String a, String b) {
    final isDuo = duoColors.map((c) => c.key).toSet();
    if (!isDuo.contains(a) || !isDuo.contains(b)) return null;
    if (a == b) return byKey(a);
    final (low, high) = a.compareTo(b) < 0 ? (a, b) : (b, a);
    for (final mix in mixes) {
      if (mix.parents == (low, high)) return mix;
    }
    return null;
  }

  /// Channel-by-channel average of two colors, rounded half up (DD-UXD-001 6.3).
  static Color average(Color a, Color b) {
    int channel(double x, double y) => (((x * 255).round() + (y * 255).round() + 1) ~/ 2);
    return Color.fromARGB(255, channel(a.r, b.r), channel(a.g, b.g), channel(a.b, b.b));
  }
}
