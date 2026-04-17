import 'package:flutter/material.dart';
import 'package:neurofade_mobile/services/storage_service.dart';
import 'package:neurofade_mobile/services/usage_service.dart';
import 'package:neurofade_mobile/services/background_controller.dart';
import 'package:app_usage/app_usage.dart';

class AppStateProvider extends ChangeNotifier {
  String _userName = 'Sunil';
  double _dailyGoal = 4.0;
  int _interventionLimitMinutes = 1; // Default for testing: 1 minute
  List<String> _distractedApps = [];
  List<AppUsageInfo> _usageData = [];
  bool _isLoading = true;

  // Neurofade state
  bool _isNeurofadeActive = false;
  double _fadeIntensity = 0.0;

  String get userName => _userName;
  double get dailyGoal => _dailyGoal;
  int get interventionLimitMinutes => _interventionLimitMinutes;
  List<String> get distractedApps => _distractedApps;
  List<AppUsageInfo> get usageData => _usageData;
  bool get isLoading => _isLoading;
  bool get isNeurofadeActive => _isNeurofadeActive;
  double get fadeIntensity => _fadeIntensity;

  // Preloaded common distracting apps
  final List<String> preloadedApps = [
    'com.instagram.android',
    'com.google.android.youtube',
    'com.snapchat.android',
    'com.zhiliaoapp.musically', // TikTok
    'com.facebook.katana',
    'com.twitter.android',
    'com.reddit.frontpage',
  ];

  /// Calculate total screen time in hours for ONLY the distracted apps.
  double get restrictedUsageHours {
    int totalMinutes = 0;
    for (var info in _usageData) {
      if (_distractedApps.contains(info.packageName)) {
        totalMinutes += info.usage.inMinutes;
      }
    }
    return totalMinutes / 60.0;
  }

  /// Initialize state from local storage and Android OS.
  Future<void> init() async {
    _isLoading = true;
    notifyListeners();

    _dailyGoal = await StorageService.getDailyGoal();
    _distractedApps = await StorageService.getDistractedApps();
    
    // Fetch user settings
    final prefs = await StorageService.prefs;
    _interventionLimitMinutes = prefs.getInt('intervention_limit_mins') ?? 1; // Default to 1 min
    _userName = prefs.getString('user_name') ?? 'Sunil';
    
    // Fetch real usage from Android
    _usageData = await UsageService.getDailyUsage();

    _isLoading = false;
    notifyListeners();
  }

  /// Update the daily goal and persist it.
  Future<void> updateDailyGoal(double hours) async {
    _dailyGoal = hours;
    await StorageService.saveDailyGoal(hours);
    notifyListeners();
  }

  /// Update intervention limit (e.g., 15, 30, 60 mins)
  Future<void> updateInterventionLimit(int minutes) async {
    _interventionLimitMinutes = minutes;
    final prefs = await StorageService.prefs;
    await prefs.setInt('intervention_limit_mins', minutes);
    notifyListeners();
  }

  /// Save the list of distracting apps.
  Future<void> setDistractedApps(List<String> packages) async {
    _distractedApps = packages;
    await StorageService.saveDistractedApps(packages);
    notifyListeners();
  }

  /// Trigger the intervention manually for testing
  static Future<void> triggerManualIntervention() async {
    BackgroundController.triggerIntervention();
  }

  /// Update the intensity of the gray screen (0.0 to 1.0)
  void updateFadeIntensity(double intensity) {
    _fadeIntensity = intensity.clamp(0.0, 1.0);
    notifyListeners();
  }

  /// Activate or deactivate the Neurofade state
  void setNeurofadeActive(bool active) {
    _isNeurofadeActive = active;
    if (!active) _fadeIntensity = 0.0;
    notifyListeners();
  }
}
