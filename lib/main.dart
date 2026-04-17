import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:neurofade_mobile/providers/app_state_provider.dart';
import 'package:neurofade_mobile/theme/app_theme.dart';
import 'package:neurofade_mobile/services/background_controller.dart';
import 'package:neurofade_mobile/screens/overlay/intervention_overlay.dart';

// Screens
import 'package:neurofade_mobile/screens/auth/login_screen.dart';
import 'package:neurofade_mobile/screens/onboarding/onboarding_screen.dart';
import 'package:neurofade_mobile/screens/onboarding/permission_guide_screen.dart';
import 'package:neurofade_mobile/screens/dashboard/home_screen.dart';
import 'package:neurofade_mobile/screens/dashboard/insights_screen.dart';
import 'package:neurofade_mobile/screens/controls/apps_list_screen.dart';
import 'package:neurofade_mobile/screens/controls/limits_config_screen.dart';
import 'package:neurofade_mobile/screens/controls/focus_mode_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  final appState = AppStateProvider();
  await appState.init();
  
  // Start listening to app changes in the background
  BackgroundController.startListening(appState);

  runApp(
    ChangeNotifierProvider.value(
      value: appState,
      child: const NeurofadeApp(),
    ),
  );
}

// Separate entry point for the Overlay Window
@pragma("vm:entry-point")
void overlayMain() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: InterventionOverlay(),
    ),
  );
}

class NeurofadeApp extends StatelessWidget {
  const NeurofadeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Neurofade',
      theme: AppTheme.darkTheme,
      initialRoute: '/login',
      routes: {
        '/login': (context) => const LoginScreen(),
        '/onboarding': (context) => const OnboardingScreen(),
        '/permission_guide': (context) => const PermissionGuideScreen(),
        '/home': (context) => const HomeScreen(),
        '/apps_selection': (context) => const AppsListScreen(),
        '/limits_config': (context) => const LimitsConfigScreen(),
        '/insights': (context) => const InsightsScreen(),
        '/focus_mode': (context) => const FocusModeScreen(),
      },
    );
  }
}
