import '../constants/money_action.dart';

class MoneyActionMapper {
  static MoneyAction fromString(String actionString) {
    for (final action in MoneyAction.values) {
      if (action.name == actionString) {
        return action;
      }
    }
    return MoneyAction.normal_expense;
  }
}
