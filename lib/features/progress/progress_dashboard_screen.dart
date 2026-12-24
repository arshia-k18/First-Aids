import 'package:flutter/material.dart';
import 'package:lifeready_mobile/core/services/api_service.dart';

/// Personal dashboard — completion %, scores, weak topics, streaks, badges.
class ProgressDashboardScreen extends StatefulWidget {
  final ApiService api;
  const ProgressDashboardScreen({super.key, required this.api});

  @override
  State<ProgressDashboardScreen> createState() => _ProgressDashboardScreenState();
}

class _ProgressDashboardScreenState extends State<ProgressDashboardScreen> {
  Map<String, dynamic>? _gamification;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final data = await widget.api.getJson('/gamification/me/');
      if (mounted) {
        setState(() { _gamification = data; });
      }
    } catch (e) {
      if (mounted) {
        setState(() { _error = e.toString(); });
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_error != null) {
      return Scaffold(
        body: Center(child: Text('Error: $_error', style: const TextStyle(color: Colors.red))),
      );
    }

    final xp = _gamification?['xp'] ?? 0;
    final level = _gamification?['level'] ?? 1;
    final streak = _gamification?['streak_days'] ?? 0;
    final badges = (_gamification?['badges'] as List? ?? []);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(title: const Text('پنل پیشرفت / Dashboard')),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('کیفیت افزایش / Gamification', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _StatChip(label: 'XP', value: '$xp', color: Colors.blue),
                        _StatChip(label: 'سطح / Level', value: '$level', color: Colors.green),
                        _StatChip(label: 'استریک / Streak', value: '$streak روز', color: Colors.orange),
                        _StatChip(label: 'نشان‌ها / Badges', value: '${badges.length}', color: Colors.purple),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text('نشان‌های دریافتی / Badges Earned', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            SizedBox(
              height: 100,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: badges.length,
                itemBuilder: (_, i) {
                  final b = badges[i] as Map?;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: Column(
                      children: [
                        const Icon(Icons.emoji_events, size: 48, color: Colors.amber),
                        const SizedBox(height: 4),
                        Text(b?['name'] ?? 'Badge', textDirection: TextDirection.rtl, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12)),
                      ],
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 24),
            const Text('توضیحات', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('نمره متوسط / Average Score: --%', style: TextStyle(fontSize: 16)),
                    const SizedBox(height: 8),
                    const Text('درصد تکمیل / Completion: --%', style: TextStyle(fontSize: 16)),
                    const SizedBox(height: 8),
                    const Text('موضوع‌های ضعیف / Weak Topics: --', style: TextStyle(fontSize: 16)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _StatChip({required this.label, required this.value, required this.color});
  
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1), // Using withOpacity for compatibility
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(value, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: color)),
        ),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      ],
    );
  }
}