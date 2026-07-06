import 'package:flutter/material.dart';

class TransactionDisplayData {
  final String id;
  final String title;
  final String subtitle;
  final String amountText;
  final String dateText;
  final String accountText;
  final String? categoryText;
  final String? linkedContextText;
  final String moneyActionLabel;
  final String moneyAction;
  final bool isIncome;
  final bool isExpense;
  final bool isTransfer;
  final String? notePreview;

  TransactionDisplayData({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.amountText,
    required this.dateText,
    required this.accountText,
    this.categoryText,
    this.linkedContextText,
    required this.moneyActionLabel,
    required this.moneyAction,
    required this.isIncome,
    required this.isExpense,
    required this.isTransfer,
    this.notePreview,
  });

  Color get amountColor {
    if (isIncome) return Colors.green;
    if (isExpense) return Colors.red;
    return Colors.grey;
  }
}
