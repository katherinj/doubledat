final _emailPattern = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

/// [raw] tidied up, or null when it doesn't look like an email.
String? emailFrom(String raw) {
  final email = raw.trim().toLowerCase();
  return _emailPattern.hasMatch(email) ? email : null;
}
