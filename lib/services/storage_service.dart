import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static const String _keyDailyGoal = 'daily_goal_hours';
  static const String _keyDistractedApps = 'distracted_apps';
  static const String _keyStreak = 'current_streak';
  static const String _keyHasCompletedOnboarding = 'has_onboarding';

  /// Save daily screen time goal in hours.
  static Future<void> saveDailyGoal(double hours) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_keyDailyGoal, hours);
  }

  /// Get saved daily goal (default 4.0 if not set).
  static Future<double> getDailyGoal() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getDouble(_keyDailyGoal) ?? 4.0;
  }

  /// Save list of app packages user wants to limit.
  static Future<void> saveDistractedApps(List<String> packages) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_keyDistractedApps, packages);
  }

  /// Get list of distracted apps.
  static Future<List<String>> getDistractedApps() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_keyDistractedApps) ?? [];
  }

  /// Mark onboarding as complete.
  static Future<void> setOnboardingComplete() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyHasCompletedOnboarding, true);
  }

  /// Check if onboarding is complete.
  static Future<bool> hasCompletedOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyHasCompletedOnboarding) ?? false;
  }

  /// Get SharedPreferences instance.
  static Future<SharedPreferences> get prefs => SharedPreferences.getInstance();
}
