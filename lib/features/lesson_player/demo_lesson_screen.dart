// lib/features/lesson_player/demo_lesson_screen.dart
//
// Self-contained demo lesson for LifeReady. No extra packages required.
// Content is for DEMO purposes only and must be reviewed by a qualified
// first-aid professional before release (see Slide 8 of the product pitch).

import 'package:flutter/material.dart';

/// One step of a lesson: either an information card or a question.
class LessonStep {
  final String title;
  final String body;
  final IconData icon;
  final List<String> bullets;

  // Quiz / scenario fields (null for plain info steps).
  final String? situation;
  final List<String>? options;
  final int? correctIndex;
  final String? explanation;

  const LessonStep.info({
    required this.title,
    required this.body,
    required this.icon,
    this.bullets = const [],
  })  : situation = null,
        options = null,
        correctIndex = null,
        explanation = null;

  const LessonStep.question({
    required this.title,
    required this.body,
    required this.icon,
    required this.options,
    required this.correctIndex,
    required this.explanation,
    this.situation,
  }) : bullets = const [];

  bool get isQuestion => options != null;
}

/// Demo lesson data. Later this should come from the backend (lesson_app /
/// scenario_app) as JSON instead of being hard-coded.
const String demoLessonTitle = 'Helping Someone Who Is Not Responding';

const List<LessonStep> demoLessonSteps = [
  LessonStep.info(
    title: 'Why this matters',
    icon: Icons.favorite,
    body: 'Someone may collapse at school, at home or on the street. '
        'The first minutes matter most, and the first thing you do is '
        'keep yourself safe and get adult and emergency help.',
    bullets: [
      'You are not expected to act like a doctor.',
      'Your job: stay safe, get help, and follow instructions.',
    ],
  ),
  LessonStep.info(
    title: 'Step 1: Check for danger',
    icon: Icons.warning_amber_rounded,
    body: 'Before going near the person, look around. Never become a '
        'second victim.',
    bullets: [
      'Traffic, fire, smoke, broken glass or electrical wires?',
      'If the area is unsafe, stay back and call for help.',
      'Do not move the person unless there is immediate danger.',
    ],
  ),
  LessonStep.info(
    title: 'Step 2: Check the response',
    icon: Icons.record_voice_over,
    body: 'If it is safe, kneel beside the person. Tap their shoulders '
        'firmly and ask loudly, "Are you OK? Can you hear me?"',
    bullets: [
      'No answer or movement = not responding.',
      'Shout for an adult or someone nearby right away.',
    ],
  ),
  LessonStep.info(
    title: 'Step 3: Call emergency services',
    icon: Icons.call,
    body: 'Call your local emergency number or ask someone to call. '
        'Put the phone on speaker so you can follow the operator.',
    bullets: [
      'Iran: 115   |   Europe: 112   |   USA: 911',
      'Say where you are, what happened, and how many people are hurt.',
      'Stay on the line until the operator says you can hang up.',
    ],
  ),
  LessonStep.question(
    title: 'Scenario',
    icon: Icons.school,
    situation: 'You are in the school yard. A classmate suddenly falls '
        'down near the stairs and does not answer when you call their name.',
    body: 'What is the BEST first action?',
    options: [
      'Shake them hard and lift them up',
      'Check the area is safe, then shout for an adult and call for help',
      'Leave quickly and tell no one',
      'Give them water to drink',
    ],
    correctIndex: 1,
    explanation: 'Safety first, then help. Shaking or lifting can cause '
        'more harm, and giving drinks to a person who is not responding '
        'can make them choke. Getting an adult and emergency services '
        'involved quickly is the most useful thing you can do.',
  ),
  LessonStep.question(
    title: 'Quick check',
    icon: Icons.quiz,
    body: 'Why do we put the phone on speaker when calling emergency '
        'services?',
    options: [
      'To make the call louder for everyone',
      'So we can follow the operator\'s instructions while helping',
      'Because it is the law',
    ],
    correctIndex: 1,
    explanation: 'The operator can guide you step by step, and speaker '
        'mode keeps your hands free to help.',
  ),
  LessonStep.question(
    title: 'Quick check',
    icon: Icons.quiz,
    body: 'Which of these is a reason to move a person?',
    options: [
      'They look uncomfortable',
      'There is immediate danger, like fire or traffic',
      'You want to see their face better',
    ],
    correctIndex: 1,
    explanation: 'Only move someone if staying put would put them (or you) '
        'in immediate danger. Otherwise wait for trained help.',
  ),
];

class DemoLessonScreen extends StatefulWidget {
  const DemoLessonScreen({super.key});

  @override
  State<DemoLessonScreen> createState() => _DemoLessonScreenState();
}

class _DemoLessonScreenState extends State<DemoLessonScreen> {
  int _index = 0;
  // step index -> chosen option index
  final Map<int, int> _answers = {};

  int get _total => demoLessonSteps.length;
  bool get _finished => _index >= _total;
  int get _questionCount =>
      demoLessonSteps.where((s) => s.isQuestion).length;
  int get _correctCount {
    var c = 0;
    _answers.forEach((i, choice) {
      if (demoLessonSteps[i].correctIndex == choice) c++;
    });
    return c;
  }

  bool get _canContinue {
    if (_finished) return false;
    final step = demoLessonSteps[_index];
    return !step.isQuestion || _answers.containsKey(_index);
  }

  void _next() => setState(() => _index++);
  void _back() {
    if (_index > 0) setState(() => _index--);
  }

  void _restart() => setState(() {
        _index = 0;
        _answers.clear();
      });

  @override
  Widget build(BuildContext context) {
    final progress = (_index.clamp(0, _total)) / _total;
    return Scaffold(
      appBar: AppBar(
        title: const Text(demoLessonTitle,
            style: TextStyle(fontSize: 16), overflow: TextOverflow.ellipsis),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(4),
          child: LinearProgressIndicator(value: progress, minHeight: 4),
        ),
      ),
      body: SafeArea(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          child: _finished
              ? _buildResults(context)
              : _buildStep(context, demoLessonSteps[_index]),
        ),
      ),
    );
  }

  Widget _buildStep(BuildContext context, LessonStep step) {
    final theme = Theme.of(context);
    final answered = _answers[_index];
    final isLast = _index == _total - 1;

    return Column(
      key: ValueKey(_index),
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text('Step ${_index + 1} of $_total',
                  style: theme.textTheme.labelMedium),
              const SizedBox(height: 12),
              Row(children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: theme.colorScheme.primaryContainer,
                  child: Icon(step.icon,
                      color: theme.colorScheme.onPrimaryContainer),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(step.title,
                      style: theme.textTheme.titleLarge
                          ?.copyWith(fontWeight: FontWeight.bold)),
                ),
              ]),
              const SizedBox(height: 20),
              if (step.situation != null)
                Card(
                  color: theme.colorScheme.secondaryContainer,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(step.situation!,
                        style: theme.textTheme.bodyLarge),
                  ),
                ),
              if (step.situation != null) const SizedBox(height: 12),
              Text(step.body, style: theme.textTheme.bodyLarge),
              const SizedBox(height: 12),
              for (final b in step.bullets)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Padding(
                        padding: EdgeInsets.only(top: 2, right: 8),
                        child: Icon(Icons.check_circle_outline, size: 18),
                      ),
                      Expanded(
                          child: Text(b, style: theme.textTheme.bodyMedium)),
                    ],
                  ),
                ),
              if (step.isQuestion) ..._buildOptions(context, step, answered),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: Row(children: [
            if (_index > 0)
              OutlinedButton(onPressed: _back, child: const Text('Back')),
            const Spacer(),
            FilledButton(
              onPressed: _canContinue ? _next : null,
              child: Text(isLast ? 'Finish' : 'Continue'),
            ),
          ]),
        ),
      ],
    );
  }

  List<Widget> _buildOptions(
      BuildContext context, LessonStep step, int? answered) {
    final theme = Theme.of(context);
    final widgets = <Widget>[];

    for (var i = 0; i < step.options!.length; i++) {
      final isCorrect = i == step.correctIndex;
      final isChosen = answered == i;
      Color? bg;
      IconData? trailing;
      if (answered != null) {
        if (isCorrect) {
          bg = Colors.green.withOpacity(0.15);
          trailing = Icons.check_circle;
        } else if (isChosen) {
          bg = Colors.red.withOpacity(0.15);
          trailing = Icons.cancel;
        }
      }
      widgets.add(Card(
        color: bg,
        child: ListTile(
          title: Text(step.options![i]),
          trailing: trailing == null
              ? null
              : Icon(trailing, color: isCorrect ? Colors.green : Colors.red),
          onTap: answered != null
              ? null
              : () => setState(() => _answers[_index] = i),
        ),
      ));
    }

    if (answered != null) {
      final correct = answered == step.correctIndex;
      widgets.add(const SizedBox(height: 8));
      widgets.add(Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(correct ? 'Correct!' : 'Not quite',
                style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: correct ? Colors.green : Colors.red)),
            const SizedBox(height: 6),
            Text(step.explanation!),
          ],
        ),
      ));
    }
    return widgets;
  }

  Widget _buildResults(BuildContext context) {
    final theme = Theme.of(context);
    final pct = _questionCount == 0
        ? 100
        : (_correctCount * 100 / _questionCount).round();
    return Padding(
      key: const ValueKey('results'),
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(pct >= 70 ? Icons.emoji_events : Icons.menu_book,
              size: 72, color: theme.colorScheme.primary),
          const SizedBox(height: 16),
          Text('Lesson complete!', style: theme.textTheme.headlineSmall),
          const SizedBox(height: 8),
          Text('You answered $_correctCount of $_questionCount correctly '
              '($pct%).'),
          const SizedBox(height: 20),
          Text(
            'Remember: digital lessons do not replace hands-on first-aid '
            'training. In a real emergency, call your local emergency '
            'number and get an adult.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: 24),
          FilledButton(onPressed: _restart, child: const Text('Try again')),
          TextButton(
              onPressed: () => Navigator.of(context).maybePop(),
              child: const Text('Back to home')),
        ],
      ),
    );
  }
}
