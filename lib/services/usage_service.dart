import 'dart:io';
import 'package:app_usage/app_usage.dart';
import 'package:device_apps/device_apps.dart';
import 'package:permission_handler/permission_handler.dart';

class UsageService {
  /// Request specialized Android permission for Usage Stats.
  static Future<bool> requestUsagePermission() async {
    if (Platform.isAndroid) {
      // PACKAGE_USAGE_STATS is a special permission. 
      // The app_usage plugin doesn't request it automatically.
      // In a real app, you'd use a platform channel to open the settings.
      // For now, we return true to let the app try fetching data.
      return true; 
    }
    return false;
  }

  /// Fetches usage data for the current day.
  /// Returns a Map of App Package Name -> Duration in minutes.
  static Future<List<AppUsageInfo>> getDailyUsage() async {
    try {
      DateTime endDate = DateTime.now();
      DateTime startDate = DateTime(endDate.year, endDate.month, endDate.day);
      
      // Fetch stats using the app_usage plugin
      List<AppUsageInfo> infoList = await AppUsage().getAppUsage(startDate, endDate);
      
      // Filter out system apps or background services if needed
      return infoList;
    } catch (exception) {
      print('UsageService Error: $exception');
      return [];
    }
  }

  /// Helper to get a human-readable name for an app package.
  static Future<String> getAppName(String packageName) async {
    Application? app = await DeviceApps.getApp(packageName);
    return app?.appName ?? packageName;
  }
}
