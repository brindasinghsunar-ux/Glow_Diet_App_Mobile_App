import 'package:flutter/material.dart';

import '../widgets/common.dart';
import 'dashboard/dashboard_screen.dart';
import 'nutrition/nutrition_screen.dart';
import 'workouts/workouts_screen.dart';
import 'progress/progress_screen.dart';
import 'profile/profile_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;
  static const _contentWidth = 960.0;
  final List<Widget?> _screens = [
    const DashboardScreen(),
    null,
    null,
    null,
    null,
  ];

  void _selectTab(int index) {
    setState(() {
      _index = index;
      _screens[index] ??= switch (index) {
        0 => const DashboardScreen(),
        1 => const NutritionScreen(),
        2 => const WorkoutsScreen(),
        3 => const ProgressScreen(),
        4 => const ProfileScreen(),
        _ => throw RangeError.index(index, _screens),
      };
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _contentWidth),
          child: SizedBox.expand(
            child: IndexedStack(
              index: _index,
              children: [
                for (final screen in _screens)
                  screen ?? const SizedBox.shrink(),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Align(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: _contentWidth),
            child: GlowNavBar(
              index: _index,
              onChanged: _selectTab,
            ),
          ),
        ),
      ),
    );
  }
}
