/// [text] with its first letter in upper case; the rest is left as typed.
String capitalizeFirst(String text) {
  if (text.isEmpty) return text;
  return text[0].toUpperCase() + text.substring(1);
}

/// Trims [text] and capitalizes its first letter; null when blank.
/// Used for transaction titles and notes.
String? tidyText(String? text) {
  final t = text?.trim();
  if (t == null || t.isEmpty) return null;
  return capitalizeFirst(t);
}
