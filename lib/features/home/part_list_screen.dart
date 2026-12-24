import 'package:flutter/material.dart';
import 'package:lifeready_mobile/core/services/api_service.dart';
import 'package:lifeready_mobile/shared/layouts/base_page.dart';

class PartListScreen extends StatefulWidget {
  final Map<String, dynamic> course;
  final ApiService api;
  const PartListScreen({super.key, required this.course, required this.api});

  @override
  State<PartListScreen> createState() => _PartListScreenState();
}

class _PartListScreenState extends State<PartListScreen> {
  List<Map<String, dynamic>> _parts = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadParts();
  }

  Future<void> _loadParts() async {
    setState(() => _isLoading = true);
    try {
      final data = await widget.api
          .getJson('/courses/${widget.course['id']}/parts/')
          .timeout(const Duration(seconds: 60));
      final raw = data['results'] as List? ?? data as List? ?? [];
      if (mounted) {
        setState(() {
          _parts = raw
              .map<Map<String, dynamic>>((e) => Map<String, dynamic>.from(e as Map))
              .toList();
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint("🚨 ERROR LOADING PARTS: $e");
      if (mounted) {
        setState(() {
          _parts = [];
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return BasePage(
      title: 'بخش‌های ${widget.course['title'] ?? ''}',
      showBackButton: true,
      isLoading: _isLoading,
      body: _parts.isEmpty && !_isLoading
          ? const Center(
              child: Text(
                'هیچ بخشی یافت نشد / No parts found',
                style: TextStyle(color: BaseTokens.textPrimary),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.only(top: 12, bottom: 32),
              itemCount: _parts.length,
              itemBuilder: (_, i) {
                final p = _parts[i];
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Material(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    elevation: 2,
                    child: ListTile(
                      contentPadding:
                          const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      leading: CircleAvatar(
                        backgroundColor: Colors.blue.shade50,
                        child: Text(
                          '${p['number'] ?? i + 1}',
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, color: Colors.blue),
                        ),
                      ),
                      title: Text(
                        p['title'] ?? 'Part',
                        style: const TextStyle(
                            fontWeight: FontWeight.w700, color: Colors.black87),
                      ),
                      subtitle: Text(
                        '${p['lessons_count'] ?? 0} درس / lesson',
                        style: const TextStyle(color: Colors.black54),
                      ),
                      trailing: const Icon(
                        Icons.arrow_forward_ios_rounded,
                        size: 16,
                        color: Colors.black54,
                      ),
                      onTap: () => Navigator.pushNamed(
                        context,
                        '/lesson-list',
                        arguments: {'course': widget.course, 'part': p},
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}