import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:device_apps/device_apps.dart';
import 'package:provider/provider.dart';
import 'package:neurofade_mobile/providers/app_state_provider.dart';

class AppsListScreen extends StatefulWidget {
  const AppsListScreen({super.key});

  @override
  State<AppsListScreen> createState() => _AppsListScreenState();
}

class _AppsListScreenState extends State<AppsListScreen> {
  final TextEditingController _searchController = TextEditingController();
  Set<String> _selectedApps = {};
  List<Application> _allApps = [];
  List<Application> _filteredApps = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchInstalledApps();
  }

  Future<void> _fetchInstalledApps() async {
    setState(() => _isLoading = true);

    // Fetch installed apps (including system apps to ensure nothing is missed)
    final allApps = await DeviceApps.getInstalledApplications(
      includeAppIcons: true,
      includeSystemApps: true, 
      onlyAppsWithLaunchIntent: true,
    );

    final provider = Provider.of<AppStateProvider>(context, listen: false);

    // Filter to show mostly user apps, plus common system apps like YouTube
    final apps = allApps.where((app) {
      if (provider.preloadedApps.contains(app.packageName)) return true;
      if (!app.systemApp) return true;
      
      // If it is a system app, only show it if it's something the user might actually block
      final commonTrackedSystemApps = ['com.google.android.youtube', 'com.android.chrome'];
      return commonTrackedSystemApps.contains(app.packageName);
    }).toList();

    // Sort: Preloaded apps first, then alphabetically
    apps.sort((a, b) {
      bool isAPreloaded = provider.preloadedApps.contains(a.packageName);
      bool isBPreloaded = provider.preloadedApps.contains(b.packageName);
      
      if (isAPreloaded && !isBPreloaded) return -1;
      if (!isAPreloaded && isBPreloaded) return 1;
      return a.appName.toLowerCase().compareTo(b.appName.toLowerCase());
    });

    setState(() {
      _allApps = apps;
      _filteredApps = apps;
      _selectedApps = provider.distractedApps.toSet();
      _isLoading = false;
    });
  }

  void _filterApps(String query) {
    setState(() {
      _filteredApps = _allApps
          .where((app) =>
              app.appName.toLowerCase().contains(query.toLowerCase()) ||
              app.packageName.toLowerCase().contains(query.toLowerCase()))
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Select Apps to Block',
          style: GoogleFonts.outfit(fontWeight: FontWeight.bold),
        ),
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                  child: TextField(
                    controller: _searchController,
                    onChanged: _filterApps,
                    decoration: InputDecoration(
                      hintText: 'Search installed apps...',
                      prefixIcon: const Icon(Icons.search, color: Colors.white38),
                      filled: true,
                      fillColor: const Color(0xFF1F1E29),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    itemCount: _filteredApps.length,
                    itemBuilder: (context, index) {
                      final app = _filteredApps[index];
                      final isSelected = _selectedApps.contains(app.packageName);
                      final appIcon = app is ApplicationWithIcon ? app.icon : null;

                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? const Color(0xFF6C63FF).withOpacity(0.1)
                              : const Color(0xFF1F1E29),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: isSelected ? const Color(0xFF6C63FF) : Colors.transparent,
                          ),
                        ),
                        child: ListTile(
                          onTap: () {
                            setState(() {
                              if (isSelected) {
                                _selectedApps.remove(app.packageName);
                              } else {
                                _selectedApps.add(app.packageName);
                              }
                            });
                          },
                          leading: Container(
                            width: 48,
                            height: 48,
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.05),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: appIcon != null
                                ? Image.memory(appIcon)
                                : const Icon(Icons.android, color: Colors.white30),
                          ),
                          title: Text(
                            app.appName,
                            style: GoogleFonts.inter(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          subtitle: Text(
                            app.packageName,
                            style: GoogleFonts.inter(
                              fontSize: 12,
                              color: Colors.white24,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          trailing: Transform.scale(
                            scale: 0.8,
                            child: Switch(
                              value: isSelected,
                              onChanged: (val) {
                                setState(() {
                                  if (val) {
                                    _selectedApps.add(app.packageName);
                                  } else {
                                    _selectedApps.remove(app.packageName);
                                  }
                                });
                              },
                              activeColor: const Color(0xFF6C63FF),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: ElevatedButton(
                    onPressed: () async {
                      final provider = Provider.of<AppStateProvider>(context, listen: false);
                      await provider.setDistractedApps(_selectedApps.toList());
                      if (mounted) Navigator.pop(context);
                    },
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 56),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: Text(
                      'Save Selections (${_selectedApps.length})',
                      style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}


