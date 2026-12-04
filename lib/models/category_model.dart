import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

const Map<String, IconData> categoryIcons = {
  'restaurant': Icons.restaurant,
  'directions_bus': Icons.directions_bus,
  'shopping_bag': Icons.shopping_bag,
  'receipt_long': Icons.receipt_long,
  'movie': Icons.movie,
  'payments': Icons.payments,
  'home': Icons.home,
  'favorite': Icons.favorite,
  'school': Icons.school,
  'category': Icons.category,
};

class CategoryModel {
  final String id;
  final String userId;
  final String name;
  final String type; // 'income' or 'expense'
  final String icon;
  final int color;
  final bool isDefault;

  CategoryModel({
    required this.id,
    required this.userId,
    required this.name,
    required this.type,
    required this.icon,
    required this.color,
    required this.isDefault,
  });

  IconData get iconData => categoryIcons[icon] ?? Icons.category;
  Color get colorValue => Color(color);

  factory CategoryModel.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data()!;
    return CategoryModel(
      id: doc.id,
      userId: d['userId'] ?? '',
      name: d['name'] ?? '',
      type: d['type'] ?? 'expense',
      icon: d['icon'] ?? 'category',
      color: d['color'] ?? 0xFF6B7280,
      isDefault: d['isDefault'] ?? false,
    );
  }

  Map<String, dynamic> toMap() => {
    'userId': userId,
    'name': name,
    'type': type,
    'icon': icon,
    'color': color,
    'isDefault': isDefault,
  };
}
