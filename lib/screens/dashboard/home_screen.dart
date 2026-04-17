import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:neurofade_mobile/providers/app_state_provider.dart';
import 'package:app_usage/app_usage.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _isEmergencyActive = false;
  int _emergencySecondsRemaining = 900; // 15 minutes
  Timer? _emergencyTimer;

  void _startEmergencyUnlock() {
    setState(() {
      _isEmergencyActive = true;
      _emergencySecondsRemaining = 900;
    });
    
    _emergencyTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_emergencySecondsRemaining > 0) {
        setState(() => _emergencySecondsRemaining--);
      } else {
        _stopEmergencyUnlock();
      }
    });
  }

  void _stopEmergencyUnlock() {
    _emergencyTimer?.cancel();
    setState(() => _isEmergencyActive = false);
  }

  String _formatTime(int seconds) {
    int m = seconds ~/ 60;
    int s = seconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  @override
  void dispose() {
    _emergencyTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = Provider.of<AppStateProvider>(context);
    final remainingHours = state.dailyGoal - state.restrictedUsageHours;
    final totalGoal = state.dailyGoal;
    
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              const SizedBox(height: 32),
              _buildRemainingTimeCard(remainingHours, totalGoal),
              const SizedBox(height: 32),
              _buildStatsRow(),
              const SizedBox(height: 32),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'TOP DISTRACTIONS',
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.5,
                      color: Colors.white38,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () => Navigator.pushNamed(context, '/apps_selection'),
                    icon: const Icon(Icons.add_circle_outline, size: 16, color: Color(0xFF6C63FF)),
                    label: Text(
                      'Select Apps',
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF6C63FF),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (state.distractedApps.isEmpty)
                _buildEmptyAppsState()
              else
                ...state.usageData
                    .where((info) => state.distractedApps.contains(info.packageName))
                    .map((info) => _buildAppItem({
                          'name': info.packageName.split('.').last.toUpperCase(),
                          'usage': '${info.usage.inMinutes}m',
                          'icon': Icons.apps,
                          'isBlocked': !state.isLoading && state.restrictedUsageHours >= state.dailyGoal,
                        })),
              const SizedBox(height: 32),
              _buildEmergencyButton(),
              const SizedBox(height: 16),
              _buildTestOverlayButton(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text('Hello, Sunil', style: GoogleFonts.outfit(fontSize: 24, fontWeight: FontWeight.bold)),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.green.withOpacity(0.2)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: const BoxDecoration(
                          color: Colors.greenAccent,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'LIVE TRACKING',
                        style: GoogleFonts.inter(
                          fontSize: 8,
                          fontWeight: FontWeight.bold,
                          color: Colors.greenAccent,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            Text('You are doing great today!', style: GoogleFonts.inter(color: Colors.white60)),
          ],
        ),
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white10,
                borderRadius: BorderRadius.circular(12),
              ),
              child: InkWell(
                onTap: () => Navigator.pushNamed(context, '/limits_config'),
                child: const Icon(Icons.settings_outlined, size: 20, color: Colors.white70),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white10,
                borderRadius: BorderRadius.circular(12),
              ),
              child: InkWell(
                onTap: () => Navigator.pushNamed(context, '/insights'),
                child: const Icon(Icons.person_outline),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildRemainingTimeCard(double remainingHours, double totalGoal) {
    double progress = totalGoal > 0 ? (remainingHours / totalGoal).clamp(0.0, 1.0) : 0.0;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFF6C63FF).withOpacity(0.8),
            const Color(0xFF6C63FF).withOpacity(0.4),
          ],
        ),
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF6C63FF).withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                height: 160,
                width: 160,
                child: CircularProgressIndicator(
                  value: progress,
                  strokeWidth: 12,
                  backgroundColor: Colors.white12,
                  color: Colors.white,
                  strokeCap: StrokeCap.round,
                ),
              ),
              Column(
                children: [
                  Text(
                    '${remainingHours.clamp(0.0, totalGoal).toStringAsFixed(1)}h',
                    style: GoogleFonts.outfit(
                      fontSize: 40,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'REMAINING',
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      letterSpacing: 2,
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 24),
          Text(
            'Goal: ${totalGoal.toInt()} hours per day',
            style: GoogleFonts.inter(fontSize: 14, color: Colors.white70),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyAppsState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: const Color(0xFF1F1E29),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          const Icon(Icons.check_circle_outline, size: 48, color: Colors.white12),
          const SizedBox(height: 16),
          const Text(
            'Zero usage on restricted apps!\nYou\'re doing amazing today.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white30),
          ),
          const SizedBox(height: 16),
          TextButton(
            onPressed: () => Navigator.pushNamed(context, '/apps_selection'),
            child: const Text('Add Apps to Track'),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsRow() {
    return Row(
      children: [
        Expanded(
          child: _buildStatItem('Streak', '5 Days', Icons.local_fire_department, Colors.orange),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildStatItem('Focus', '88%', Icons.psychology, Colors.blueAccent),
        ),
      ],
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1F1E29),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Icon(icon, color: color),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: GoogleFonts.inter(fontSize: 12, color: Colors.white38)),
              Text(value, style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.bold)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAppItem(Map<String, dynamic> app) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1F1E29),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.05),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(app['icon'] as IconData, size: 24, color: Colors.white70),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(app['name'], style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w600)),
                Text('Usage: ${app['usage']}', style: GoogleFonts.inter(fontSize: 12, color: Colors.white30)),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: (app['isBlocked'] as bool) ? Colors.red.withOpacity(0.1) : Colors.green.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              (app['isBlocked'] as bool) ? 'BLOCKED' : 'TRACKING',
              style: GoogleFonts.inter(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: (app['isBlocked'] as bool) ? Colors.redAccent : Colors.greenAccent,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmergencyButton() {
    if (_isEmergencyActive) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.orange.withOpacity(0.5)),
          borderRadius: BorderRadius.circular(24),
          color: Colors.orange.withOpacity(0.05),
        ),
        child: Column(
          children: [
            const Text(
              'EMERGENCY UNLOCK ACTIVE',
              style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold, letterSpacing: 1),
            ),
            const SizedBox(height: 8),
            Text(
              _formatTime(_emergencySecondsRemaining),
              style: GoogleFonts.outfit(fontSize: 32, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            TextButton(
              onPressed: _stopEmergencyUnlock,
              child: const Text('Cancel Early', style: TextStyle(color: Colors.white54)),
            ),
          ],
        ),
      );
    }

    return InkWell(
      onTap: () {
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            backgroundColor: const Color(0xFF1F1E29),
            title: const Text('Emergency Break?'),
            content: const Text('This will unlock all apps for 15 minutes. It will pause your progress but won\'t break your streak... yet.'),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(ctx);
                  _startEmergencyUnlock();
                },
                style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
                child: const Text('Unlock for 15m'),
              ),
            ],
          ),
        );
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.white10),
          borderRadius: BorderRadius.circular(24),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.bolt, color: Colors.orange),
            const SizedBox(width: 12),
            Text(
              'EMERGENCY BREAK',
              style: GoogleFonts.inter(fontWeight: FontWeight.bold, letterSpacing: 1, color: Colors.orange),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTestOverlayButton() {
    return InkWell(
      onTap: () {
        AppStateProvider.triggerManualIntervention();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Triggering intervention overlay...'),
            duration: Duration(seconds: 2),
          ),
        );
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
          color: const Color(0xFF6C63FF).withOpacity(0.1),
          border: Border.all(color: const Color(0xFF6C63FF).withOpacity(0.3)),
          borderRadius: BorderRadius.circular(24),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.bug_report_outlined, color: Color(0xFF6C63FF)),
            const SizedBox(width: 12),
            Text(
              'TEST INTERVENTION',
              style: GoogleFonts.inter(
                fontWeight: FontWeight.bold,
                letterSpacing: 1,
                color: const Color(0xFF6C63FF),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
