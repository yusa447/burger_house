import 'package:flutter/material.dart';

class CategoryUi {
  const CategoryUi({
    required this.keyName,
    required this.title,
    required this.icon,
    required this.emoji,
    required this.color,
  });

  final String keyName;
  final String title;
  final IconData icon;
  final String emoji;
  final Color color;

  static const List<CategoryUi> all = [
    CategoryUi(
      keyName: 'burger',
      title: 'Hamburger',
      icon: Icons.lunch_dining_rounded,
      emoji: '🍔',
      color: Color(0xFFE94F37),
    ),
    CategoryUi(
      keyName: 'patates',
      title: 'Patates',
      icon: Icons.fastfood_rounded,
      emoji: '🍟',
      color: Color(0xFFFFB000),
    ),
    CategoryUi(
      keyName: 'icecek',
      title: 'İçecek',
      icon: Icons.local_drink_rounded,
      emoji: '🥤',
      color: Color(0xFF30A7D7),
    ),
    CategoryUi(
      keyName: 'sos',
      title: 'Sos',
      icon: Icons.water_drop_rounded,
      emoji: '🥫',
      color: Color(0xFF9D6CDF),
    ),
  ];

  static CategoryUi fromKey(String key) {
    return all.firstWhere(
      (category) => category.keyName == key,
      orElse: () => all.first,
    );
  }
}
