import '../../../data/models/life_area_model.dart';

/// A transaction's (or budget's) life area is saved as the area's id when
/// picked from the list, but older auto-fill and Smart Add saved its name
/// ("Business"). These helpers accept either.

/// The life area [value] refers to, by id or by name (any case); null when
/// none matches.
LifeAreaModel? findLifeArea(Iterable<LifeAreaModel> areas, String? value) {
  if (value == null || value.trim().isEmpty) return null;
  for (final a in areas) {
    if (a.id == value) return a;
  }
  final name = value.trim().toLowerCase();
  for (final a in areas) {
    if (a.name.trim().toLowerCase() == name) return a;
  }
  return null;
}

/// The value to save for [value]: the matching area's id, else [value].
String? lifeAreaIdFor(Iterable<LifeAreaModel> areas, String? value) => findLifeArea(areas, value)?.id ?? value;

/// A name to show for [value]: the area's name, the saved name itself when
/// no area matches, or [unknown] for an id whose area is gone.
String lifeAreaLabel(Iterable<LifeAreaModel> areas, String value, {String unknown = 'Unknown area'}) {
  final area = findLifeArea(areas, value);
  if (area != null) return area.name;
  return looksLikeLifeAreaId(value) ? unknown : value;
}

/// Whether [a] and [b] mean the same life area (either may be id or name).
bool sameLifeArea(Iterable<LifeAreaModel> areas, String? a, String? b) {
  if (a == null || b == null) return a == b;
  if (a == b) return true;
  final areaA = findLifeArea(areas, a), areaB = findLifeArea(areas, b);
  if (areaA != null && areaB != null) return areaA.id == areaB.id;
  return a.trim().toLowerCase() == b.trim().toLowerCase();
}

/// Whether [value] is a saved id (a UUID, or a test-data `seed_` id) rather
/// than a name.
bool looksLikeLifeAreaId(String value) => RegExp(r'^([0-9a-fA-F]{8}-[0-9a-fA-F]{4}-|seed_)').hasMatch(value.trim());
