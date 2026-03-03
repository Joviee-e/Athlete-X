import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/theme/app_colors.dart';
import 'core/theme/app_theme.dart';
import 'presentation/providers/live_data_provider.dart';
import 'presentation/screens/activity_motion_screen.dart';
import 'presentation/screens/alerts_sos_screen.dart';
import 'presentation/screens/dashboard_screen.dart';
import 'presentation/screens/health_insights_screen.dart';
import 'presentation/screens/settings_screen.dart';

void main() {
  runApp(const AthleteTrackerApp());
}

class AthleteTrackerApp extends StatelessWidget {
  const AthleteTrackerApp({
    super.key,
    this.initializeLiveData = true,
  });

  final bool initializeLiveData;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => LiveDataProvider(),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Athlete Tracker',
        theme: AppTheme.dark,
        home: RootScaffold(initializeLiveData: initializeLiveData),
      ),
    );
  }
}

class RootScaffold extends StatefulWidget {
  const RootScaffold({
    super.key,
    this.initializeLiveData = true,
  });

  final bool initializeLiveData;

  @override
  State<RootScaffold> createState() => _RootScaffoldState();
}

class _RootScaffoldState extends State<RootScaffold> {
  int _currentIndex = 0;

  final _tabs = const [
    DashboardScreen(),
    ActivityMotionScreen(),
    HealthInsightsScreen(),
    AlertsSosScreen(),
    SettingsScreen(),
  ];

  @override
  void initState() {
    super.initState();
    if (widget.initializeLiveData) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        context.read<LiveDataProvider>().initialize();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _tabs,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        selectedFontSize: 12,
        unselectedFontSize: 12,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard_outlined),
            activeIcon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.show_chart),
            activeIcon: Icon(Icons.timeline),
            label: 'Activity',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.favorite_border),
            activeIcon: Icon(Icons.favorite),
            label: 'Health',
          ),
          BottomNavigationBarItem(
            icon: Stack(
              clipBehavior: Clip.none,
              children: [
                Icon(Icons.notifications_none),
                Positioned(
                  top: -1,
                  right: -1,
                  child: Icon(Icons.circle, size: 9, color: AppColors.neonRed),
                ),
              ],
            ),
            activeIcon: Icon(Icons.warning_amber_rounded),
            label: 'Alerts',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings_outlined),
            activeIcon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}
