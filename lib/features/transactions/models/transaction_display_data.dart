import 'package:flutter/material.dart';

class TransactionDisplayData {
  final String id;
  final String title;
  final String subtitle;
  final String amountText;

  /// The amount without sign, and '+', '-' or '' for transfers.
  final double amount;
  final String amountSign;
  final String dateText;

  /// When it happened, for grouping rows by day.
  final DateTime? date;
  final String accountText;
  final String? categoryText;
  final String? linkedContextText;
  final String moneyActionLabel;
  final String moneyAction;
  final bool isIncome;
  final bool isExpense;
  final bool isTransfer;
  final String? notePreview;

  /// What it was typed as, when its saved amount drifted from that,
  /// e.g. '₹20,000'.
  final String? originalAmountText;

  /// The currency it was entered in, when not the app's (e.g. 'USD'), and
  /// the amount in it. It is shown in that currency; [amount] is the
  /// converted figure in the app's currency.
  final String? foreignCurrency;
  final double? foreignAmount;

  TransactionDisplayData({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.amountText,
    this.amount = 0,
    this.amountSign = '',
    required this.dateText,
    this.date,
    required this.accountText,
    this.categoryText,
    this.linkedContextText,
    required this.moneyActionLabel,
    required this.moneyAction,
    required this.isIncome,
    required this.isExpense,
    required this.isTransfer,
    this.notePreview,
    this.originalAmountText,
    this.foreignCurrency,
    this.foreignAmount,
  });

  Color get amountColor {
    if (isIncome) return Colors.green;
    if (isExpense) return Colors.red;
    return Colors.grey;
  }
}
