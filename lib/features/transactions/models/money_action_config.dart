import 'package:flutter/material.dart';

enum MoneyActionGroup {
  income,
  expense,
  transfer,
  trading,
  investment,
  travel,
  business,
  billsSubscriptions,
  goals,
  other
}

extension MoneyActionGroupExtension on MoneyActionGroup {
  String get name {
    switch (this) {
      case MoneyActionGroup.income: return 'Income';
      case MoneyActionGroup.expense: return 'Expense';
      case MoneyActionGroup.transfer: return 'Transfer';
      case MoneyActionGroup.trading: return 'Trading';
      case MoneyActionGroup.investment: return 'Investment';
      case MoneyActionGroup.travel: return 'Travel';
      case MoneyActionGroup.business: return 'Business';
      case MoneyActionGroup.billsSubscriptions: return 'Bills & Subscriptions';
      case MoneyActionGroup.goals: return 'Goals';
      case MoneyActionGroup.other: return 'Other';
    }
  }
}

class MoneyActionConfig {
  final String id;
  final String type; // 'income', 'expense', 'transfer'
  final String title;
  final String description;
  final IconData icon;
  final MoneyActionGroup group;

  const MoneyActionConfig({
    required this.id,
    required this.type,
    required this.title,
    required this.description,
    required this.icon,
    required this.group,
  });

  bool get isTransferAction => [
    'normal_transfer',
    'trading_deposit',
    'trading_withdrawal',
    'investment_deposit',
    'investment_withdrawal',
    'goal_contribution',
    'goal_withdrawal',
  ].contains(id);

  bool get requiresCategory => [
    'normal_expense',
    'purchase',
    'travel_expense',
    'business_expense',
    'project_expense',
    'normal_income'
  ].contains(id);

  bool get requiresToAccount => [
    'normal_transfer',
  ].contains(id);

  bool get requiresTradingAccount => [
    'trading_deposit',
    'trading_withdrawal',
    'trading_profit',
    'trading_loss',
    'trading_charges'
  ].contains(id);

  bool get requiresInvestment => [
    'investment_deposit',
    'investment_withdrawal',
    'investment_return'
  ].contains(id);

  bool get requiresBill => id == 'bill_payment';
  bool get requiresSubscription => id == 'subscription_payment';
  bool get requiresTravel => ['travel_expense', 'travel_booking', 'travel_refund', 'travel_split_received', 'travel_split_paid'].contains(id);
  bool get requiresClient => ['client_payment', 'business_expense', 'project_expense'].contains(id); 
  bool get requiresProject => ['project_expense'].contains(id); 
  bool get requiresGoal => ['goal_contribution', 'goal_withdrawal'].contains(id);
  bool get requiresPendingPayment => ['debt_repayment', 'debt_paid'].contains(id);

  static MoneyActionConfig? getActionById(String id) {
    try {
      return allMoneyActionConfigs.firstWhere((action) => action.id == id);
    } catch (_) {
      return null;
    }
  }
}

final List<MoneyActionConfig> allMoneyActionConfigs = [
  // INCOME GROUP
  const MoneyActionConfig(
    id: 'normal_income', type: 'income', title: 'Normal Income', description: 'Salary or generic income', icon: Icons.arrow_downward, group: MoneyActionGroup.income,
  ),
  const MoneyActionConfig(
    id: 'client_payment', type: 'income', title: 'Client Payment', description: 'Payment received from a business client', icon: Icons.person_add_alt_1, group: MoneyActionGroup.income,
  ),
  const MoneyActionConfig(
    id: 'investment_return', type: 'income', title: 'Investment Return', description: 'Dividends or returns from investments', icon: Icons.show_chart, group: MoneyActionGroup.income,
  ),
  const MoneyActionConfig(
    id: 'trading_profit', type: 'income', title: 'Trading Profit', description: 'Profit realized from trading', icon: Icons.candlestick_chart, group: MoneyActionGroup.income,
  ),
  const MoneyActionConfig(
    id: 'travel_refund', type: 'income', title: 'Travel Refund', description: 'Refund for a cancelled trip or booking', icon: Icons.flight_land, group: MoneyActionGroup.income,
  ),
  const MoneyActionConfig(
    id: 'travel_split_received', type: 'income', title: 'Travel Split Received', description: 'Money received back for travel', icon: Icons.group_add, group: MoneyActionGroup.income,
  ),
  const MoneyActionConfig(
    id: 'debt_repayment', type: 'income', title: 'Debt Repayment Received', description: 'Money someone owed you', icon: Icons.payments, group: MoneyActionGroup.income,
  ),
  
  // EXPENSE GROUP
  const MoneyActionConfig(
    id: 'normal_expense', type: 'expense', title: 'Normal Expense', description: 'Daily spending from one account', icon: Icons.arrow_upward, group: MoneyActionGroup.expense,
  ),
  const MoneyActionConfig(
    id: 'purchase', type: 'expense', title: 'Purchase', description: 'Buying a specific item or product', icon: Icons.shopping_bag_outlined, group: MoneyActionGroup.expense,
  ),
  const MoneyActionConfig(
    id: 'business_expense', type: 'expense', title: 'Business Expense', description: 'Generic business operational cost', icon: Icons.business_center_outlined, group: MoneyActionGroup.expense,
  ),
  const MoneyActionConfig(
    id: 'project_expense', type: 'expense', title: 'Project Expense', description: 'Cost tied to a specific business project', icon: Icons.assignment_outlined, group: MoneyActionGroup.expense,
  ),
  const MoneyActionConfig(
    id: 'debt_paid', type: 'expense', title: 'Debt Paid', description: 'Paying back money you owed', icon: Icons.payments, group: MoneyActionGroup.expense,
  ),
  
  // TRANSFER GROUP
  const MoneyActionConfig(
    id: 'normal_transfer', type: 'transfer', title: 'Normal Transfer', description: 'Moving money between your own accounts', icon: Icons.swap_horiz, group: MoneyActionGroup.transfer,
  ),
  
  // TRADING GROUP
  const MoneyActionConfig(
    id: 'trading_deposit', type: 'transfer', title: 'Trading Deposit', description: 'Move money from bank into trading account', icon: Icons.login, group: MoneyActionGroup.trading,
  ),
  const MoneyActionConfig(
    id: 'trading_withdrawal', type: 'transfer', title: 'Trading Withdrawal', description: 'Move money from trading to bank', icon: Icons.logout, group: MoneyActionGroup.trading,
  ),
  const MoneyActionConfig(
    id: 'trading_loss', type: 'expense', title: 'Trading Loss', description: 'Loss realized from trading', icon: Icons.trending_down, group: MoneyActionGroup.trading,
  ),
  const MoneyActionConfig(
    id: 'trading_charges', type: 'expense', title: 'Trading Charges', description: 'Brokerage or taxes paid on trading', icon: Icons.price_change_outlined, group: MoneyActionGroup.trading,
  ),

  // INVESTMENT GROUP
  const MoneyActionConfig(
    id: 'investment_deposit', type: 'transfer', title: 'Investment Deposit', description: 'Move money into an investment asset', icon: Icons.savings_outlined, group: MoneyActionGroup.investment,
  ),
  const MoneyActionConfig(
    id: 'investment_withdrawal', type: 'transfer', title: 'Investment Withdrawal', description: 'Withdraw money from an investment', icon: Icons.account_balance_outlined, group: MoneyActionGroup.investment,
  ),

  // TRAVEL GROUP
  const MoneyActionConfig(
    id: 'travel_expense', type: 'expense', title: 'Travel Expense', description: 'Spending during a trip', icon: Icons.flight_takeoff, group: MoneyActionGroup.travel,
  ),
  const MoneyActionConfig(
    id: 'travel_booking', type: 'expense', title: 'Travel Booking', description: 'Pre-paying flights, hotels, or transport', icon: Icons.hotel_outlined, group: MoneyActionGroup.travel,
  ),
  const MoneyActionConfig(
    id: 'travel_split_paid', type: 'expense', title: 'Travel Split Paid', description: 'Paying your share for someone else', icon: Icons.group_remove, group: MoneyActionGroup.travel,
  ),

  // BILLS & SUBSCRIPTIONS
  const MoneyActionConfig(
    id: 'bill_payment', type: 'expense', title: 'Bill Payment', description: 'Paying a tracked bill', icon: Icons.receipt_long_outlined, group: MoneyActionGroup.billsSubscriptions,
  ),
  const MoneyActionConfig(
    id: 'subscription_payment', type: 'expense', title: 'Subscription Payment', description: 'Paying a recurring subscription', icon: Icons.autorenew, group: MoneyActionGroup.billsSubscriptions,
  ),

  // GOALS GROUP
  const MoneyActionConfig(
    id: 'goal_contribution', type: 'transfer', title: 'Goal Contribution', description: 'Put money towards a saving goal', icon: Icons.flag, group: MoneyActionGroup.goals,
  ),
  const MoneyActionConfig(
    id: 'goal_withdrawal', type: 'transfer', title: 'Goal Withdrawal', description: 'Take money out of a saving goal', icon: Icons.flag_outlined, group: MoneyActionGroup.goals,
  ),

  // OTHER GROUP
  const MoneyActionConfig(
    id: 'cash_adjustment_income', type: 'income', title: 'Cash Adjustment (Up)', description: 'Found cash or manual adjustment upwards', icon: Icons.account_balance_wallet_outlined, group: MoneyActionGroup.other,
  ),
  const MoneyActionConfig(
    id: 'cash_adjustment_expense', type: 'expense', title: 'Cash Adjustment (Down)', description: 'Lost cash or manual adjustment downwards', icon: Icons.money_off_outlined, group: MoneyActionGroup.other,
  ),
];
