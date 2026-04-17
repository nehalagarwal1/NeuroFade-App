import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:neurofade_mobile/providers/app_state_provider.dart';

class LimitsConfigScreen extends StatelessWidget {
  const LimitsConfigScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppStateProvider>(context);
    final List<int> options = [15, 30, 45, 60];

    return Scaffold(
      appBar: AppBar(
        title: Text('Intervention Limits', style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Set Your Focus Threshold',
              style: GoogleFonts.outfit(fontSize: 28, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Text(
              'How long should you be able to use a social app before Neurofade steps in?',
              style: GoogleFonts.inter(fontSize: 14, color: Colors.white60),
            ),
            const SizedBox(height: 48),
            
            Expanded(
              child: ListView.builder(
                itemCount: options.length,
                itemBuilder: (context, index) {
                  final minutes = options[index];
                  final isSelected = provider.interventionLimitMinutes == minutes;
                  
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 16.0),
                    child: InkWell(
                      onTap: () => provider.updateInterventionLimit(minutes),
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: isSelected ? const Color(0xFF6C63FF).withOpacity(0.1) : const Color(0xFF1F1E29),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: isSelected ? const Color(0xFF6C63FF) : Colors.white12,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              isSelected ? Icons.check_circle : Icons.circle_outlined,
                              color: isSelected ? const Color(0xFF6C63FF) : Colors.white24,
                            ),
                            const SizedBox(width: 20),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '$minutes Minutes',
                                  style: GoogleFonts.inter(
                                    fontSize: 18,
                                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                  ),
                                ),
                                if (isSelected)
                                  Text(
                                    'Active Limit',
                                    style: GoogleFonts.inter(fontSize: 12, color: const Color(0xFF6C63FF)),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 56),
                backgroundColor: const Color(0xFF6C63FF),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              child: const Text('Save and Back'),
            ),
          ],
        ),
      ),
    );
  }
}
