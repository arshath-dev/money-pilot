/// Categorization for purchases and expenses to evaluate spending habits.
enum NeedWant {
  need,
  want,
  investment,
  waste,
}

extension NeedWantExtension on NeedWant {
  String get name {
    switch (this) {
      case NeedWant.need: return 'Need';
      case NeedWant.want: return 'Want';
      case NeedWant.investment: return 'Investment';
      case NeedWant.waste: return 'Waste';
    }
  }
}
