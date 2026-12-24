import 'package:flutter/material.dart';
import 'package:lifeready_mobile/core/services/api_service.dart';
import 'package:lifeready_mobile/features/bookmarks/folder_detail_page.dart';
import 'package:lifeready_mobile/shared/layouts/base_page.dart';
import 'package:lifeready_mobile/shared/widgets/glass_ui.dart';

class BookmarksPage extends StatefulWidget {
  final ApiService api;
  const BookmarksPage({super.key, required this.api});

  @override
  State<BookmarksPage> createState() => _BookmarksPageState();
}

class _BookmarksPageState extends State<BookmarksPage> {
  List<Map<String, dynamic>> _folders = [];
  Map<String, int> _counts = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadFolders();
  }

  Future<void> _loadFolders() async {
    setState(() => _isLoading = true);
    try {
      final data = await widget.api.getJson('/bookmarks/folders/');
      final list = (data['results'] as List? ?? data as List? ?? [])
          .map<Map<String, dynamic>>(
              (e) => Map<String, dynamic>.from(e as Map))
          .toList();

      final counts = <String, int>{};
      for (final f in list) {
        final id = f['id'] as String;
        try {
          final b = await widget.api.getJson('/bookmarks/?folder=$id');
          final bList = b['results'] as List? ?? b as List? ?? [];
          counts[id] = bList.length;
        } catch (_) {
          counts[id] = 0;
        }
      }

      if (mounted) {
        setState(() {
          _folders = list;
          _counts = counts;
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint("🚨 ERROR LOADING FOLDERS: $e");
      if (mounted) {
        setState(() {
          _folders = [];
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _createFolder() async {
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('پوشه جدید / New Folder'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: 'نام پوشه / Folder name',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('لغو / Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, controller.text.trim()),
            child: const Text('ایجاد / Create'),
          ),
        ],
      ),
    );
    if (name == null || name.isEmpty) return;

    try {
      await widget.api.postJson('/bookmarks/folders/', {'name': name});
      await _loadFolders();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('خطا / Error: $e')),
        );
      }
    }
  }

  Future<void> _deleteFolder(String id) async {
    try {
      await widget.api.deleteJson('/bookmarks/folders/$id/');
      await _loadFolders();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('خطا / Error: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return BasePage(
      title: 'نشان‌شده‌ها / Bookmarks',
      showBackButton: true,
      isLoading: _isLoading,
      body: _folders.isEmpty && !_isLoading
          ? Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.bookmark_border_rounded,
                        size: 56, color: BaseTokens.accent),
                    const SizedBox(height: 12),
                    const Text(
                      'هنوز پوشه‌ای نساخته‌اید / No folders yet',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: BaseTokens.textPrimary),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton.icon(
                      onPressed: _createFolder,
                      icon: const Icon(Icons.create_new_folder_outlined),
                      label: const Text('ایجاد پوشه / Create folder'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: BaseTokens.accent,
                        foregroundColor: BaseTokens.onAccent,
                      ),
                    ),
                  ],
                ),
              ),
            )
          : ListView(
              padding: const EdgeInsets.only(top: 12, bottom: 100),
              children: [
                for (final folder in _folders)
                  _FolderCard(
                    folder: folder,
                    count: _counts[folder['id']] ?? 0,
                    onTap: () async {
                      final changed = await Navigator.of(context).push<bool>(
                        MaterialPageRoute(
                          builder: (_) => FolderDetailPage(
                            api: widget.api,
                            folder: folder,
                          ),
                        ),
                      );
                      if (changed == true) _loadFolders();
                    },
                    onDelete: () => _deleteFolder(folder['id'] as String),
                  ),
                const SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: OutlinedButton.icon(
                    onPressed: _createFolder,
                    icon: const Icon(Icons.create_new_folder_outlined,
                        color: BaseTokens.accent),
                    label: const Text(
                      'پوشه جدید / New folder',
                      style: TextStyle(color: BaseTokens.accent),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: BaseTokens.accent),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

class _FolderCard extends StatelessWidget {
  final Map<String, dynamic> folder;
  final int count;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _FolderCard({
    required this.folder,
    required this.count,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: BaseTokens.accent.withValues(alpha: 0.16),
            ),
            child: const Icon(
              Icons.folder_rounded,
              color: BaseTokens.accent,
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  folder['name'] ?? 'Folder',
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: BaseTokens.textPrimary,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '$count نشان‌شده / bookmarks',
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
            onPressed: onDelete,
          ),
          const Icon(Icons.arrow_forward_ios_rounded,
              size: 14, color: BaseTokens.accent),
        ],
      ),
    );
  }
}