/// Whether an expense was a need, a want, waste, or spent on growth.
///
/// Values are stored lowercase. Older records may hold 'Need', 'Want' and so
/// on, so always read them through [normalizeNeedWant].
class NeedWantType {
  static const need = 'need';
  static const want = 'want';
  static const waste = 'waste';
  static const growth = 'growth';

  /// Value → label, in the order the form shows them.
  static const labels = {need: 'Need', want: 'Want', waste: 'Waste', growth: 'Growth'};
}

/// Maps any stored spelling to one of the [NeedWantType] values.
/// Returns null for empty or unknown values.
String? normalizeNeedWant(String? value) {
  final v = value?.trim().toLowerCase();
  if (v == null || v.isEmpty) return null;
  return NeedWantType.labels.containsKey(v) ? v : null;
}
