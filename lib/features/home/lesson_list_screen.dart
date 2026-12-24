import 'package:flutter/material.dart';
import 'package:lifeready_mobile/core/services/api_service.dart';
import 'package:lifeready_mobile/core/models/lesson.dart';
import 'package:lifeready_mobile/features/lesson_player/lesson_player_screen.dart';
import 'package:lifeready_mobile/shared/layouts/base_page.dart';
import 'package:lifeready_mobile/shared/widgets/glass_ui.dart';

class LessonListScreen extends StatefulWidget {
  final Map<String, dynamic> args;
  final ApiService api;
  const LessonListScreen({super.key, required this.args, required this.api});

  @override
  State<LessonListScreen> createState() => _LessonListScreenState();
}

class _LessonListScreenState extends State<LessonListScreen> {
  List<dynamic> _lessons = [];
  bool _isLoading = true;
  bool _showSlowHint = false;

  @override
  void initState() {
    super.initState();
    _loadLessons();
  }

  Future<void> _loadLessons() async {
    final course = widget.args['course'] as Map<String, dynamic>;
    setState(() {
      _isLoading = true;
      _showSlowHint = false;
    });

    // Show the "server waking up" hint if the request takes > 3s.
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted && _isLoading) {
        setState(() => _showSlowHint = true);
      }
    });

    try {
      final data = await widget.api
          .getJson('/courses/${course['id']}/lessons/')
          .timeout(const Duration(seconds: 60));
      final results = data['results'] as List? ?? data as List? ?? [];

      if (mounted) {
        setState(() {
          _lessons = results;
          _isLoading = false;
          _showSlowHint = false;
        });
      }
    } catch (e) {
      debugPrint("🚨 ERROR LOADING LESSONS: $e");
      if (mounted) {
        setState(() {
          _lessons = [];
          _isLoading = false;
          _showSlowHint = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final course = widget.args['course'] as Map<String, dynamic>;

    return BasePage(
      title: 'درس‌های ${course['title'] ?? ''}',
      showBackButton: true,
      isLoading: _isLoading,
      body: Stack(
        children: [
          _lessons.isEmpty && !_isLoading
              ? const Center(
                  child: Text(
                    'هیچ درسی یافت نشد / No lessons found',
                    style: TextStyle(color: BaseTokens.textPrimary),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.only(top: 12, bottom: 100),
                  itemCount: _lessons.length,
                  itemBuilder: (_, i) {
                    final l = _lessons[i];
                    final isLocked = l['is_locked'] as bool? ?? true;
                    final progressState =
                        l['progress_state'] as String? ?? 'locked';
                    final locked = isLocked || progressState == 'locked';

                    IconData leadingIcon;
                    if (locked) {
                      leadingIcon = Icons.lock_rounded;
                    } else if (progressState == 'completed') {
                      leadingIcon = Icons.check_circle_rounded;
                    } else {
                      leadingIcon = Icons.play_circle_fill_rounded;
                    }

                    return GlassCard(
                      onTap: locked
                          ? null
                          : () async {
                              try {
                                final fullData = await widget.api
                                    .getJson('/lessons/${l['id']}/');
                                final fullLesson = Lesson.fromJson(fullData);

                                if (mounted) {
                                  await Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => LessonPlayerScreen(
                                        lesson: fullLesson,
                                        api: widget.api,
                                      ),
                                    ),
                                  );
                                  _loadLessons();
                                }
                              } catch (e) {
                                debugPrint(
                                    "Error loading lesson details: $e");
                                if (mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                        content: Text('خطا در بارگذاری درس')),
                                  );
                                }
                              }
                            },
                      child: Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: locked
                                  ? Colors.white.withValues(alpha: 0.08)
                                  : BaseTokens.accent.withValues(alpha: 0.16),
                            ),
                            child: Icon(
                              leadingIcon,
                              color: locked
                                  ? Colors.white38
                                  : BaseTokens.accent,
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l['title'] ?? 'No Title',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: locked
                                        ? Colors.white54
                                        : BaseTokens.textPrimary,
                                    fontSize: 14,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${l['estimated_minutes'] ?? 0} دقیقه / ${l['micro_step_count'] ?? 0} مرحله',
                                  style: TextStyle(
                                    color: locked
                                        ? Colors.white38
                                        : Colors.white70,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (!locked)
                            const Icon(Icons.arrow_forward_ios_rounded,
                                size: 14, color: BaseTokens.accent),
                        ],
                      ),
                    );
                  },
                ),

          // Slow-load hint overlay — only shown while loading and > 3s elapsed.
          // `IgnorePointer` so it never blocks taps on the list beneath it.
          if (_isLoading && _showSlowHint)
            const Positioned(
              left: 0,
              right: 0,
              bottom: 24,
              child: IgnorePointer(
                child: Center(
                  child: Text(
                    'Server is waking up, please wait...\n'
                    'سرور در حال بیدار شدن است، لطفاً صبر کنید...',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}