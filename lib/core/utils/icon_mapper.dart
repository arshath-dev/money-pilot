import 'package:flutter/material.dart';

class IconMapper {
  static const Map<String, IconData> _iconMap = {
    'star_regular': Icons.star_outline,
    'star': Icons.star,
    'home': Icons.home_outlined,
    'home_regular': Icons.home_outlined,
    'heart': Icons.favorite_outline,
    'heart_regular': Icons.favorite_outline,
    'money': Icons.attach_money,
    'money_regular': Icons.attach_money,
    'shopping': Icons.shopping_bag_outlined,
    'shopping_regular': Icons.shopping_bag_outlined,
    'food': Icons.restaurant_outlined,
    'food_regular': Icons.restaurant_outlined,
    'transport': Icons.directions_car_outlined,
    'transport_regular': Icons.directions_car_outlined,
    'health': Icons.local_hospital_outlined,
    'health_regular': Icons.local_hospital_outlined,
    'education': Icons.school_outlined,
    'education_regular': Icons.school_outlined,
    'entertainment': Icons.movie_outlined,
    'entertainment_regular': Icons.movie_outlined,
    'work': Icons.work_outline,
    'work_regular': Icons.work_outline,
    'travel': Icons.flight_outlined,
    'travel_regular': Icons.flight_outlined,
    'fitness': Icons.fitness_center_outlined,
    'fitness_regular': Icons.fitness_center_outlined,
    'family': Icons.family_restroom_outlined,
    'family_regular': Icons.family_restroom_outlined,
    'personal': Icons.person_outline,
    'personal_regular': Icons.person_outline,
    'savings': Icons.savings_outlined,
    'savings_regular': Icons.savings_outlined,
    'investment': Icons.trending_up,
    'investment_regular': Icons.trending_up,
    'outing': Icons.celebration_outlined,
    'outing_regular': Icons.celebration_outlined,
    'bills': Icons.receipt_long_outlined,
    'bills_regular': Icons.receipt_long_outlined,
    'subscription': Icons.subscriptions_outlined,
    'subscription_regular': Icons.subscriptions_outlined,
  };

  static IconData getIcon(String iconName) {
    return _iconMap[iconName.toLowerCase()] ?? Icons.category_outlined;
  }
}
