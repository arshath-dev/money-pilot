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

  /// What the transaction was entered as, when that was another currency
  /// (before the app's currency changed), e.g. '₹20,000'.
  final String? originalAmountText;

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
  });

  Color get amountColor {
    if (isIncome) return Colors.green;
    if (isExpense) return Colors.red;
    return Colors.grey;
  }
}
