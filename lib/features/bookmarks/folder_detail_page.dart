import 'package:flutter/material.dart';
import 'package:lifeready_mobile/core/models/lesson.dart';
import 'package:lifeready_mobile/core/services/api_service.dart';
import 'package:lifeready_mobile/features/lesson_player/lesson_player_screen.dart';
import 'package:lifeready_mobile/shared/layouts/base_page.dart';

class FolderDetailPage extends StatefulWidget {
  final ApiService api;
  final Map<String, dynamic> folder;
  const FolderDetailPage({
    super.key,
    required this.api,
    required this.folder,
  });

  @override
  State<FolderDetailPage> createState() => _FolderDetailPageState();
}

class _FolderDetailPageState extends State<FolderDetailPage> {
  List<Map<String, dynamic>> _bookmarks = [];
  bool _isLoading = true;
  bool _changed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _isLoading = true);
    try {
      final data = await widget.api
          .getJson('/bookmarks/?folder=${widget.folder['id']}');
      final list = (data['results'] as List? ?? data as List? ?? [])
          .map<Map<String, dynamic>>(
              (e) => Map<String, dynamic>.from(e as Map))
          .toList();
      if (mounted) {
        setState(() {
          _bookmarks = list;
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint("🚨 ERROR LOADING BOOKMARKS: $e");
      if (mounted) {
        setState(() {
          _bookmarks = [];
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _delete(String bookmarkId) async {
    try {
      await widget.api.deleteJson('/bookmarks/$bookmarkId/');
      _changed = true;
      await _load();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('خطا / Error: $e')),
        );
      }
    }
  }

  Future<void> _openBookmark(Map<String, dynamic> b) async {
    final lessonId = b['lesson_id'] as String?;
    final stepIndex = b['step_index'] is int
        ? b['step_index'] as int
        : int.tryParse('${b['step_index']}');

    if (lessonId == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('lesson not found')),
        );
      }
      return;
    }

    try {
      final data = await widget.api.getJson('/lessons/$lessonId/');
      final fullLesson = Lesson.fromJson(data);

      if (!mounted) return;
      final changed = await Navigator.of(context).push<bool>(
        MaterialPageRoute(
          builder: (_) => LessonPlayerScreen(
            lesson: fullLesson,
            api: widget.api,
            startStepIndex: stepIndex,
          ),
        ),
      );
      if (changed == true) {
        _changed = true;
        await _load();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('خطا در باز کردن درس / Error: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return BasePage(
      title: widget.folder['name'] ?? 'Folder',
      showBackButton: true,
      onBackButtonPressed: () => Navigator.of(context).pop(_changed),
      isLoading: _isLoading,
      body: _bookmarks.isEmpty && !_isLoading
          ? const Center(
              child: Text(
                'این پوشه خالی است / This folder is empty',
                style: TextStyle(color: BaseTokens.textPrimary),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.only(top: 12, bottom: 100),
              itemCount: _bookmarks.length,
              itemBuilder: (_, i) {
                final b = _bookmarks[i];
                return _BookmarkCard(
                  bookmark: b,
                  onDelete: () => _delete(b['id'] as String),
                  onTap: () => _openBookmark(b),
                );
              },
            ),
    );
  }
}

class _BookmarkCard extends StatelessWidget {
  final Map<String, dynamic> bookmark;
  final VoidCallback onDelete;
  final VoidCallback onTap;

  const _BookmarkCard({
    required this.bookmark,
    required this.onDelete,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final title = bookmark['lesson_title'] ?? 'Lesson';
    final idx = bookmark['step_index'] ?? '?';
    final type = bookmark['step_type'] ?? '';
    final content = bookmark['step_content'];
    final bodyText = (content is Map && content['body'] is String)
        ? content['body'] as String
        : '';
    final mediaUrl = bookmark['step_media_url'] as String? ?? '';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Material(
        color: const Color(0xFFF3FBF7),
        borderRadius: BorderRadius.circular(16),
        elevation: 2,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '$title — #$idx',
                        style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF10211A),
                            fontSize: 14),
                      ),
                      if (bodyText.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text(
                            bodyText,
                            maxLines: 4,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                color: Color(0xFF43564C), fontSize: 12.5, height: 1.5),
                          ),
                        ),
                      if (type == 'image' && mediaUrl.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 10),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: Image.network(
                              mediaUrl.startsWith('/media')
                                   ? '${ApiService.mediaBaseUrl}$mediaUrl'
                                  : mediaUrl,
                              height: 90,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) =>
                                  const SizedBox.shrink(),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                  onPressed: onDelete,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}