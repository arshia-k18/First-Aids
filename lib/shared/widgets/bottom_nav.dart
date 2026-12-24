// lib/shared/widgets/bottom_nav.dart
import 'package:flutter/material.dart';
import 'package:lifeready_mobile/shared/layouts/base_page.dart';

enum NavDestination { home, courses, scenarios, progress, profile }

extension NavDestinationData on NavDestination {
  IconData get icon {
    switch (this) {
      case NavDestination.home: return Icons.home_rounded;
      case NavDestination.courses: return Icons.school_rounded;
      case NavDestination.scenarios: return Icons.fitness_center_rounded;
      case NavDestination.progress: return Icons.insights_rounded;
      case NavDestination.profile: return Icons.person_rounded;
    }
  }
  String get label {
    switch (this) {
      case NavDestination.home: return 'Home';
      case NavDestination.courses: return 'Courses';
      case NavDestination.scenarios: return 'Scenarios';
      case NavDestination.progress: return 'Progress';
      case NavDestination.profile: return 'Profile';
    }
  }
}

class BottomNav extends StatelessWidget {
  const BottomNav({super.key, required this.currentIndex, required this.onTap});
  final int currentIndex; final ValueChanged<int> onTap;
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(left: 20, right: 20, bottom: 24),
      decoration: BoxDecoration(color: BaseTokens.glassFill, borderRadius: BorderRadius.circular(BaseTokens.radius), border: Border.all(color: BaseTokens.glassBorder)),
      child: ClipRRect(borderRadius: BorderRadius.circular(BaseTokens.radius),
        child: BottomNavigationBar(
          backgroundColor: Colors.transparent, elevation: 0, currentIndex: currentIndex, onTap: onTap,
          type: BottomNavigationBarType.fixed, selectedItemColor: BaseTokens.accent,
          unselectedItemColor: BaseTokens.textPrimary.withValues(alpha: 0.5),
          showSelectedLabels: true, showUnselectedLabels: true,
          selectedLabelStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: BaseTokens.onAccent),
          unselectedLabelStyle: const TextStyle(fontSize: 11, color: BaseTokens.textPrimary),
          items: NavDestination.values.map((d) => BottomNavigationBarItem(
            icon: Icon(d.icon, size: 24),
            activeIcon: Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(color: BaseTokens.accent, borderRadius: BorderRadius.circular(12)),
              child: Icon(d.icon, size: 20, color: BaseTokens.onAccent)),
            label: d.label,
          )).toList(),
        ),
      ),
    );
  }
}
