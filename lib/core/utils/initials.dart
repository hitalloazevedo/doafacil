/// First character of [text], uppercased, or [fallback] when empty.
String initialsOf(String text, {String fallback = '?'}) {
  final trimmed = text.trim();
  if (trimmed.isEmpty) return fallback;
  return String.fromCharCode(trimmed.runes.first).toUpperCase();
}
