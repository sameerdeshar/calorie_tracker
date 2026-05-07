class Nutrition {
  final double calories;
  final double protein;
  final double carbs;
  final double fat;
  final double fiber;
  final double sugar;
  final double sodium;
  final double cholesterol;
  final double saturatedFat;

  const Nutrition({
    this.calories = 0,
    this.protein = 0,
    this.carbs = 0,
    this.fat = 0,
    this.fiber = 0,
    this.sugar = 0,
    this.sodium = 0,
    this.cholesterol = 0,
    this.saturatedFat = 0,
  });

  Nutrition operator +(Nutrition other) {
    return Nutrition(
      calories: calories + other.calories,
      protein: protein + other.protein,
      carbs: carbs + other.carbs,
      fat: fat + other.fat,
      fiber: fiber + other.fiber,
      sugar: sugar + other.sugar,
      sodium: sodium + other.sodium,
      cholesterol: cholesterol + other.cholesterol,
      saturatedFat: saturatedFat + other.saturatedFat,
    );
  }

  Map<String, dynamic> toJson() => {
        'calories': calories,
        'protein': protein,
        'carbs': carbs,
        'fat': fat,
        'fiber': fiber,
        'sugar': sugar,
        'sodium': sodium,
        'cholesterol': cholesterol,
        'saturatedFat': saturatedFat,
      };

  factory Nutrition.fromJson(Map<String, dynamic> json) => Nutrition(
        calories: (json['calories'] ?? 0).toDouble(),
        protein: (json['protein'] ?? 0).toDouble(),
        carbs: (json['carbs'] ?? 0).toDouble(),
        fat: (json['fat'] ?? 0).toDouble(),
        fiber: (json['fiber'] ?? 0).toDouble(),
        sugar: (json['sugar'] ?? 0).toDouble(),
        sodium: (json['sodium'] ?? 0).toDouble(),
        cholesterol: (json['cholesterol'] ?? 0).toDouble(),
        saturatedFat: (json['saturatedFat'] ?? 0).toDouble(),
      );

  static Nutrition get zero => const Nutrition();
}

