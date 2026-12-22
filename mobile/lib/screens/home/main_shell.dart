import 'package:flutter/material.dart';
import '../../providers/i18n_ext.dart';
import '../history/history_screen.dart';
import '../model_insights/model_insights_screen.dart';
import '../settings/settings_screen.dart';
import 'home_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});
  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _i = 0;
  @override
  Widget build(BuildContext context) {
    final pages = [HomeScreen(onGoTo: (v) => setState(() => _i = v)), const HistoryScreen(), const ModelInsightsScreen(), const SettingsScreen()];
    return Scaffold(
      body: SafeArea(child: IndexedStack(index: _i, children: pages)),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _i,
        onDestinationSelected: (v) => setState(() => _i = v),
        destinations: [
          NavigationDestination(icon: const Icon(Icons.home_outlined), selectedIcon: const Icon(Icons.home_rounded), label: context.tr('nav_home')),
          NavigationDestination(icon: const Icon(Icons.history), selectedIcon: const Icon(Icons.history_rounded), label: context.tr('nav_history')),
          NavigationDestination(icon: const Icon(Icons.insights_outlined), selectedIcon: const Icon(Icons.insights_rounded), label: context.tr('nav_insights')),
          NavigationDestination(icon: const Icon(Icons.settings_outlined), selectedIcon: const Icon(Icons.settings_rounded), label: context.tr('nav_settings')),
        ],
      ),
    );
  }
}
