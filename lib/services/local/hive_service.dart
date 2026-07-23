import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../models/meal_entry.dart';
import '../../models/user_profile.dart';

/// Local offline storage service for caching meals and user settings.
class LocalStorageService {
  static const String _kMealsKey = 'nutrilens_cached_meals';
  static const String _kProfileKey = 'nutrilens_user_profile';
  static const String _kOnboardedKey = 'nutrilens_onboarded_flag';

  /// Save single meal entry to local storage
  Future<void> saveMeal(MealEntry meal) async {
    final meals = await getMeals();
    meals.removeWhere((m) => m.id == meal.id);
    meals.insert(0, meal);
    await _saveMealsList(meals);
  }

  /// Get cached meal entries
  Future<List<MealEntry>> getMeals() async {
    final prefs = await SharedPreferences.getInstance();
    final rawJson = prefs.getString(_kMealsKey);
    if (rawJson == null || rawJson.isEmpty) return [];

    try {
      final List decoded = jsonDecode(rawJson);
      return decoded.map((e) => MealEntry.fromJson(e as Map<String, dynamic>)).toList();
    } catch (_) {
      return [];
    }
  }

  /// Delete meal by ID
  Future<void> deleteMeal(String mealId) async {
    final meals = await getMeals();
    meals.removeWhere((m) => m.id == mealId);
    await _saveMealsList(meals);
  }

  Future<void> _saveMealsList(List<MealEntry> meals) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = meals.map((m) => m.toJson()).toList();
    await prefs.setString(_kMealsKey, jsonEncode(jsonList));
  }

  /// Save User Profile locally
  Future<void> saveProfile(UserProfile profile) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kProfileKey, jsonEncode(profile.toJson()));
  }

  /// Get cached User Profile
  Future<UserProfile?> getProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final rawJson = prefs.getString(_kProfileKey);
    if (rawJson == null || rawJson.isEmpty) return null;

    try {
      return UserProfile.fromJson(jsonDecode(rawJson));
    } catch (_) {
      return null;
    }
  }

  /// Set onboarded flag
  Future<void> setOnboarded(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kOnboardedKey, value);
  }

  /// Check if user finished onboarding
  Future<bool> isOnboarded() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_kOnboardedKey) ?? false;
  }

  static const String _kGuestKey = 'nutrilens_is_guest_flag';

  /// Set guest mode flag
  Future<void> setGuestMode(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kGuestKey, value);
  }

  /// Check if user is in guest mode
  Future<bool> isGuestMode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_kGuestKey) ?? false;
  }
}
