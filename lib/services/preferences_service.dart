import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_profile.dart';

class PreferencesService {
  static const _profileKey = 'user_profile';
  static const _onboardedKey = 'onboarded';
  static const _waterKey = 'water_today';
  static const _waterDateKey = 'water_date';
  static const _unitSystemKey = 'unit_system'; // 'metric' | 'imperial'
  static const _goalWeightKey = 'goal_weight_kg';
  static const _apiKeyKey = 'gemini_api_key';

  Future<UserProfile?> loadProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final json = prefs.getString(_profileKey);
    if (json == null) return null;
    return UserProfile.fromJson(jsonDecode(json));
  }

  Future<void> saveProfile(UserProfile profile) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_profileKey, jsonEncode(profile.toJson()));
  }

  Future<bool> isOnboarded() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_onboardedKey) ?? false;
  }

  Future<void> setOnboarded() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_onboardedKey, true);
  }

  Future<int> getWaterToday() async {
    final prefs = await SharedPreferences.getInstance();
    final date = prefs.getString(_waterDateKey) ?? '';
    final today = DateTime.now().toIso8601String().substring(0, 10);
    if (date != today) return 0;
    return prefs.getInt(_waterKey) ?? 0;
  }

  Future<void> setWaterToday(int glasses) async {
    final prefs = await SharedPreferences.getInstance();
    final today = DateTime.now().toIso8601String().substring(0, 10);
    await prefs.setString(_waterDateKey, today);
    await prefs.setInt(_waterKey, glasses);
  }

  Future<String> getUnitSystem() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_unitSystemKey) ?? 'metric';
  }

  Future<void> setUnitSystem(String system) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_unitSystemKey, system);
  }

  Future<double?> getGoalWeight() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getDouble(_goalWeightKey);
  }

  Future<void> setGoalWeight(double kg) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_goalWeightKey, kg);
  }

  Future<String?> getApiKey() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_apiKeyKey);
  }

  Future<void> setApiKey(String key) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_apiKeyKey, key.trim());
  }

  Future<void> clearApiKey() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_apiKeyKey);
  }
}

