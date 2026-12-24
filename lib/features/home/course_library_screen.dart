import 'package:flutter/material.dart';
import 'package:lifeready_mobile/core/services/api_service.dart';

class CourseLibraryScreen extends StatefulWidget {
  final ApiService api;
  const CourseLibraryScreen({super.key, required this.api});

  @override
  State<CourseLibraryScreen> createState() => _CourseLibraryScreenState();
}

class _CourseLibraryScreenState extends State<CourseLibraryScreen> {
  List<Map<String, dynamic>> _courses = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadCourses();
  }

  Future<void> _loadCourses() async {
    setState(() => _isLoading = true);
    try {
      final data = await widget.api.getJson('/courses/').timeout(
        const Duration(seconds: 5),
      );
      final raw = data['results'] as List? ?? [];
      if (mounted) {
        setState(() {
          _courses = raw
              .map((e) => Map<String, dynamic>.from(e as Map))
              .toList();
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint("🚨 ERROR LOADING COURSES: $e");
      if (mounted) {
        setState(() {
          _courses = [];
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(title: const Text('دوره‌ها / Courses')),
        body: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : RefreshIndicator(
                onRefresh: _loadCourses,
                child: _courses.isEmpty
                    ? ListView(
                        children: const [
                          SizedBox(height: 100),
                          Center(
                            child: Text('هیچ دوره‌ای یافت نشد / No courses found'),
                          ),
                        ],
                      )
                    : ListView.builder(
                        itemCount: _courses.length,
                        itemBuilder: (_, i) {
                          final c = _courses[i];
                          final partsCount = c['parts_count'] ?? 0;
                          final estMinutes = c['estimated_minutes'] ?? 0;

                          return Card(
                            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            child: ListTile(
                              leading: const Icon(Icons.school, color: Colors.blue),
                              title: Text(
                                c['title'] ?? 'Course',
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                              subtitle: Text('$partsCount بخش / $estMinutes دقیقه'),
                              trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
                              onTap: () => Navigator.pushNamed(
                                context,
                                '/course-detail',
                                arguments: c,
                              ),
                            ),
                          );
                        },
                      ),
              ),
      ),
    );
  }
}