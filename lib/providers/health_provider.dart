import 'package:flutter/foundation.dart';
import '../models/food_entry.dart';
import '../models/nutrition.dart';
import '../models/user_profile.dart';
import '../models/weight_entry.dart';
import '../services/database_service.dart';
import '../services/preferences_service.dart';
import '../utils/unit_converter.dart';

class HealthProvider extends ChangeNotifier {
  final _db = DatabaseService.instance;
  final _prefs = PreferencesService();

  DateTime _selectedDate = DateTime.now();
  List<FoodEntry> _todayEntries = [];
  List<WeightEntry> _weightEntries = [];
  UserProfile _profile = UserProfile.defaultProfile;
  bool _isLoading = false;
  int _waterGlasses = 0;
  bool _isMetric = true;
  double? _goalWeightKg;

  // â”€â”€ Getters â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

  DateTime get selectedDate => _selectedDate;
  List<FoodEntry> get todayEntries => _todayEntries;
  List<WeightEntry> get weightEntries => _weightEntries;
  UserProfile get profile => _profile;
  bool get isLoading => _isLoading;
  int get waterGlasses => _waterGlasses;
  bool get isMetric => _isMetric;
  double? get goalWeightKg => _goalWeightKg;

  Nutrition get todayNutrition => _todayEntries.fold(
        Nutrition.zero,
        (total, entry) => total + entry.nutrition,
      );

  double get caloriesConsumed => todayNutrition.calories;
  double get caloriesRemaining =>
      (_profile.dailyCalorieGoal - caloriesConsumed).clamp(0, double.infinity);
  double get calorieProgress =>
      (caloriesConsumed / _profile.dailyCalorieGoal).clamp(0.0, 1.0);

  double get bmi => UnitConverter.calculateBmi(
        _profile.weightKg,
        _profile.heightCm,
      );

  String get bmiCategory => UnitConverter.bmiCategory(bmi);

  double? get latestWeightKg => _weightEntries.isEmpty
      ? _profile.weightKg
      : _weightEntries.first.weightKg;

  String get weightUnit => _isMetric ? 'kg' : 'lbs';
  String get heightUnit => _isMetric ? 'cm' : 'in';

  String formatWeight(double kg) => UnitConverter.formatWeight(kg, _isMetric);
  String formatHeight(double cm) => UnitConverter.formatHeight(cm, _isMetric);
  double displayWeight(double kg) => UnitConverter.displayWeight(kg, _isMetric);
  double toKg(double value) => UnitConverter.toKg(value, _isMetric);

  List<FoodEntry> get breakfastEntries => _filterByMeal(MealType.breakfast);
  List<FoodEntry> get lunchEntries => _filterByMeal(MealType.lunch);
  List<FoodEntry> get dinnerEntries => _filterByMeal(MealType.dinner);
  List<FoodEntry> get snackEntries => _filterByMeal(MealType.snack);

  List<FoodEntry> _filterByMeal(MealType type) =>
      _todayEntries.where((e) => e.mealType == type).toList();

  Nutrition mealNutrition(MealType type) => _filterByMeal(type)
      .fold(Nutrition.zero, (t, e) => t + e.nutrition);

  // â”€â”€ Init â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

  Future<void> init() async {
    _setLoading(true);
    final profile = await _prefs.loadProfile();
    if (profile != null) _profile = profile;
    _waterGlasses = await _prefs.getWaterToday();
    _isMetric = (await _prefs.getUnitSystem()) == 'metric';
    _goalWeightKg = await _prefs.getGoalWeight();
    await loadEntriesForDate(_selectedDate);
    await loadWeightEntries();
    _setLoading(false);
  }

  // â”€â”€ Food â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

  Future<void> loadEntriesForDate(DateTime date) async {
    _selectedDate = date;
    _todayEntries = await _db.getEntriesForDate(date);
    notifyListeners();
  }

  Future<void> addFoodEntry(FoodEntry entry) async {
    await _db.insertFoodEntry(entry);
    await loadEntriesForDate(_selectedDate);
  }

  Future<void> removeFoodEntry(String id) async {
    await _db.deleteFoodEntry(id);
    await loadEntriesForDate(_selectedDate);
  }

  Future<List<FoodEntry>> getRecentEntries(int limit) =>
      _db.getRecentEntries(limit);

  Future<List<FoodEntry>> getAllEntries() => _db.getAllEntries();

  // â”€â”€ Weight â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

  Future<void> loadWeightEntries() async {
    _weightEntries = await _db.getWeightEntries();
    notifyListeners();
  }

  Future<void> addWeightEntry(WeightEntry entry) async {
    await _db.insertWeightEntry(entry);
    await loadWeightEntries();
    // Update profile's current weight
    final updated = _profile.copyWith(weightKg: entry.weightKg);
    await updateProfile(updated);
  }

  Future<void> removeWeightEntry(String id) async {
    await _db.deleteWeightEntry(id);
    await loadWeightEntries();
  }

  // â”€â”€ Profile & settings â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

  Future<void> updateProfile(UserProfile profile) async {
    _profile = profile;
    await _prefs.saveProfile(profile);
    notifyListeners();
  }

  Future<void> setUnitSystem(bool isMetric) async {
    _isMetric = isMetric;
    await _prefs.setUnitSystem(isMetric ? 'metric' : 'imperial');
    notifyListeners();
  }

  Future<void> setGoalWeight(double kg) async {
    _goalWeightKg = kg;
    await _prefs.setGoalWeight(kg);
    notifyListeners();
  }

  Future<void> setWater(int glasses) async {
    _waterGlasses = glasses;
    await _prefs.setWaterToday(glasses);
    notifyListeners();
  }

  // â”€â”€ Analytics â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

  Future<Map<DateTime, Nutrition>> getWeeklyData() async {
    final result = <DateTime, Nutrition>{};
    for (int i = 6; i >= 0; i--) {
      final date = DateTime.now().subtract(Duration(days: i));
      final entries = await _db.getEntriesForDate(date);
      result[DateTime(date.year, date.month, date.day)] = entries.fold(
        Nutrition.zero,
        (total, entry) => total + entry.nutrition,
      );
    }
    return result;
  }

  Future<Map<DateTime, Nutrition>> getNutritionData(int days) async {
    final result = <DateTime, Nutrition>{};
    for (int i = days - 1; i >= 0; i--) {
      final date = DateTime.now().subtract(Duration(days: i));
      final entries = await _db.getEntriesForDate(date);
      result[DateTime(date.year, date.month, date.day)] = entries.fold(
        Nutrition.zero,
        (total, entry) => total + entry.nutrition,
      );
    }
    return result;
  }

  void _setLoading(bool val) {
    _isLoading = val;
    notifyListeners();
  }
}

