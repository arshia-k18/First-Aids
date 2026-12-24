import 'package:flutter/material.dart';
import 'package:lifeready_mobile/core/services/api_service.dart';
import 'package:lifeready_mobile/shared/layouts/base_page.dart';
import 'package:lifeready_mobile/shared/widgets/glass_ui.dart';

class CourseLibraryPage extends StatefulWidget {
  final ApiService? api;
  const CourseLibraryPage({super.key, this.api});

  @override
  State<CourseLibraryPage> createState() => _CourseLibraryPageState();
}

class _CourseLibraryPageState extends State<CourseLibraryPage> {
  List<Map<String, dynamic>> _courses = [];
  bool _isLoading = true;
  bool _showSlowHint = false;
  late final ApiService _api;

  @override
  void initState() {
    super.initState();
    _api = widget.api ?? ApiService();
    _loadCourses();
  }

  Future<void> _loadCourses() async {
    setState(() {
      _isLoading = true;
      _showSlowHint = false;
    });

    // Show the "server waking up" hint if the request takes > 3s.
    // Guarded by `mounted` and `_isLoading` so it never fires after completion
    // or after disposal.
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted && _isLoading) {
        setState(() => _showSlowHint = true);
      }
    });

    try {
      final data = await _api
          .getJson('/courses/')
          .timeout(const Duration(seconds: 60));
      final raw = data['results'] as List? ?? [];
      if (mounted) {
        setState(() {
          _courses = raw
              .map<Map<String, dynamic>>(
                  (e) => Map<String, dynamic>.from(e as Map))
              .toList();
          _isLoading = false;
          _showSlowHint = false;
        });
      }
    } catch (e) {
      debugPrint("🚨 ERROR LOADING COURSES: $e");
      if (mounted) {
        setState(() {
          _courses = [];
          _isLoading = false;
          _showSlowHint = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(color: BaseTokens.accent),
            if (_showSlowHint)
              const Padding(
                padding: EdgeInsets.only(top: 16),
                child: Text(
                  'Server is waking up, please wait...\n'
                  'سرور در حال بیدار شدن است، لطفاً صبر کنید...',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadCourses,
      child: ListView(
        padding: const EdgeInsets.only(top: 16, bottom: 100),
        children: [
          const GlowHeader(
            title: 'دوره‌ها / Courses',
            subtitle: 'دوره‌های کمک اولیه را انتخاب کنید',
            icon: Icons.menu_book_rounded,
          ),
          const SizedBox(height: 16),
          if (_courses.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 60),
              child: Center(
                child: Text(
                  'هیچ دوره‌ای یافت نشد / No courses found',
                  style: TextStyle(color: BaseTokens.textPrimary),
                ),
              ),
            )
          else
            ..._courses.map((c) {
              final estMinutes = c['estimated_minutes'] ?? 0;
              return GlassCard(
                onTap: () => Navigator.of(context).pushNamed(
                  '/lesson-list',
                  arguments: {'course': c, 'part': null},
                ),
                child: Row(
                  children: [
                    const CircleAvatar(
                      radius: 22,
                      backgroundColor: Color(0x2E5CFFC8),
                      child: Icon(Icons.school_rounded, color: BaseTokens.accent),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(c['title'] ?? 'Course',
                              style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: BaseTokens.textPrimary,
                                  fontSize: 15)),
                          const SizedBox(height: 4),
                          Text('$estMinutes دقیقه',
                              style: const TextStyle(
                                  color: Colors.white70, fontSize: 12)),
                        ],
                      ),
                    ),
                    const Icon(Icons.arrow_forward_ios_rounded,
                        size: 16, color: BaseTokens.accent),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }
}