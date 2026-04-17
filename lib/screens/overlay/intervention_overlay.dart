import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_overlay_window/flutter_overlay_window.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:ui';


class InterventionOverlay extends StatefulWidget {
  const InterventionOverlay({super.key});

  @override
  State<InterventionOverlay> createState() => _InterventionOverlayState();
}

class _InterventionOverlayState extends State<InterventionOverlay> {
  bool _showGrayscale = false;
  double _fadeIntensity = 0.0;
  Timer? _fadeTimer;
  Timer? _lagTimer;
  bool _isLagSpike = false;

  @override
  void dispose() {
    _fadeTimer?.cancel();
    _lagTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Stack(
        children: [
          // Grayscale Filter Layer
          if (_showGrayscale)
            IgnorePointer(
              ignoring: true,
              child: ColorFiltered(
                colorFilter: ColorFilter.matrix([
                  0.2126 + 0.7874 * (1 - _fadeIntensity), 0.7152 - 0.7152 * (1 - _fadeIntensity), 0.0722 - 0.0722 * (1 - _fadeIntensity), 0, 0,
                  0.2126 - 0.2126 * (1 - _fadeIntensity), 0.7152 + 0.2848 * (1 - _fadeIntensity), 0.0722 - 0.0722 * (1 - _fadeIntensity), 0, 0,
                  0.2126 - 0.2126 * (1 - _fadeIntensity), 0.7152 - 0.7152 * (1 - _fadeIntensity), 0.0722 + 0.9278 * (1 - _fadeIntensity), 0, 0,
                  0, 0, 0, 1, 0,
                ]),
                child: Container(
                  width: double.infinity,
                  height: double.infinity,
                  color: Colors.transparent,
                ),
              ),
            ),

          // Extra tint to make it darker over time
          if (_showGrayscale)
            IgnorePointer(
              ignoring: true,
              child: Container(
                  width: double.infinity,
                  height: double.infinity,
                  // We simulate grayscale by washing out the contrast with a heavy grey tint
                  color: Colors.grey.shade500.withOpacity(_fadeIntensity * 0.95), 
              ),
            ),

          // Thick Blur Filter Layers (Starts gradually)
          if (_showGrayscale)
            IgnorePointer(
              ignoring: true,
              child: BackdropFilter(
                filter: ImageFilter.blur(
                  sigmaX: 5.0 * _fadeIntensity, 
                  sigmaY: 5.0 * _fadeIntensity
                ),
                child: Container(
                  color: Colors.black.withOpacity(0.0),
                ),
              ),
            ),

          // Random Lag Spikes (Eats touches invisible layer)
          if (_showGrayscale && _isLagSpike)
            Container(
              width: double.infinity,
              height: double.infinity,
              color: Colors.transparent, // Completely invisible but blocks touches
            ),

          // Intervention Popup
          if (!_showGrayscale)
            Center(
              child: Container(
                width: 320,
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  color: const Color(0xFF1F1E29),
                  borderRadius: BorderRadius.circular(32),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.5),
                      blurRadius: 40,
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.warning_amber_rounded, size: 48, color: Colors.orange),
                    const SizedBox(height: 24),
                    Text(
                      'Limit Reached',
                      style: GoogleFonts.outfit(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      "You've used this app for your allowed 30 minutes. Do you want to continue?",
                      textAlign: TextAlign.center,
                      style: GoogleFonts.inter(fontSize: 14, color: Colors.white70),
                    ),
                    const SizedBox(height: 32),
                    ElevatedButton(
                      onPressed: () async {
                        setState(() {
                          _showGrayscale = true;
                          _fadeIntensity = 0.05; // Start with a slight fade
                        });

                        // Notify main app to start scroll resistance
                        await FlutterOverlayWindow.shareData({"action": "start_neurofade"});

                        // Increase intensity over time
                        _fadeTimer = Timer.periodic(const Duration(seconds: 15), (timer) {
                          if (mounted && _fadeIntensity < 1.0) {
                            setState(() {
                              _fadeIntensity += 0.05;
                            });
                            // Sync with main app
                            FlutterOverlayWindow.shareData({
                              "action": "update_intensity",
                              "intensity": _fadeIntensity,
                            });
                          } else if (_fadeIntensity >= 1.0) {
                            timer.cancel();
                          }
                        });

                        // Start random lag spikes
                        _lagTimer = Timer.periodic(const Duration(seconds: 3), (timer) {
                          if (mounted && _showGrayscale) {
                            setState(() {
                              _isLagSpike = true; // Block touches
                            });
                            
                            // Restore after 1 second (creates a frustrating pause)
                            Future.delayed(const Duration(milliseconds: 1000), () {
                              if (mounted) {
                                setState(() {
                                  _isLagSpike = false; // Allow touches again
                                });
                              }
                            });
                          }
                        });

                        // Make overlay pass-through so user can use the app underneath
                        await FlutterOverlayWindow.updateFlag(OverlayFlag.clickThrough);
                      },
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(double.infinity, 56),
                        backgroundColor: const Color(0xFF6C63FF),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      child: const Text('Continue (With Grayscale)'),
                    ),
                    const SizedBox(height: 12),
                    TextButton(
                      onPressed: () {
                        FlutterOverlayWindow.closeOverlay();
                      },
                      child: const Text('Exit App', style: TextStyle(color: Colors.white38)),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
