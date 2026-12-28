import 'dart:ui';

/// Turns the logo's SVG path data into a [Path]. Handles only what the logo uses: absolute M, L, H, V, Q and Z.
Path parseLogoPath(String data) {
  final path = Path();
  final numbers = RegExp(r'-?\d+(?:\.\d+)?');
  var x = 0.0;
  var y = 0.0;
  for (final match in RegExp('([A-Za-z])([^A-Za-z]*)').allMatches(data)) {
    final args = [for (final n in numbers.allMatches(match[2] ?? '')) double.parse(n[0] ?? '')];
    switch ((match[1], args)) {
      case ('M', [final toX, final toY]):
        (x, y) = (toX, toY);
        path.moveTo(x, y);
      case ('L', [final toX, final toY]):
        (x, y) = (toX, toY);
        path.lineTo(x, y);
      case ('H', [final toX]):
        x = toX;
        path.lineTo(x, y);
      case ('V', [final toY]):
        y = toY;
        path.lineTo(x, y);
      case ('Q', [final controlX, final controlY, final toX, final toY]):
        (x, y) = (toX, toY);
        path.quadraticBezierTo(controlX, controlY, x, y);
      case ('Z', []):
        path.close();
      default:
        throw FormatException('Unsupported path command', match[0]);
    }
  }
  return path;
}
