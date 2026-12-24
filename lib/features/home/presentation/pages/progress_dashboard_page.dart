import 'package:flutter/material.dart';
import 'package:lifeready_mobile/core/services/api_service.dart';
import 'package:lifeready_mobile/shared/layouts/base_page.dart';
import 'package:lifeready_mobile/shared/widgets/glass_ui.dart';

class ProgressDashboardPage extends StatefulWidget {
  final ApiService? api;
  const ProgressDashboardPage({super.key, this.api});

  @override
  State<ProgressDashboardPage> createState() => _ProgressDashboardPageState();
}

class _ProgressDashboardPageState extends State<ProgressDashboardPage> {
  Map<String, dynamic>? _data;
  bool _isLoading = true;
  bool _showSlowHint = false;
  bool _usingFallback = false;
  String? _error;
  late final ApiService _api;

  @override
  void initState() {
    super.initState();
    _api = widget.api ?? ApiService();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _showSlowHint = false;
      _error = null;
    });

    // Show the "server waking up" hint if the request takes > 3s.
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted && _isLoading) {
        setState(() => _showSlowHint = true);
      }
    });

    try {
      final data = await _api
          .getJson('/gamification/me/')
          .timeout(const Duration(seconds: 60));
      if (!mounted) return;
      setState(() {
        _data = data;
        _usingFallback = false;
        _isLoading = false;
        _showSlowHint = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _data = {
          'xp': 0,
          'level': 1,
          'streak_days': 0,
          'completed_lessons': 0,
          'total_lessons': 0,
          'completion_percent': 0,
          'average_score': null,
          'badges': <Map<String, dynamic>>[],
        };
        _usingFallback = true;
        _error = e.toString();
        _isLoading = false;
        _showSlowHint = false;
      });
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

    final xp = _data?['xp'] ?? 0;
    final level = _data?['level'] ?? 1;
    final streak = _data?['streak_days'] ?? 0;
    final completion = _data?['completion_percent'] ?? 0;
    final avgScore = _data?['average_score'];
    final completedLessons = _data?['completed_lessons'] ?? 0;
    final totalLessons = _data?['total_lessons'] ?? 0;
    final badges =
        (_data?['badges'] as List? ?? []).cast<Map<String, dynamic>>();

    return RefreshIndicator(
      onRefresh: _loadData,
      child: ListView(
        padding: const EdgeInsets.only(top: 16, bottom: 100),
        children: [
          const GlowHeader(
            title: 'پیشرفت / Progress',
            subtitle: 'سطح، امتیاز و نشان‌های خود را ببینید',
            icon: Icons.insights_rounded,
          ),
          const SizedBox(height: 16),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                Expanded(
                    child: _StatCard(
                        label: 'XP', value: '$xp', color: Colors.blueAccent)),
                const SizedBox(width: 10),
                Expanded(
                    child: _StatCard(
                        label: 'سطح / Level',
                        value: '$level',
                        color: Colors.greenAccent)),
                const SizedBox(width: 10),
                Expanded(
                    child: _StatCard(
                        label: 'استرک / Streak',
                        value: '$streak روز',
                        color: Colors.orangeAccent)),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Completion bar
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'درصد تکمیل / Completion',
                      style: TextStyle(
                        color: BaseTokens.textPrimary,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      '$completion%',
                      style: const TextStyle(
                        color: BaseTokens.accent,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: (completion / 100).clamp(0.0, 1.0),
                    minHeight: 8,
                    backgroundColor: Colors.black.withValues(alpha: 0.25),
                    color: BaseTokens.accent,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '$completedLessons از $totalLessons درس تکمیل شده',
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Badges
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'نشان‌ها / Badges',
                  style: TextStyle(
                    color: BaseTokens.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 12),
                if (badges.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    child: Center(
                      child: Text(
                        'هنوز نشانی کسب نکرده‌اید / No badges yet',
                        style: TextStyle(color: Colors.white70),
                      ),
                    ),
                  )
                else
                  SizedBox(
                    height: 110,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: badges.length,
                      itemBuilder: (_, i) {
                        final b = badges[i];
                        final earned = b['earned'] as bool? ?? true;
                        return Padding(
                          padding: const EdgeInsets.only(left: 12),
                          child: Column(
                            children: [
                              Container(
                                width: 60,
                                height: 60,
                                decoration: BoxDecoration(
                                  color: Colors.amber
                                      .withValues(alpha: earned ? 0.25 : 0.1),
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: earned ? Colors.amber : Colors.grey,
                                    width: 2,
                                  ),
                                ),
                                child: Icon(
                                  Icons.emoji_events,
                                  size: 32,
                                  color: earned ? Colors.amber : Colors.grey,
                                ),
                              ),
                              const SizedBox(height: 6),
                              SizedBox(
                                width: 76,
                                child: Text(
                                  b['name'] ?? 'Badge',
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: BaseTokens.textPrimary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Summary card
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _summaryRow(
                  icon: Icons.grade_rounded,
                  iconColor: Colors.orangeAccent,
                  label: 'نمره متوسط / Average Score',
                  value:
                      avgScore == null ? '—' : '${avgScore.toStringAsFixed(0)}%',
                ),
                const Divider(color: Colors.white24, height: 20),
                _summaryRow(
                  icon: Icons.trending_up_rounded,
                  iconColor: Colors.redAccent,
                  label: 'موضوع‌های ضعیف / Weak Topics',
                  value: '—',
                ),
              ],
            ),
          ),

          if (_usingFallback && _error != null) ...[
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: _MsgBox(
                text: 'نمایش داده‌های پیش‌فرض (سرور در دسترس نیست)',
                color: Colors.orange,
                icon: Icons.cloud_off,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _summaryRow({
    required IconData icon,
    required Color iconColor,
    required String label,
    required String value,
  }) {
    return Row(
      children: [
        Icon(icon, color: iconColor, size: 20),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
                color: BaseTokens.textPrimary,
                fontWeight: FontWeight.w600),
          ),
        ),
        Text(
          value,
          style: const TextStyle(
              color: BaseTokens.accent, fontWeight: FontWeight.w800),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _StatCard({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 12, color: Colors.white70),
          ),
        ],
      ),
    );
  }
}

class _MsgBox extends StatelessWidget {
  final String text;
  final Color color;
  final IconData icon;
  const _MsgBox({required this.text, required this.color, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text(text, style: TextStyle(color: color, fontSize: 12)),
          ),
        ],
      ),
    );
  }
}