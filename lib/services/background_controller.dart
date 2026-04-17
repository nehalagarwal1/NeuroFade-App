import 'dart:async';
import 'package:flutter_accessibility_service/flutter_accessibility_service.dart';
import 'package:flutter_accessibility_service/accessibility_event.dart';
import 'package:flutter_accessibility_service/constants.dart';
import 'package:flutter_overlay_window/flutter_overlay_window.dart';
import 'package:neurofade_mobile/providers/app_state_provider.dart';
import 'package:perfect_volume_control/perfect_volume_control.dart';

class BackgroundController {
  static Timer? _appTimer;
  static Timer? _volumeTimer;
  static String? _currentPackage;
  static DateTime? _startTime;

  /// Start listening to accessibility events and overlay messages
  static void startListening(AppStateProvider provider) {
    // Listen to overlay messages
    FlutterOverlayWindow.overlayListener.listen((data) {
      if (data is Map) {
        if (data['action'] == 'start_neurofade') {
          print("Neurofade: Starting resistance...");
          provider.setNeurofadeActive(true);
          _startVolumeFighting();
        } else if (data['action'] == 'update_intensity') {
          provider.updateFadeIntensity(data['intensity']?.toDouble() ?? 0.0);
        }
      }
    });

    FlutterAccessibilityService.accessStream.listen((event) {
      if (event.packageName == null) return;
      print("Accessibility Event: ${event.packageName}");

      // Detect app change
      if (_currentPackage != event.packageName) {
        print("Switching context to: ${event.packageName}");
        _handleAppChange(event.packageName!, provider);
      }

      // Handle Scroll Resistance (Real Slowdown)
      if (provider.isNeurofadeActive && 
          event.packageName == "com.instagram.android" && 
          event.eventType == EventType.typeViewScrolled) {
        _handleScrollResistance(event);
      }
    });
  }

  static void _handleAppChange(String packageName, AppStateProvider provider) {
    _currentPackage = packageName;
    _appTimer?.cancel();
    _startTime = DateTime.now();

    // Check if the app is one of the distracted (tracked) apps
    if (provider.distractedApps.contains(packageName)) {
      print("Tracked app detected! Starting ${provider.interventionLimitMinutes} min timer.");
      // Start a timer for the intervention
      final limitInMinutes = provider.interventionLimitMinutes;
      _appTimer = Timer(Duration(minutes: limitInMinutes), () {
        print("Timer finished! Triggering intervention.");
        triggerIntervention();
      });
    } else {
      print("Non-tracked app. Closing any overlays.");
      provider.setNeurofadeActive(false);
      _appTimer?.cancel();
      _stopVolumeFighting();
      // User switched to a non-tracked app, close any open overlays
      FlutterOverlayWindow.closeOverlay();
    }
  }

  static void triggerIntervention() async {
    print("Attempting to show overlay...");
    bool isActive = await FlutterOverlayWindow.isActive();
    if (!isActive) {
      await FlutterOverlayWindow.showOverlay(
        enableDrag: false,
        flag: OverlayFlag.focusPointer,
        visibility: NotificationVisibility.visibilityPublic,
        height: WindowSize.matchParent,
        width: WindowSize.matchParent,
      );
    }
  }

  /// Perform a counter-scroll to make the app feel "sluggish"
  static void _handleScrollResistance(AccessibilityEvent event) async {
    print("Scroll detected in Instagram. Applying resistance...");
    
    // Artificial delay to make it feel sluggish
    await Future.delayed(const Duration(milliseconds: 100));
    
    // Perform a scroll back action to fight the user's scroll
    FlutterAccessibilityService.performAction(event, NodeAction.actionScrollBackward);
  }

  /// Forcefully lower the volume every second so the user can't hear reels.
  static void _startVolumeFighting() {
    _volumeTimer?.cancel();
    _volumeTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      // Force volume down to completely silence the uninteresting reels
      PerfectVolumeControl.setVolume(0.0);
    });
  }

  static void _stopVolumeFighting() {
    _volumeTimer?.cancel();
  }
}
