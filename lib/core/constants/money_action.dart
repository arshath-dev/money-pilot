// ignore_for_file: constant_identifier_names
/// Defines every distinct money movement in the system.
/// This prevents confusion between simple "Income/Expense/Transfer"
/// and actual financial impacts (like trading deposits vs actual expenses).
enum MoneyAction {
  // Income actions
  normal_income,
  client_payment,
  trading_profit,
  investment_return,
  travel_refund,
  travel_split_received,
  cash_adjustment_income,

  // Expense actions
  normal_expense,
  purchase,
  bill_payment,
  subscription_payment,
  trading_loss,
  trading_charges,
  travel_expense,
  travel_booking,
  travel_split_paid,
  cash_adjustment_expense,
  business_expense,
  project_expense,

  // Transfer / excluded actions
  normal_transfer,
  trading_deposit,
  trading_withdrawal,
  investment_deposit,
  investment_withdrawal,
  goal_contribution,
  goal_withdrawal,
}

extension MoneyActionExtension on MoneyAction {
  String get displayName {
    switch (this) {
      case MoneyAction.normal_income: return 'Income';
      case MoneyAction.client_payment: return 'Client Payment';
      case MoneyAction.trading_profit: return 'Trading Profit';
      case MoneyAction.investment_return: return 'Investment Return';
      case MoneyAction.travel_refund: return 'Travel Refund';
      case MoneyAction.travel_split_received: return 'Travel Split Received';
      case MoneyAction.cash_adjustment_income: return 'Cash Adjustment Income';
      
      case MoneyAction.normal_expense: return 'Expense';
      case MoneyAction.purchase: return 'Purchase';
      case MoneyAction.bill_payment: return 'Bill Payment';
      case MoneyAction.subscription_payment: return 'Subscription Payment';
      case MoneyAction.trading_loss: return 'Trading Loss';
      case MoneyAction.trading_charges: return 'Trading Charges';
      case MoneyAction.travel_expense: return 'Travel Expense';
      case MoneyAction.travel_booking: return 'Travel Booking';
      case MoneyAction.travel_split_paid: return 'Travel Split Paid';
      case MoneyAction.cash_adjustment_expense: return 'Cash Adjustment Expense';
      case MoneyAction.business_expense: return 'Business Expense';
      case MoneyAction.project_expense: return 'Project Expense';
      
      case MoneyAction.normal_transfer: return 'Transfer';
      case MoneyAction.trading_deposit: return 'Trading Deposit';
      case MoneyAction.trading_withdrawal: return 'Trading Withdrawal';
      case MoneyAction.investment_deposit: return 'Investment Deposit';
      case MoneyAction.investment_withdrawal: return 'Investment Withdrawal';
      case MoneyAction.goal_contribution: return 'Goal Contribution';
      case MoneyAction.goal_withdrawal: return 'Goal Withdrawal';
    }
  }

  /// The underlying "basic" transaction type ('income', 'expense', or 'transfer').
  String get baseType {
    switch (this) {
      case MoneyAction.normal_income:
      case MoneyAction.client_payment:
      case MoneyAction.trading_profit:
      case MoneyAction.investment_return:
      case MoneyAction.travel_refund:
      case MoneyAction.travel_split_received:
      case MoneyAction.cash_adjustment_income:
        return 'income';
        
      case MoneyAction.normal_expense:
      case MoneyAction.purchase:
      case MoneyAction.bill_payment:
      case MoneyAction.subscription_payment:
      case MoneyAction.trading_loss:
      case MoneyAction.trading_charges:
      case MoneyAction.travel_expense:
      case MoneyAction.travel_booking:
      case MoneyAction.travel_split_paid:
      case MoneyAction.cash_adjustment_expense:
      case MoneyAction.business_expense:
      case MoneyAction.project_expense:
        return 'expense';
        
      case MoneyAction.normal_transfer:
      case MoneyAction.trading_deposit:
      case MoneyAction.trading_withdrawal:
      case MoneyAction.investment_deposit:
      case MoneyAction.investment_withdrawal:
      case MoneyAction.goal_contribution:
      case MoneyAction.goal_withdrawal:
        return 'transfer';
    }
  }

  /// Whether this action counts as a "Monthly Income" in standard reports.
  bool get countsAsMonthlyIncome {
    switch (this) {
      case MoneyAction.normal_income:
      case MoneyAction.client_payment:
      case MoneyAction.trading_profit:
      case MoneyAction.investment_return:
      case MoneyAction.cash_adjustment_income:
        return true;
      default:
        return false;
    }
  }

  /// Whether this action counts as a "Monthly Expense" in standard reports.
  bool get countsAsMonthlyExpense {
    switch (this) {
      case MoneyAction.normal_expense:
      case MoneyAction.purchase:
      case MoneyAction.bill_payment:
      case MoneyAction.subscription_payment:
      case MoneyAction.travel_expense:
      case MoneyAction.travel_booking:
      case MoneyAction.travel_split_paid:
      case MoneyAction.cash_adjustment_expense:
      case MoneyAction.business_expense:
      case MoneyAction.project_expense:
        return true;
      // Trading loss/charges are deducted from trading P&L, not normal monthly expenses
      // Asset deposits (tradingDeposit, investmentDeposit) are NEVER monthly expenses.
      default:
        return false;
    }
  }
}

