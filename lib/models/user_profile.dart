enum ActivityLevel { sedentary, light, moderate, active, veryActive }
enum Goal { loseWeight, maintain, gainWeight, buildMuscle }

extension ActivityLevelExtension on ActivityLevel {
  String get label {
    switch (this) {
      case ActivityLevel.sedentary:
        return 'Sedentary';
      case ActivityLevel.light:
        return 'Lightly Active';
      case ActivityLevel.moderate:
        return 'Moderately Active';
      case ActivityLevel.active:
        return 'Very Active';
      case ActivityLevel.veryActive:
        return 'Extra Active';
    }
  }

  double get multiplier {
    switch (this) {
      case ActivityLevel.sedentary:
        return 1.2;
      case ActivityLevel.light:
        return 1.375;
      case ActivityLevel.moderate:
        return 1.55;
      case ActivityLevel.active:
        return 1.725;
      case ActivityLevel.veryActive:
        return 1.9;
    }
  }
}

extension GoalExtension on Goal {
  String get label {
    switch (this) {
      case Goal.loseWeight:
        return 'Lose Weight';
      case Goal.maintain:
        return 'Maintain Weight';
      case Goal.gainWeight:
        return 'Gain Weight';
      case Goal.buildMuscle:
        return 'Build Muscle';
    }
  }

  double get calorieAdjustment {
    switch (this) {
      case Goal.loseWeight:
        return -500;
      case Goal.maintain:
        return 0;
      case Goal.gainWeight:
        return 300;
      case Goal.buildMuscle:
        return 200;
    }
  }
}

class UserProfile {
  final String name;
  final int age;
  final double heightCm;
  final double weightKg;
  final bool isMale;
  final ActivityLevel activityLevel;
  final Goal goal;
  final double? customCalorieGoal;

  UserProfile({
    required this.name,
    required this.age,
    required this.heightCm,
    required this.weightKg,
    required this.isMale,
    this.activityLevel = ActivityLevel.moderate,
    this.goal = Goal.maintain,
    this.customCalorieGoal,
  });

  double get bmr {
    if (isMale) {
      return 88.362 + (13.397 * weightKg) + (4.799 * heightCm) - (5.677 * age);
    } else {
      return 447.593 + (9.247 * weightKg) + (3.098 * heightCm) - (4.330 * age);
    }
  }

  double get tdee => bmr * activityLevel.multiplier;

  double get dailyCalorieGoal =>
      customCalorieGoal ?? (tdee + goal.calorieAdjustment).clamp(1200, 4000);

  double get dailyProteinGoal => weightKg * 1.6;
  double get dailyCarbGoal => (dailyCalorieGoal * 0.45) / 4;
  double get dailyFatGoal => (dailyCalorieGoal * 0.30) / 9;

  Map<String, dynamic> toJson() => {
        'name': name,
        'age': age,
        'heightCm': heightCm,
        'weightKg': weightKg,
        'isMale': isMale,
        'activityLevel': activityLevel.index,
        'goal': goal.index,
        'customCalorieGoal': customCalorieGoal,
      };

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
        name: json['name'] ?? 'User',
        age: json['age'] ?? 25,
        heightCm: (json['heightCm'] ?? 170).toDouble(),
        weightKg: (json['weightKg'] ?? 70).toDouble(),
        isMale: json['isMale'] ?? true,
        activityLevel:
            ActivityLevel.values[json['activityLevel'] ?? 2],
        goal: Goal.values[json['goal'] ?? 1],
        customCalorieGoal: json['customCalorieGoal']?.toDouble(),
      );

  UserProfile copyWith({
    String? name,
    int? age,
    double? heightCm,
    double? weightKg,
    bool? isMale,
    ActivityLevel? activityLevel,
    Goal? goal,
    double? customCalorieGoal,
  }) =>
      UserProfile(
        name: name ?? this.name,
        age: age ?? this.age,
        heightCm: heightCm ?? this.heightCm,
        weightKg: weightKg ?? this.weightKg,
        isMale: isMale ?? this.isMale,
        activityLevel: activityLevel ?? this.activityLevel,
        goal: goal ?? this.goal,
        customCalorieGoal: customCalorieGoal ?? this.customCalorieGoal,
      );

  static UserProfile get defaultProfile => UserProfile(
        name: 'User',
        age: 25,
        heightCm: 170,
        weightKg: 70,
        isMale: true,
      );
}

