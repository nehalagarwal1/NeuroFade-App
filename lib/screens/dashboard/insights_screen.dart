import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:provider/provider.dart';
import 'package:neurofade_mobile/providers/app_state_provider.dart';

class InsightsScreen extends StatefulWidget {
  const InsightsScreen({super.key});

  @override
  State<InsightsScreen> createState() => _InsightsScreenState();
}

class _InsightsScreenState extends State<InsightsScreen> {
  @override
  Widget build(BuildContext context) {
    final state = Provider.of<AppStateProvider>(context);
    
    // Sort actual usage data for the breakdown
    final trackedUsage = state.usageData
        .where((info) => state.distractedApps.contains(info.packageName))
        .toList();
    trackedUsage.sort((a, b) => b.usage.inMinutes.compareTo(a.usage.inMinutes));

    return Scaffold(
      appBar: AppBar(
        title: Text('Insights', style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: state.isLoading 
        ? const Center(child: CircularProgressIndicator())
        : SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildStatCards(state),
                const SizedBox(height: 32),
                _buildWeeklyChart(), // Keep mock for now since we only have daily real usage
                const SizedBox(height: 32),
                _buildFactsSection(),
                const SizedBox(height: 32),
                _buildAppBreakdown(trackedUsage),
              ],
            ),
          ),
    );
  }

  Widget _buildStatCards(AppStateProvider state) {
    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            'Tracked Use', 
            '${state.restrictedUsageHours.toStringAsFixed(1)} hrs', 
            Icons.analytics, 
            const Color(0xFF6C63FF),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildStatCard(
            'App Limit', 
            '${state.interventionLimitMinutes}m', 
            Icons.timer_outlined, 
            Colors.orange,
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1F1E29),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 12),
          Text(value, style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.bold)),
          Text(label, style: GoogleFonts.inter(fontSize: 12, color: Colors.white38)),
        ],
      ),
    );
  }

  Widget _buildWeeklyChart() {
    // Mock Weekly Data
    final List<double> weeklyData = [3.2, 4.5, 2.8, 5.1, 3.9, 1.5, 2.2];
    final List<String> days = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFF1F1E29),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('PAST WEEK (MOCK)', style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1.5, color: Colors.white38)),
          const SizedBox(height: 24),
          AspectRatio(
            aspectRatio: 2.0,
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY: 6,
                barTouchData: BarTouchData(enabled: false),
                titlesData: FlTitlesData(
                  show: true,
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        return Padding(
                          padding: const EdgeInsets.only(top: 8.0),
                          child: Text(days[value.toInt()], style: const TextStyle(color: Colors.white38, fontSize: 10)),
                        );
                      },
                    ),
                  ),
                  leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                ),
                gridData: const FlGridData(show: false),
                borderData: FlBorderData(show: false),
                barGroups: List.generate(weeklyData.length, (i) {
                  return BarChartGroupData(
                    x: i,
                    barRods: [
                      BarChartRodData(
                        toY: weeklyData[i],
                        color: const Color(0xFF6C63FF),
                        width: 12,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ],
                  );
                }),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFactsSection() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.purple.withOpacity(0.1), Colors.blue.withOpacity(0.1)],
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white10),
      ),
      child: Row(
        children: [
          const Icon(Icons.lightbulb_outline, color: Colors.yellow, size: 28),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              'Your focus is up by 12% compared to last week. Keep it going!',
              style: GoogleFonts.inter(fontSize: 13, color: Colors.white70),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppBreakdown(List<dynamic> trackedUsage) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('REAL-TIME BREAKDOWN', style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1.5, color: Colors.white38)),
        const SizedBox(height: 16),
        if (trackedUsage.isEmpty)
          const Text('No tracked apps used today yet.', style: TextStyle(color: Colors.white24))
        else
          ...trackedUsage.map((info) => Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF1F1E29),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                const Icon(Icons.apps, size: 20, color: Colors.white24),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    info.packageName.split('.').last.toUpperCase(), 
                    style: GoogleFonts.inter(fontWeight: FontWeight.w600),
                  ),
                ),
                Text(
                  '${info.usage.inMinutes}m', 
                  style: GoogleFonts.inter(color: const Color(0xFF6C63FF), fontWeight: FontWeight.bold),
                ),
              ],
            ),
          )),
      ],
    );
  }
}
