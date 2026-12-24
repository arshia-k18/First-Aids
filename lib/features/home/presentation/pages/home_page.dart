import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:lifeready_mobile/features/bookmarks/bookmarks_page.dart';
import 'package:lifeready_mobile/features/home/presentation/pages/course_library_page.dart';
import 'package:lifeready_mobile/features/home/presentation/pages/scenario_hub_page.dart';
import 'package:lifeready_mobile/features/home/presentation/pages/progress_dashboard_page.dart';
import 'package:lifeready_mobile/features/home/presentation/pages/profile_page.dart';
import 'package:lifeready_mobile/shared/layouts/base_page.dart';
import 'package:lifeready_mobile/shared/widgets/bottom_nav.dart';
import 'package:lifeready_mobile/shared/widgets/glass_ui.dart';
import 'package:lifeready_mobile/core/services/api_service.dart';

class HomePage extends StatefulWidget {
  final ApiService api;
  const HomePage({super.key, required this.api});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _currentIndex = 0;

  static const _titles = [
    'LifeReady',
    'دوره‌ها / Courses',
    'سناریو‌ها / Scenarios',
    'پیشرفت / Progress',
    'پروفایل / Profile',
  ];

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      _HomeDashboard(onNavigate: (i) => setState(() => _currentIndex = i)),
      CourseLibraryPage(api: widget.api),
      ScenarioHubPage(api: widget.api),
      ProgressDashboardPage(api: widget.api),
      ProfilePage(api: widget.api),
    ];

    return BasePage(
      title: _titles[_currentIndex],
      showBackButton: _currentIndex != NavDestination.home.index,
      onBackButtonPressed: _currentIndex != NavDestination.home.index
          ? () => setState(() => _currentIndex = 0)
          : null,
      actions: [
        IconButton(
          icon: const Icon(Icons.bookmark_border_rounded),
          tooltip: 'نشان‌شده‌ها / Bookmarks',
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => BookmarksPage(api: widget.api),
              ),
            );
          },
        ),
      ],
      body: IndexedStack(
  index: _currentIndex,
  children: pages,
),
      bottomNavigationBar: BottomNav(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
      ),
    );
  }
}

class _HomeDashboard extends StatelessWidget {
  final ValueChanged<int> onNavigate;
  const _HomeDashboard({required this.onNavigate});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 24),
          const GlowHeader(
            title: 'LifeReady',
            subtitle:
                'Learn. Decide. Respond.\nیاد بگیری. تصمیم بگیری. پاسخگو باش.',
            icon: Icons.health_and_safety_rounded,
          ),
          const SizedBox(height: 32),
          GlassCard(
            onTap: () => onNavigate(1),
            child: _quickRow(
              icon: Icons.school_rounded,
              title: 'شروع یادگیری / Start Learning',
              subtitle: 'دوره‌های کمک اولیه را انتخاب کنید',
            ),
          ),
          const SizedBox(height: 4),
          GlassCard(
            onTap: () => onNavigate(2),
            child: _quickRow(
              icon: Icons.fitness_center_rounded,
              title: 'سناریوهای اضطراری / Emergency Scenarios',
              subtitle: 'عمل کردن در شرایط خطرناک',
            ),
          ),
          const SizedBox(height: 4),
          GlassCard(
            onTap: () => onNavigate(NavDestination.progress.index),
            child: _quickRow(
              icon: Icons.insights_rounded,
              title: 'پیشرفت و نشان‌ها / Progress & Badges',
              subtitle: 'سطح، امتیاز و نشان‌های خود را ببینید',
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _quickRow({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Row(
      children: [
        CircleAvatar(
          radius: 22,
          backgroundColor: BaseTokens.accent.withValues(alpha: 0.18),
          child: Icon(icon, color: BaseTokens.accent),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: BaseTokens.textPrimary,
                      fontSize: 15)),
              const SizedBox(height: 4),
              Text(subtitle,
                  style: const TextStyle(
                      fontSize: 13, color: Colors.white70)),
            ],
          ),
        ),
        const Icon(Icons.arrow_forward_ios_rounded,
            size: 16, color: BaseTokens.accent),
      ],
    );
  }
}