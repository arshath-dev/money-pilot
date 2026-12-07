import 'package:finance_manager/core/utils/currency_formatter.dart';
import 'package:finance_manager/core/utils/date_formatter.dart';
import 'package:finance_manager/data/models/transaction_model.dart';
import 'package:finance_manager/data/models/account_model.dart';
import 'package:finance_manager/data/models/category_model.dart';
import 'package:finance_manager/data/models/client_model.dart';
import 'package:finance_manager/data/models/project_model.dart';
import 'package:finance_manager/data/models/travel_model.dart';
import 'package:finance_manager/data/models/bill_model.dart';
import 'package:finance_manager/data/models/subscription_model.dart';
import 'package:finance_manager/data/models/wishlist_model.dart';
import 'package:finance_manager/data/models/investment_model.dart';
import '../models/transaction_display_data.dart';

/// The currency [transaction] was entered in when that is not the app's
/// currency (e.g. 'USD' while the app uses INR); null otherwise. Such a
/// transaction is shown in that currency, with the converted amount small.
String? foreignCurrencyOf(TransactionModel transaction) {
  final code = transaction.originalCurrency?.toUpperCase();
  if (code == null || transaction.originalAmount == null) return null;
  return code == CurrencyFormatter.currencyCode ? null : code;
}

/// An exchange rate for display: 83.42, 1.0850, 0.0120.
String formatRate(double rate) {
  if (rate >= 100) return rate.toStringAsFixed(2);
  if (rate >= 1) return rate.toStringAsFixed(4).replaceFirst(RegExp(r'0{1,2}$'), '');
  return rate.toStringAsPrecision(3);
}

/// What [transaction] was typed as, e.g. '₹20,000', when it was entered in
/// the app's currency but its saved amount has drifted since (converted to
/// another currency and back before amounts were kept exact); null when it
/// reads the same, or when it was entered in another currency.
String? originalAmountLabel(TransactionModel transaction) {
  final currency = transaction.originalCurrency;
  final original = transaction.originalAmount;
  if (currency == null || original == null || foreignCurrencyOf(transaction) != null) return null;
  if ((original - transaction.amount).abs() < 0.005) return null;
  return CurrencyFormatter.formatIn(currency, original);
}

class TransactionMapper {
  static String mapMoneyActionLabel(String? moneyAction) {
    switch (moneyAction) {
      case 'normal_income': return 'Income';
      case 'normal_expense': return 'Expense';
      case 'purchase': return 'Purchase';
      case 'client_payment': return 'Client Payment';
      case 'business_expense': return 'Business Expense';
      case 'project_expense': return 'Project Expense';
      case 'bill_payment': return 'Bill Payment';
      case 'subscription_payment': return 'Subscription Payment';
      case 'trading_profit': return 'Trading Profit';
      case 'trading_loss': return 'Trading Loss';
      case 'trading_charges': return 'Trading Charges';
      case 'trading_deposit': return 'Trading Deposit';
      case 'trading_withdrawal': return 'Trading Withdrawal';
      case 'investment_deposit': return 'Investment Deposit';
      case 'investment_withdrawal': return 'Investment Withdrawal';
      case 'investment_return': return 'Investment Return';
      case 'travel_expense': return 'Travel Expense';
      case 'travel_booking': return 'Travel Booking';
      case 'travel_refund': return 'Travel Refund';
      case 'travel_split_paid': return 'Travel Split Paid';
      case 'travel_split_received': return 'Travel Split Received';
      case 'goal_contribution': return 'Goal Contribution';
      case 'goal_withdrawal': return 'Goal Withdrawal';
      case 'cash_adjustment_income': return 'Cash Adjustment Income';
      case 'cash_adjustment_expense': return 'Cash Adjustment Expense';
      case 'normal_transfer': return 'Transfer';
      default: return 'Transaction';
    }
  }

  static TransactionDisplayData mapToDisplayData({
    required TransactionModel transaction,
    AccountModel? account,
    CategoryModel? category,
    ClientModel? client,
    ProjectModel? project,
    TravelModel? travel,

    BillModel? bill,
    SubscriptionModel? subscription,
    WishlistModel? wishlist,
    InvestmentModel? investment,
    AccountModel? toAccount,
  }) {
    final bool isIncome = transaction.type == 'income';
    final bool isExpense = transaction.type == 'expense';
    final bool isTransfer = transaction.type == 'transfer';

    final String amountPrefix = isIncome ? '+' : (isTransfer ? '' : '-');
    final String? foreignCurrency = foreignCurrencyOf(transaction);
    final String amountText = foreignCurrency == null
        ? '$amountPrefix${CurrencyFormatter.format(transaction.amount)}'
        : '$amountPrefix${CurrencyFormatter.formatIn(foreignCurrency, transaction.originalAmount!)}';
    final String? originalAmountText = originalAmountLabel(transaction);
    
    final String dateText = DateFormatter.formatTransactionDate(transaction.date);
    
    final String accountText = account?.name ?? 'Unknown Account';
    final String? categoryText = category?.name;
    
    String? linkedContextText;
    if (client != null) {
      linkedContextText = client.name;
    } else if (project != null) {
      linkedContextText = project.title;
    } else if (travel != null) {
      linkedContextText = travel.destination;
    } else if (bill != null) {
      linkedContextText = bill.name;
    } else if (subscription != null) {
      linkedContextText = subscription.name;
    } else if (wishlist != null) {
      linkedContextText = wishlist.itemName;
    } else if (investment != null) {
      linkedContextText = investment.name;
    } else if (isTransfer && toAccount != null) {
      linkedContextText = '$accountText → ${toAccount.name}';
    }
    
    final String moneyActionLabel = mapMoneyActionLabel(transaction.moneyAction);
    
    String subtitle = moneyActionLabel;
    
    if (isTransfer) {
      if (toAccount != null) {
        subtitle = 'Transfer • $accountText → ${toAccount.name}';
      } else {
        subtitle = 'Transfer • $accountText';
      }
    } else {
      String contextPart = linkedContextText ?? categoryText ?? 'Uncategorized';
      
      // People Money Ledger Integration
      final String? person = transaction.receivedFromName ?? transaction.paidToName;
      if (person != null && person.isNotEmpty) {
        contextPart = person;
        
        // Add nature if available
        if (transaction.peopleMoneyNature != null) {
          final natureText = transaction.peopleMoneyNature!.replaceAll('_', ' ');
          final capitalizedNature = natureText.substring(0, 1).toUpperCase() + natureText.substring(1);
          contextPart += ' • $capitalizedNature';
        }
        
        // Add repayment status if repayable
        if (transaction.repaymentStatus == 'repayable') {
          contextPart += ' • Need to repay';
        }
      }
      
      subtitle = '$moneyActionLabel • $contextPart • $accountText';
    }

    String title = transaction.title != null && transaction.title!.trim().isNotEmpty 
        ? transaction.title! 
        : (linkedContextText ?? categoryText ?? moneyActionLabel);

    return TransactionDisplayData(
      id: transaction.id,
      title: title,
      subtitle: subtitle,
      amountText: amountText,
      amount: transaction.amount,
      amountSign: amountPrefix,
      dateText: dateText,
      date: transaction.date,
      accountText: accountText,
      categoryText: categoryText,
      linkedContextText: linkedContextText,
      moneyActionLabel: moneyActionLabel,
      moneyAction: transaction.moneyAction,
      isIncome: isIncome,
      isExpense: isExpense,
      isTransfer: isTransfer,
      notePreview: transaction.note,
      originalAmountText: originalAmountText,
      foreignCurrency: foreignCurrency,
      foreignAmount: foreignCurrency == null ? null : transaction.originalAmount,
    );
  }
}
