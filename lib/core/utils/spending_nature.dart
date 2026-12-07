/// Whether an expense is a fixed commitment (rent, plans, subscriptions)
/// or flexible day-to-day spending (food, shopping, fuel).
///
/// Values are stored lowercase. Older records may hold 'Fixed', 'Variable'
/// or other casings, so always read them through [normalizeSpendingNature].
class SpendingNature {
  static const fixed = 'fixed';
  static const flexible = 'flexible';

  /// Value → label, in the order the form shows them.
  static const labels = {fixed: 'Fixed', flexible: 'Flexible'};
}

/// Maps any stored spelling to 'fixed' or 'flexible' ('Variable' counts as
/// flexible). Returns null for empty or unknown values.
String? normalizeSpendingNature(String? value) {
  final v = value?.trim().toLowerCase();
  if (v == null || v.isEmpty) return null;
  if (v == 'variable') return SpendingNature.flexible;
  return SpendingNature.labels.containsKey(v) ? v : null;
}
