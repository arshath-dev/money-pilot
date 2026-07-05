/// Life areas to categorize spending and budgeting at a high level.
enum LifeArea {
  personal,
  business,
  trading,
  investment,
  friends,
  family,
  outing,
  learning,
  health,
  other,
}

extension LifeAreaExtension on LifeArea {
  String get name {
    switch (this) {
      case LifeArea.personal: return 'Personal';
      case LifeArea.business: return 'Business';
      case LifeArea.trading: return 'Trading';
      case LifeArea.investment: return 'Investment';
      case LifeArea.friends: return 'Friends';
      case LifeArea.family: return 'Family';
      case LifeArea.outing: return 'Outing';
      case LifeArea.learning: return 'Learning';
      case LifeArea.health: return 'Health';
      case LifeArea.other: return 'Other';
    }
  }
}
