import 'package:flutter/material.dart';

class SearchResult {
  final String id;
  final String title;
  final String? subtitle;
  final double? amount;
  final DateTime? date;
  final IconData icon;
  final String group;
  final String route;
  final Color? color;

  SearchResult({
    required this.id,
    required this.title,
    this.subtitle,
    this.amount,
    this.date,
    required this.icon,
    required this.group,
    required this.route,
    this.color,
  });
}
