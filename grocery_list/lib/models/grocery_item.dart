import 'dart:convert'; // Потрібно для кодування JSON
import 'package:flutter/material.dart';

enum GroceryCategory {
  produce,
  dairy,
  bakery,
  meat,
  other,
  all,
}

extension CategoryExtension on GroceryCategory {
  String get nameUK {
    switch (this) {
      case GroceryCategory.produce: return 'Овочі/Фрукти';
      case GroceryCategory.dairy: return 'Молочні';
      case GroceryCategory.bakery: return 'Випічка';
      case GroceryCategory.meat: return 'М\'ясо';
      case GroceryCategory.other: return 'Інше';
      case GroceryCategory.all: return 'Всі';
    }
  }

  Color get color {
    switch (this) {
      case GroceryCategory.produce: return Colors.green;
      case GroceryCategory.dairy: return Colors.blue;
      case GroceryCategory.bakery: return Colors.orange;
      case GroceryCategory.meat: return Colors.red;
      case GroceryCategory.other: return Colors.grey;
      case GroceryCategory.all: return Colors.black;
    }
  }
}

class GroceryItem {
  String id;
  String name;
  int quantity;
  GroceryCategory category;
  bool isBought;
  DateTime createdAt;
  String? imagePath;

  GroceryItem({
    required this.id,
    required this.name,
    required this.quantity,
    required this.category,
    this.isBought = false,
    required this.createdAt,
    this.imagePath,
  });


  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'quantity': quantity,
      'categoryIndex': category.index, // Зберігаємо індекс enum
      'isBought': isBought,
      'createdAt': createdAt.toIso8601String(),
      'imagePath': imagePath,
    };
  }

  factory GroceryItem.fromMap(Map<String, dynamic> map) {
    return GroceryItem(
      id: map['id'],
      name: map['name'],
      quantity: map['quantity'],
      category: GroceryCategory.values[map['categoryIndex'] ?? 4], 
      isBought: map['isBought'] ?? false,
      createdAt: DateTime.parse(map['createdAt']),
      imagePath: map['imagePath'],
    );
  }


  String toJson() => json.encode(toMap());
  factory GroceryItem.fromJson(String source) => GroceryItem.fromMap(json.decode(source));
}