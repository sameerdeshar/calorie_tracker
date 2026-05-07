import 'nutrition.dart';

enum MealType { breakfast, lunch, dinner, snack }

extension MealTypeExtension on MealType {
  String get label {
    switch (this) {
      case MealType.breakfast:
        return 'Breakfast';
      case MealType.lunch:
        return 'Lunch';
      case MealType.dinner:
        return 'Dinner';
      case MealType.snack:
        return 'Snack';
    }
  }

  String get emoji {
    switch (this) {
      case MealType.breakfast:
        return '🌅';
      case MealType.lunch:
        return '☀️';
      case MealType.dinner:
        return '🌙';
      case MealType.snack:
        return '🎯';
    }
  }
}

class FoodEntry {
  final String id;
  final String name;
  final Nutrition nutrition;
  final MealType mealType;
  final DateTime timestamp;
  final double servingSize;
  final String servingUnit;
  final String? imagePath;
  final String? notes;

  FoodEntry({
    required this.id,
    required this.name,
    required this.nutrition,
    required this.mealType,
    required this.timestamp,
    this.servingSize = 1.0,
    this.servingUnit = 'serving',
    this.imagePath,
    this.notes,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'nutrition': nutrition.toJson(),
        'mealType': mealType.index,
        'timestamp': timestamp.toIso8601String(),
        'servingSize': servingSize,
        'servingUnit': servingUnit,
        'imagePath': imagePath,
        'notes': notes,
      };

  factory FoodEntry.fromJson(Map<String, dynamic> json) => FoodEntry(
        id: json['id'],
        name: json['name'],
        nutrition: Nutrition.fromJson(json['nutrition'] is String
            ? {}
            : Map<String, dynamic>.from(json['nutrition'])),
        mealType: MealType.values[json['mealType'] ?? 0],
        timestamp: DateTime.parse(json['timestamp']),
        servingSize: (json['servingSize'] ?? 1.0).toDouble(),
        servingUnit: json['servingUnit'] ?? 'serving',
        imagePath: json['imagePath'],
        notes: json['notes'],
      );
}
