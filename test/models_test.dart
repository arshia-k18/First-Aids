import 'package:flutter_test/flutter_test.dart';
import 'package:lifeready_mobile/core/models/lesson.dart';

void main() {
  test('Lesson.fromJson parses micro steps and quiz', () {
    final json = {
      'id': 'lesson-1',
      'title': 'Sample lesson',
      'title_en': 'Sample lesson',
      'estimated_minutes': 10,
      'micro_step_count': 2,
      'is_locked': false,
      'content_version': 'v1.0',
      'micro_steps': [
        {
          'id': 's1',
          'index': 1,
          'step_type': 'text',
          'content': {'body': 'سلام دنیا'},
          'media_url': '',
          'duration_seconds': 0,
        },
        {
          'id': 's2',
          'index': 2,
          'step_type': 'image',
          'content': {'body': 'تصویر'},
          'media_url': 'http://localhost:8000/media/lesson_images/1/001.png',
          'duration_seconds': 0,
        },
      ],
      'checkpoint_quiz': [
        {
          'id': 'q1',
          'index': 1,
          'text': 'پرسش؟',
          'text_en': 'Question?',
          'points': 1,
          'options': [
            {'id': 'a', 'text': 'گزینه الف', 'text_en': 'A'},
            {'id': 'b', 'text': 'گزینه ب', 'text_en': 'B'},
          ],
        },
      ],
    };

    final lesson = Lesson.fromJson(json);
    expect(lesson.id, 'lesson-1');
    expect(lesson.title, 'Sample lesson');
    expect(lesson.microSteps.length, 2);
    expect(lesson.microSteps.first.content['body'], 'سلام دنیا');
    expect(lesson.microSteps[1].stepType, 'image');
    expect(lesson.checkpointQuiz.length, 1);
    expect(lesson.checkpointQuiz.first.options.length, 2);
  });
}