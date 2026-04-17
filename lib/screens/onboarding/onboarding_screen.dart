import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:provider/provider.dart';
import 'package:neurofade_mobile/providers/app_state_provider.dart';
import 'package:neurofade_mobile/services/storage_service.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  double _dailyGoalMultiplier = 2.0; // Simulated slider value for hours

  final List<String> _distractions = [
    'Instagram', 'YouTube', 'TikTok', 'Snapchat', 'Facebook', 'X / Twitter', 'Reddit', 'Netflix'
  ];
  final Set<String> _selectedDistractions = {};

  final List<String> _reasons = [
    'Better Focus', 'Improve Sleep', 'More Productivity', 'Reduce Anxiety', 'Spend time with Family'
  ];
  final Set<String> _selectedReasons = {};

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Row(
                children: List.generate(
                  3,
                  (index) => Expanded(
                    child: Container(
                      height: 4,
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      decoration: BoxDecoration(
                        color: index <= _currentPage ? const Color(0xFF6C63FF) : Colors.white12,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                onPageChanged: (page) {
                  setState(() => _currentPage = page);
                },
                children: [
                  _buildQuestionStep(
                    title: 'Why do you want to reduce screen time?',
                    subtitle: 'Choose all that apply',
                    options: _reasons,
                    selectedSet: _selectedReasons,
                  ),
                  _buildQuestionStep(
                    title: 'Which apps distract you the most?',
                    subtitle: 'These will be prioritized for limits',
                    options: _distractions,
                    selectedSet: _selectedDistractions,
                  ),
                  _buildGoalStep(),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: ElevatedButton(
                onPressed: () async {
                  if (_currentPage < 2) {
                    _pageController.nextPage(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeInOut,
                    );
                  } else {
                    // Save to Provider and STORAGE
                    final provider = Provider.of<AppStateProvider>(context, listen: false);
                    await provider.updateDailyGoal(_dailyGoalMultiplier);
                    await provider.setDistractedApps(_selectedDistractions.toList());
                    await StorageService.setOnboardingComplete();
                    
                    if (mounted) {
                      Navigator.pushReplacementNamed(context, '/permission_guide');
                    }
                  }
                },
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 56),
                ),
                child: Text(_currentPage == 2 ? 'Finish Setup' : 'Next'),
              ),
            ),
          ],
        ),
      ),
    );
  }


  Widget _buildQuestionStep({
    required String title,
    required String subtitle,
    required List<String> options,
    required Set<String> selectedSet,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 16),
          Text(title, style: GoogleFonts.outfit(fontSize: 28, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text(subtitle, style: GoogleFonts.inter(color: Colors.white60)),
          const SizedBox(height: 24),
          Expanded(
            child: ListView.builder(
              itemCount: options.length,
              itemBuilder: (context, index) {
                final option = options[index];
                final isSelected = selectedSet.contains(option);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12.0),
                  child: InkWell(
                    onTap: () {
                      setState(() {
                        if (isSelected) {
                          selectedSet.remove(option);
                        } else {
                          selectedSet.add(option);
                        }
                      });
                    },
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                      decoration: BoxDecoration(
                        color: isSelected ? const Color(0xFF6C63FF).withOpacity(0.1) : Colors.white.withOpacity(0.05),
                        border: Border.all(
                          color: isSelected ? const Color(0xFF6C63FF) : Colors.white12,
                        ),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            isSelected ? Icons.check_circle : Icons.circle_outlined,
                            color: isSelected ? const Color(0xFF6C63FF) : Colors.white24,
                          ),
                          const SizedBox(width: 16),
                          Text(option, style: GoogleFonts.inter(fontSize: 16, fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal)),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGoalStep() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 16),
          Text('Your daily screen time goal?', style: GoogleFonts.outfit(fontSize: 28, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text('We will help you stay under this limit.', style: GoogleFonts.inter(color: Colors.white60)),
          const Spacer(),
          Center(
            child: Column(
              children: [
                Text(
                  '${_dailyGoalMultiplier.toStringAsFixed(1)}',
                  style: GoogleFonts.outfit(fontSize: 80, fontWeight: FontWeight.bold, color: const Color(0xFF6C63FF)),
                ),
                Text('HOURS / DAY', style: GoogleFonts.inter(letterSpacing: 2, color: Colors.white38)),
              ],
            ),
          ),
          const Spacer(),
          Slider(
            value: _dailyGoalMultiplier,
            min: 0.5,
            max: 8.0,
            divisions: 15,
            activeColor: const Color(0xFF6C63FF),
            label: '${_dailyGoalMultiplier.toStringAsFixed(1)} hrs',
            onChanged: (val) => setState(() => _dailyGoalMultiplier = val),
          ),
          const Spacer(),
        ],
      ),
    );
  }
}
