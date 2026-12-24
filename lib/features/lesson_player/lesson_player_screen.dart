import 'package:flutter/material.dart';
import 'package:lifeready_mobile/core/models/lesson.dart';
import 'package:lifeready_mobile/core/services/api_service.dart';
import 'package:lifeready_mobile/shared/layouts/base_page.dart';
import 'package:lifeready_mobile/shared/widgets/notebook_paper.dart';

class LessonPlayerScreen extends StatefulWidget {
  final Lesson lesson;
  final ApiService api;
  final int? startStepIndex;
  const LessonPlayerScreen({
    super.key,
    required this.lesson,
    required this.api,
    this.startStepIndex,
  });

  @override
  State<LessonPlayerScreen> createState() => _LessonPlayerScreenState();
}

class _LessonPlayerScreenState extends State<LessonPlayerScreen> {
  Lesson? _fullLesson;
  int _currentStepIndex = 0;
  bool _isLoading = true;
  String? _error;
  bool _savingBookmark = false;
  final Set<String> _bookmarkedStepIds = {};

  bool _sessionProgressed = false;
  int _quizCooldownSeconds = 0;
  bool _quizStatusLoading = false;

  bool _lessonLoaded = false;

  final TextEditingController _stepNumberController = TextEditingController();
  final FocusNode _stepNumberFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    _loadFullLesson();
  }

  @override
  void dispose() {
    _stepNumberController.dispose();
    _stepNumberFocus.dispose();
    super.dispose();
  }

  String _formatCooldown(int seconds) {
    final h = seconds ~/ 3600;
    final m = (seconds % 3600) ~/ 60;
    if (h > 0) return '$hس $mد';
    return '$mد';
  }

  void _syncStepNumberField(int index) {
    final total = _fullLesson?.microSteps.length ?? 0;
    if (total == 0) {
      _stepNumberController.text = '';
      return;
    }
    final display = (index + 1).clamp(1, total).toString();
    _stepNumberController.text = display;
  }

  Future<void> _loadFullLesson({bool force = false}) async {
    if (_lessonLoaded && !force) return;
    _lessonLoaded = true;

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final lessonId = widget.lesson.id;

      // Fetch everything in parallel to avoid 4–5 sequential round-trips
      // on Render's free tier.
      final results = await Future.wait([
        widget.api
            .getJson('/lessons/$lessonId/')
            .timeout(const Duration(seconds: 60)),
        widget.api
            .getJson('/lessons/$lessonId/progress/')
            .timeout(const Duration(seconds: 60))
            .catchError((_) => <String, dynamic>{}),
        widget.api
            .getJson('/bookmarks/')
            .timeout(const Duration(seconds: 60))
            .catchError((_) => <String, dynamic>{}),
        widget.api
            .getJson('/lessons/$lessonId/quiz/status/')
            .timeout(const Duration(seconds: 60))
            .catchError((_) => <String, dynamic>{}),
      ]);

      final lessonData = results[0] as Map<String, dynamic>;
      final progData = results[1] as Map<String, dynamic>;
      final bookmarksData = results[2] as Map<String, dynamic>;
      final quizData = results[3] as Map<String, dynamic>;

      _fullLesson = Lesson.fromJson(lessonData);

      String progressState = 'available';
      int savedIndex = 0;
      if (progData.isNotEmpty) {
        savedIndex = progData['micro_step_index'] as int? ?? 0;
        progressState = progData['state'] as String? ?? 'available';
      }

      if (_fullLesson!.microSteps.isEmpty) {
        _currentStepIndex = 0;
        _sessionProgressed = false;
      } else {
        final lastIndex = _fullLesson!.microSteps.length - 1;

        if (progressState == 'completed') {
          savedIndex = 0;
        } else if (savedIndex < 0) {
          savedIndex = 0;
        } else if (savedIndex > lastIndex) {
          savedIndex = lastIndex;
        }

        _currentStepIndex = savedIndex;
        _sessionProgressed =
            progressState != 'completed' && savedIndex == lastIndex;
      }

      final wantedStep = widget.startStepIndex;
      if (wantedStep != null && _fullLesson!.microSteps.isNotEmpty) {
        final idx = _fullLesson!.microSteps.indexWhere(
          (s) => s.index == wantedStep,
        );
        if (idx >= 0) {
          _currentStepIndex = idx;
          final lastIndex = _fullLesson!.microSteps.length - 1;
          _sessionProgressed = idx == lastIndex;
        }
      }

      _bookmarkedStepIds.clear();
      if (bookmarksData.isNotEmpty) {
        final list = bookmarksData['results'] as List? ??
            bookmarksData as List? ??
            [];
        for (final item in list) {
          if (item is Map && item['step'] != null) {
            _bookmarkedStepIds.add(item['step'].toString());
          }
        }
      }

      if (quizData.isNotEmpty) {
        _quizCooldownSeconds = quizData['available'] == true
            ? 0
            : (quizData['retry_after_seconds'] as int? ?? 0);
      } else {
        _quizCooldownSeconds = 0;
      }

      _syncStepNumberField(_currentStepIndex);

      if (mounted) setState(() => _isLoading = false);
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = 'Failed to load content.';
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _refreshQuizStatus() async {
    if (_fullLesson == null) return;
    setState(() => _quizStatusLoading = true);
    try {
      final data = await widget.api
          .getJson('/lessons/${widget.lesson.id}/quiz/status/')
          .timeout(const Duration(seconds: 60));
      _quizCooldownSeconds = data['available'] == true
          ? 0
          : (data['retry_after_seconds'] as int? ?? 0);
    } catch (_) {
      _quizCooldownSeconds = 0;
    } finally {
      if (mounted) setState(() => _quizStatusLoading = false);
    }
  }

  Future<void> _saveProgress({
    required int microStepIndex,
    required String state,
  }) async {
    setState(() => _currentStepIndex = microStepIndex);
    _syncStepNumberField(microStepIndex);
    try {
      await widget.api.putJson(
        '/lessons/${widget.lesson.id}/progress/',
        {'micro_step_index': microStepIndex, 'state': state},
      ).timeout(const Duration(seconds: 60));
    } catch (_) {}
  }

  void _goToStepNumber(String raw) {
    final total = _fullLesson?.microSteps.length ?? 0;
    if (total == 0) return;
    final parsed = int.tryParse(raw.trim());
    if (parsed == null) {
      _syncStepNumberField(_currentStepIndex);
      return;
    }
    final target = parsed.clamp(1, total) - 1;
    if (target == _currentStepIndex) {
      _syncStepNumberField(_currentStepIndex);
      return;
    }
    _saveProgress(microStepIndex: target, state: 'in_progress');
    if (target == total - 1) {
      setState(() => _sessionProgressed = true);
    }
    _syncStepNumberField(target);
    _stepNumberFocus.unfocus();
  }

  Future<void> _bookmarkCurrentStep() async {
    if (_savingBookmark) return;
    final currentLesson = _fullLesson;
    if (currentLesson == null || currentLesson.microSteps.isEmpty) return;
    final step = currentLesson.microSteps[
        _currentStepIndex.clamp(0, currentLesson.microSteps.length - 1)];

    if (_bookmarkedStepIds.contains(step.id)) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('قبلاً ذخیره شده / Already bookmarked')),
        );
      }
      return;
    }

    List<Map<String, dynamic>> folders = [];
    try {
      final f = await widget.api.getJson('/bookmarks/folders/');
      folders = (f['results'] as List? ?? f as List? ?? [])
          .map<Map<String, dynamic>>(
              (e) => Map<String, dynamic>.from(e as Map))
          .toList();
    } catch (_) {}

    String? folderId;
    if (folders.isEmpty) {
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
                child: const Text('لغو / Cancel')),
            TextButton(
                onPressed: () => Navigator.pop(ctx, controller.text.trim()),
                child: const Text('ایجاد / Create')),
          ],
        ),
      );
      if (name == null || name.isEmpty) return;
      try {
        final created =
            await widget.api.postJson('/bookmarks/folders/', {'name': name});
        folderId = created['id'] as String?;
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('خطا / Error: $e')),
          );
        }
        return;
      }
    } else {
      folderId = await showDialog<String>(
        context: context,
        builder: (ctx) => SimpleDialog(
          title: const Text('انتخاب پوشه / Choose folder'),
          children: [
            for (final f in folders)
              SimpleDialogOption(
                onPressed: () => Navigator.pop(ctx, f['id'] as String),
                child: Text(f['name'] ?? 'Folder'),
              ),
          ],
        ),
      );
    }
    if (folderId == null) return;

    setState(() => _savingBookmark = true);
    try {
      await widget.api.postJson('/bookmarks/', {
        'step': step.id,
        'folder': folderId,
      });
      _bookmarkedStepIds.add(step.id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('ذخیره شد / Bookmarked')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('خطا / Error: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _savingBookmark = false);
    }
  }

  Widget _buildStepContentPaper(MicroStep step) {
    switch (step.stepType) {
      case 'text':
      case 'voice':
        return SingleChildScrollView(
          padding: EdgeInsets.zero,
          child: Text(
            step.content['body'] as String? ?? '',
            textDirection: TextDirection.rtl,
            style: const TextStyle(
              fontSize: 16,
              height: 1.85,
              color: Color(0xFF10211A),
            ),
          ),
        );
      case 'image':
        String imageUrl = step.mediaUrl ?? '';
        if (imageUrl.startsWith('/media')) {
          imageUrl = '${ApiService.mediaBaseUrl}$imageUrl';
        }
        return SingleChildScrollView(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              Text(
                step.content['body'] as String? ?? '',
                textDirection: TextDirection.rtl,
                style: const TextStyle(
                  fontSize: 16,
                  height: 1.75,
                  color: Color(0xFF10211A),
                ),
              ),
              const SizedBox(height: 16),
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  imageUrl,
                  errorBuilder: (context, error, stackTrace) => Container(
                    height: 200,
                    width: double.infinity,
                    color: Colors.grey.shade200,
                    child: const Center(
                      child: Text(
                        'Image could not be loaded',
                        style: TextStyle(color: Colors.grey),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      default:
        return const Center(child: Text('Unsupported media type'));
    }
  }

  Future<void> _nextStep() async {
    if (_fullLesson == null || _fullLesson!.microSteps.isEmpty) return;
    final lastIndex = _fullLesson!.microSteps.length - 1;

    if (_currentStepIndex < lastIndex) {
      final next = _currentStepIndex + 1;
      _saveProgress(microStepIndex: next, state: 'in_progress');
      if (next == lastIndex) {
        setState(() => _sessionProgressed = true);
      }
      return;
    }

    if (!_sessionProgressed) return;

    if (_quizCooldownSeconds > 0) {
      await _refreshQuizStatus();
      if (_quizCooldownSeconds > 0) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                  'آزمون هنوز در دسترس نیست / Available in ${_formatCooldown(_quizCooldownSeconds)}'),
            ),
          );
        }
        return;
      }
    }

    if (_fullLesson!.checkpointQuiz.isNotEmpty) {
      _showQuiz();
    } else {
      _completeLessonWithoutQuiz();
    }
  }

  void _previousStep() {
    if (_currentStepIndex > 0) {
      _saveProgress(microStepIndex: _currentStepIndex - 1, state: 'in_progress');
    }
  }

  void _showQuiz() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => QuizDialog(lesson: _fullLesson!, api: widget.api),
    ).then((_) {
      _lessonLoaded = false;
      _loadFullLesson(force: true);
    });
  }

  Future<void> _completeLessonWithoutQuiz() async {
    try {
      await widget.api.postJson(
        '/lessons/${widget.lesson.id}/quiz/attempt/',
        {'answers': {}},
      ).timeout(const Duration(seconds: 60));
    } catch (_) {}

    if (!mounted) return;
    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        title: const Text('درس تکمیل شد / Lesson Complete'),
        content: const Text('درس بعدی باز شد / Next lesson unlocked'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('باشه / OK'),
          ),
        ],
      ),
    );
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    if (_error != null) {
      return BasePage(
        title: widget.lesson.title,
        showBackButton: true,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('Error: $_error',
                  style: const TextStyle(color: Colors.redAccent)),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  _lessonLoaded = false;
                  _loadFullLesson(force: true);
                },
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    if (_isLoading || _fullLesson == null) {
      return BasePage(
        title: widget.lesson.title,
        showBackButton: true,
        isLoading: true,
        body: const SizedBox.shrink(),
      );
    }

    if (_fullLesson!.microSteps.isEmpty) {
      return BasePage(
        title: widget.lesson.title,
        showBackButton: true,
        body: const Center(
          child: Text(
            'No content available.',
            style: TextStyle(color: BaseTokens.textPrimary),
          ),
        ),
      );
    }

    final int safeIndex =
        _currentStepIndex.clamp(0, _fullLesson!.microSteps.length - 1);
    final currentStep = _fullLesson!.microSteps[safeIndex];
    final isLastStep = safeIndex == _fullLesson!.microSteps.length - 1;
    final isBookmarked = _bookmarkedStepIds.contains(currentStep.id);
    final waitingCooldown = isLastStep && _quizCooldownSeconds > 0;

    return BasePage(
      title: _fullLesson!.title,
      showBackButton: true,
      actions: [
        IconButton(
          icon: Icon(
            isBookmarked
                ? Icons.bookmark_rounded
                : Icons.bookmark_add_outlined,
            color: BaseTokens.accent,
          ),
          tooltip: 'ذخیره در نشان‌شده‌ها / Bookmark',
          onPressed: _savingBookmark ? null : _bookmarkCurrentStep,
        ),
      ],
      body: Column(
        children: [
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: (safeIndex + 1) / _fullLesson!.microSteps.length,
              minHeight: 6,
              backgroundColor: Colors.white.withValues(alpha: 0.12),
              color: BaseTokens.accent,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${safeIndex + 1} / ${_fullLesson!.microSteps.length}',
                  style: const TextStyle(
                      color: BaseTokens.textPrimary,
                      fontWeight: FontWeight.w600),
                ),
                Text(
                  '${_fullLesson!.estimatedMinutes} دقیقه',
                  style: const TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),
          Expanded(
            child: NotebookPaper(
              rtl: true,
              padding: const EdgeInsets.fromLTRB(20, 20, 60, 20),
              lineSpacing: 30,
              child: _buildStepContentPaper(currentStep),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: safeIndex > 0 ? _previousStep : null,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: BaseTokens.textPrimary,
                    side: const BorderSide(color: BaseTokens.glassBorder),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                  child: const Text('قبلی / Previous'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Builder(builder: (context) {
                  final waiting = waitingCooldown;
                  final disabled = !isLastStep
                      ? false
                      : (!_sessionProgressed ||
                          waiting ||
                          _quizStatusLoading);

                  final label = !isLastStep
                      ? 'بعدی / Next'
                      : waiting
                          ? 'در دسترس تا ${_formatCooldown(_quizCooldownSeconds)}'
                          : _sessionProgressed
                              ? (_fullLesson!.checkpointQuiz.isEmpty
                                  ? 'پایان / Finish'
                                  : 'آزمون / Quiz')
                              : 'مرحله آخر / Last step';

                  return ElevatedButton(
                    onPressed: disabled ? null : () => _nextStep(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: waiting
                          ? Colors.white12
                          : BaseTokens.accent,
                      foregroundColor: waiting
                          ? Colors.white70
                          : BaseTokens.onAccent,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                    ),
                    child: Text(
                      label,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  );
                }),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              SizedBox(
                width: 72,
                height: 40,
                child: TextField(
                  controller: _stepNumberController,
                  focusNode: _stepNumberFocus,
                  keyboardType: TextInputType.number,
                  textAlign: TextAlign.center,
                  textDirection: TextDirection.ltr,
                  style: const TextStyle(
                    color: BaseTokens.textPrimary,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                  onSubmitted: _goToStepNumber,
                  decoration: InputDecoration(
                    isDense: true,
                    hintText: '1',
                    hintStyle:
                        const TextStyle(color: Colors.white38, fontSize: 14),
                    filled: true,
                    fillColor: Colors.black.withValues(alpha: 0.25),
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 8),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide:
                          const BorderSide(color: BaseTokens.glassBorder),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide:
                          const BorderSide(color: BaseTokens.accent, width: 2),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Text(
                '/ ${_fullLesson!.microSteps.length}',
                style: const TextStyle(
                    color: BaseTokens.textPrimary,
                    fontWeight: FontWeight.w600),
              ),
              const SizedBox(width: 10),
              SizedBox(
                height: 40,
                child: ElevatedButton(
                  onPressed: () =>
                      _goToStepNumber(_stepNumberController.text),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: BaseTokens.accent,
                    foregroundColor: BaseTokens.onAccent,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                  child: const Text('برو / Go',
                      style: TextStyle(fontWeight: FontWeight.w700)),
                ),
              ),
              const Spacer(),
              IconButton(
                tooltip: 'مرحله اول / First',
                onPressed: safeIndex > 0
                    ? () => _saveProgress(
                        microStepIndex: 0, state: 'in_progress')
                    : null,
                icon: const Icon(Icons.first_page_rounded,
                    color: BaseTokens.accent),
              ),
              IconButton(
                tooltip: 'قبلی / Previous',
                onPressed: safeIndex > 0 ? _previousStep : null,
                icon: const Icon(Icons.chevron_left_rounded,
                    color: BaseTokens.accent),
              ),
              IconButton(
                tooltip: 'بعدی / Next',
                onPressed: safeIndex < _fullLesson!.microSteps.length - 1
                    ? () => _nextStep()
                    : null,
                icon: const Icon(Icons.chevron_right_rounded,
                    color: BaseTokens.accent),
              ),
              IconButton(
                tooltip: 'مرحله آخر / Last',
                onPressed: safeIndex < _fullLesson!.microSteps.length - 1
                    ? () => _saveProgress(
                        microStepIndex:
                            _fullLesson!.microSteps.length - 1,
                        state: 'in_progress')
                    : null,
                icon: const Icon(Icons.last_page_rounded,
                    color: BaseTokens.accent),
              ),
            ],
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}

class VoiceNarrationRow extends StatefulWidget {
  final String audioUrl;
  final int durationSeconds;
  const VoiceNarrationRow({
    super.key,
    required this.audioUrl,
    required this.durationSeconds,
  });

  @override
  State<VoiceNarrationRow> createState() => _VoiceNarrationRowState();
}

class _VoiceNarrationRowState extends State<VoiceNarrationRow> {
  bool _playing = false;
  void _toggle() => setState(() => _playing = !_playing);

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconButton(
          icon: Icon(_playing ? Icons.pause : Icons.play_arrow),
          onPressed: _toggle,
          tooltip: _playing ? 'Pause' : 'Play',
        ),
        Expanded(
          child: Text(
            'Voice narration (${widget.durationSeconds}s)',
            textDirection: TextDirection.rtl,
            style: const TextStyle(fontSize: 14),
          ),
        ),
        const Icon(Icons.file_download, size: 18, color: Colors.blue),
      ],
    );
  }
}

class QuizDialog extends StatefulWidget {
  final Lesson lesson;
  final ApiService api;
  const QuizDialog({super.key, required this.lesson, required this.api});

  @override
  State<QuizDialog> createState() => _QuizDialogState();
}

class _QuizDialogState extends State<QuizDialog> {
  int _currentQ = 0;
  String? _selectedOption;
  bool _submitted = false;
  bool _correct = false;
  final Map<String, String> _answers = {};

  QuizQuestion get _question => widget.lesson.checkpointQuiz[_currentQ];

  void _selectOption(String optionId) {
    setState(() {
      _selectedOption = optionId;
      _answers[_question.id] = optionId;
    });
  }

  void _submitAnswer() {
    if (_selectedOption == null) return;
    setState(() {
      _submitted = true;
      _correct = _question.correctOptionId != null
          ? _selectedOption == _question.correctOptionId
          : true;
    });
  }

  void _nextQuestion() {
    if (_currentQ < widget.lesson.checkpointQuiz.length - 1) {
      setState(() {
        _currentQ++;
        _selectedOption = null;
        _submitted = false;
        _correct = false;
      });
    } else {
      _submitQuiz();
    }
  }

  Future<void> _submitQuiz() async {
    int earnedPoints = 0;
    int totalPoints = 0;
    for (final q in widget.lesson.checkpointQuiz) {
      totalPoints += q.points;
      if (q.correctOptionId != null && _answers[q.id] == q.correctOptionId) {
        earnedPoints += q.points;
      }
    }
    final scorePercent =
        totalPoints > 0 ? (earnedPoints / totalPoints) * 100 : 0.0;
    final passed = scorePercent >= 60;

    try {
      final result = await widget.api
          .postJson(
            '/lessons/${widget.lesson.id}/quiz/attempt/',
            {'answers': _answers},
          )
          .timeout(const Duration(seconds: 60));
      if (mounted) {
        Navigator.of(context).pop();
        _showResultDialog(result);
      }
    } catch (e) {
      if (mounted) {
        Navigator.of(context).pop();
        bool cooldown = false;
        if (e is ApiException && e.statusCode == 429) {
          cooldown = true;
        }
        _showResultDialog({
          'passed': false,
          'score': 0,
          'xp_awarded': 0,
          'offline': true,
          'cooldown': cooldown,
        });
      }
    }
  }

  void _showResultDialog(Map<String, dynamic> result) {
    final bool offline = result['offline'] == true;
    final bool cooldown = result['cooldown'] == true;
    final bool passed = result['passed'] == true;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          cooldown
              ? 'هنوز در دسترس نیست / Not yet available'
              : passed
                  ? 'آزمون قبول شد / Quiz Passed'
                  : 'آزمون رد شد / Quiz Failed',
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!cooldown)
              Text('Score: ${result['score']}%  XP: ${result['xp_awarded']}'),
            if (cooldown) ...[
              const Text(
                  'آزمون تا ۲ ساعت دیگر در دسترس است / Quiz cooldown is 2 hours.'),
              const SizedBox(height: 8),
              Text('آزمون بعدی پس از پایان زمان انتظار در دسترس است.',
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade700)),
            ] else if (offline) ...[
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.cloud_off, size: 18, color: Colors.orange),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Could not reach the server. This result was calculated on your device and has not been saved.',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.orange.shade800,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        'سوال ${_currentQ + 1} از ${widget.lesson.checkpointQuiz.length}',
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _question.text,
              textDirection: TextDirection.rtl,
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 16),
            ..._question.options.map(
              (opt) => RadioListTile<String>(
                title: Text(opt.text, textDirection: TextDirection.rtl),
                value: opt.id,
                groupValue: _selectedOption,
                onChanged: _submitted ? null : (v) => _selectOption(v!),
              ),
            ),
            if (_submitted)
              Text(
                _correct ? 'صحیح / Correct' : 'نادرست / Incorrect',
                style: TextStyle(color: _correct ? Colors.green : Colors.red),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed:
              _selectedOption == null || _submitted ? null : _submitAnswer,
          child: const Text('Submit'),
        ),
        if (_submitted)
          TextButton(
            onPressed: _nextQuestion,
            child: Text(
              _currentQ == widget.lesson.checkpointQuiz.length - 1
                  ? 'Finish'
                  : 'Next',
            ),
          ),
      ],
    );
  }
}