/// Lesson model — mirrors backend /lessons/{id} response
class Lesson {
  final String id;
  final String title;
  final String titleEn;
  final int estimatedMinutes;
  final int microStepCount;
  final bool isLocked;
  final String contentVersion;
  final List<MicroStep> microSteps;
  final List<QuizQuestion> checkpointQuiz;

  Lesson({
    required this.id,
    required this.title,
    required this.titleEn,
    required this.estimatedMinutes,
    required this.microStepCount,
    required this.isLocked,
    required this.contentVersion,
    required this.microSteps,
    required this.checkpointQuiz,
  });

  factory Lesson.fromJson(Map<String, dynamic> json) {
    return Lesson(
      id: json['id'] as String,
      title: json['title'] as String,
      titleEn: json['title_en'] as String? ?? '',
      estimatedMinutes: json['estimated_minutes'] as int? ?? 30,
      microStepCount: json['micro_step_count'] as int? ?? 0,
      isLocked: json['is_locked'] as bool? ?? true,
      contentVersion: json['content_version'] as String? ?? 'v1.0',
      microSteps: (json['micro_steps'] as List? ?? [])
          .map((e) => MicroStep.fromJson(e as Map<String, dynamic>))
          .toList(),
      checkpointQuiz: (json['checkpoint_quiz'] as List? ?? [])
          .map((e) => QuizQuestion.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'title_en': titleEn,
      'estimated_minutes': estimatedMinutes,
      'micro_step_count': microStepCount,
      'is_locked': isLocked,
      'content_version': contentVersion,
      'micro_steps': microSteps.map((e) => e.toJson()).toList(),
      'checkpoint_quiz': checkpointQuiz.map((e) => e.toJson()).toList(),
    };
  }
}

/// Micro-step within a lesson
class MicroStep {
  final String id;
  final int index;
  final String stepType; // text, voice, image, video, animation
  final Map<String, dynamic> content;
  final String? mediaUrl;
  final int durationSeconds;

  MicroStep({
    required this.id,
    required this.index,
    required this.stepType,
    required this.content,
    this.mediaUrl,
    required this.durationSeconds,
  });

  factory MicroStep.fromJson(Map<String, dynamic> json) {
    return MicroStep(
      id: json['id'] as String,
      index: json['index'] as int,
      stepType: json['step_type'] as String,
      content: json['content'] as Map<String, dynamic>? ?? {},
      mediaUrl: json['media_url'] as String?,
      durationSeconds: json['duration_seconds'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'index': index,
      'step_type': stepType,
      'content': content,
      'media_url': mediaUrl,
      'duration_seconds': durationSeconds,
    };
  }
}

/// Quiz question within a lesson
/// Quiz question within a lesson
class QuizQuestion {
  final String id;
  final int index;
  final String text;
  final String textEn;
  final int points;
  final List<QuizOption> options;
  final String? correctOptionId; // <--- ADD THIS LINE

  QuizQuestion({
    required this.id,
    required this.index,
    required this.text,
    required this.textEn,
    required this.points,
    required this.options,
    this.correctOptionId, // <--- ADD THIS LINE (not required, just in case backend doesn't send it)
  });

  factory QuizQuestion.fromJson(Map<String, dynamic> json) {
    return QuizQuestion(
      id: json['id'] as String,
      index: json['index'] as int,
      text: json['text'] as String,
      textEn: json['text_en'] as String? ?? '',
      points: json['points'] as int? ?? 1,
      options: (json['options'] as List? ?? [])
          .map((e) => QuizOption.fromJson(e as Map<String, dynamic>))
          .toList(),
      correctOptionId: json['correct_option_id'] as String?, // <--- ADD THIS LINE
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'index': index,
      'text': text,
      'text_en': textEn,
      'points': points,
      'options': options.map((e) => e.toJson()).toList(),
      'correct_option_id': correctOptionId, // <--- ADD THIS LINE
    };
  }
}

/// Quiz option
class QuizOption {
  final String id;
  final String text;
  final String textEn;

  QuizOption({
    required this.id,
    required this.text,
    required this.textEn,
  });

  factory QuizOption.fromJson(Map<String, dynamic> json) {
    return QuizOption(
      id: json['id'] as String,
      text: json['text'] as String,
      textEn: json['text_en'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'text': text,
      'text_en': textEn,
    };
  }
}