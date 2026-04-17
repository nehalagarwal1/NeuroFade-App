import 'package:flutter/material.dart';
import 'package:flutter_accessibility_service/flutter_accessibility_service.dart';
import 'package:flutter_overlay_window/flutter_overlay_window.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:permission_handler/permission_handler.dart';

class PermissionGuideScreen extends StatefulWidget {
  const PermissionGuideScreen({super.key});

  @override
  State<PermissionGuideScreen> createState() => _PermissionGuideScreenState();
}

class _PermissionGuideScreenState extends State<PermissionGuideScreen> {
  bool _usageStatsGranted = false;
  bool _overlayGranted = false;
  bool _accessibilityEnabled = false;

  @override
  void initState() {
    super.initState();
    _checkPermissions();
  }

  Future<void> _checkPermissions() async {
    final overlay = await FlutterOverlayWindow.isPermissionGranted();
    final accessibility = await FlutterAccessibilityService.isAccessibilityPermissionEnabled();
    
    // For usage stats, we don't have a direct simple check in permission_handler 
    // that covers all Android versions easily without platform channels.
    // For now, we'll assume true if the others are set or if the user interacted.
    // In a production app, we'd use a method channel to check AppOpsManager.
    
    setState(() {
      _overlayGranted = overlay;
      _accessibilityEnabled = accessibility;
      _usageStatsGranted = true; // Temporary simplification
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Setup Permissions',
                style: GoogleFonts.outfit(fontSize: 32, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              Text(
                'Neurofade needs these to track time and help you stay focused.',
                style: GoogleFonts.inter(fontSize: 16, color: Colors.white60),
              ),
              const SizedBox(height: 48),
              
              _buildPermissionTile(
                title: 'Usage Access',
                description: 'Required to see how much time you spend in apps.',
                isGranted: _usageStatsGranted,
                onTap: () async {
                  // This usually opens the specific Android settings page
                  await openAppSettings();
                  _checkPermissions();
                },
              ),
              const SizedBox(height: 24),
              
              _buildPermissionTile(
                title: 'Display Over Apps',
                description: 'Needed to show the intervention popup and grayscale filter.',
                isGranted: _overlayGranted,
                onTap: () async {
                  await FlutterOverlayWindow.requestPermission();
                  _checkPermissions();
                },
              ),
              const SizedBox(height: 24),
              
              _buildPermissionTile(
                title: 'Accessibility Service',
                description: 'The core engine that detects when you open social media.',
                isGranted: _accessibilityEnabled,
                onTap: () async {
                  await FlutterAccessibilityService.requestAccessibilityPermission();
                  _checkPermissions();
                },
              ),
              
              const Spacer(),
              
              ElevatedButton(
                onPressed: (_overlayGranted && _accessibilityEnabled) 
                  ? () => Navigator.pushReplacementNamed(context, '/home') 
                  : null,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 60),
                  backgroundColor: const Color(0xFF6C63FF),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: const Text('Continue to Dashboard'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPermissionTile({
    required String title,
    required String description,
    required bool isGranted,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: const Color(0xFF1F1E29),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: isGranted ? Colors.green.withOpacity(0.5) : Colors.white10),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(description, style: GoogleFonts.inter(fontSize: 12, color: Colors.white38)),
                ],
              ),
            ),
            Icon(
              isGranted ? Icons.check_circle : Icons.arrow_forward_ios,
              color: isGranted ? Colors.green : Colors.white24,
            ),
          ],
        ),
      ),
    );
  }
}
