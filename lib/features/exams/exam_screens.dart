import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/routes.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/app_models.dart';
import '../../state/app_controller.dart';
import '../../widgets/shared_widgets.dart';

class ExamResultArguments {
  const ExamResultArguments({
    required this.examId,
    required this.result,
  });

  final String examId;
  final ExamSubmissionResult result;
}

class ExamsScreen extends StatefulWidget {
  const ExamsScreen({super.key});

  @override
  State<ExamsScreen> createState() => _ExamsScreenState();
}

class _ExamsScreenState extends State<ExamsScreen> {
  String _filter = 'all';

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<AppController>();
    final exams = controller.exams.where((exam) {
      switch (_filter) {
        case 'available':
          return exam.status == ExamStatus.available;
        case 'upcoming':
          return exam.status == ExamStatus.upcoming;
        case 'completed':
          return exam.status == ExamStatus.completed;
        default:
          return true;
      }
    }).toList();

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text('Exams', style: Theme.of(context).textTheme.headlineMedium),
              ),
            ),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Row(
                children: const [
                  ('all', 'All'),
                  ('available', 'Available'),
                  ('upcoming', 'Upcoming'),
                  ('completed', 'Completed'),
                ].map((chip) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(chip.$2),
                      selected: _filter == chip.$1,
                      onSelected: (_) => setState(() => _filter = chip.$1),
                    ),
                  );
                }).toList(),
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                itemCount: exams.length,
                itemBuilder: (context, index) {
                  final exam = exams[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _ExamCard(exam: exam),
                  );
                },
              ),
            ),
            const AppBottomNav(currentRoute: AppRoutes.exams),
          ],
        ),
      ),
    );
  }
}

class ExamInstructionsScreen extends StatelessWidget {
  const ExamInstructionsScreen({
    super.key,
    required this.examId,
  });

  final String examId;

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<AppController>();
    final exam = controller.examById(examId);
    if (exam == null) {
      return const Scaffold(
        body: EmptyState(
          icon: Icons.quiz_outlined,
          title: 'Exam not found',
          message: 'The requested exam does not exist in the generated Flutter app.',
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Exam Instructions')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        children: [
          SectionCard(
            title: exam.title,
            subtitle: 'Decree #${exam.decreeNumber}',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Duration: ${exam.durationLabel}'),
                const SizedBox(height: 8),
                Text('Questions: ${exam.totalQuestions}'),
                const SizedBox(height: 8),
                Text('Pass Mark: ${exam.passMark}%'),
                const SizedBox(height: 8),
                const Text('The exam auto-submits when time runs out.'),
                const Text('Essay answers are accepted as free text.'),
              ],
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: () => Navigator.of(context).pushNamed(
              AppRoutes.examSession,
              arguments: exam.id,
            ),
            icon: const Icon(Icons.play_arrow_rounded),
            label: const Text('Start Exam'),
          ),
        ],
      ),
    );
  }
}

class ExamSessionScreen extends StatefulWidget {
  const ExamSessionScreen({
    super.key,
    required this.examId,
  });

  final String examId;

  @override
  State<ExamSessionScreen> createState() => _ExamSessionScreenState();
}

class _ExamSessionScreenState extends State<ExamSessionScreen> {
  Timer? _timer;
  int _secondsLeft = 0;
  int _index = 0;
  final Map<String, dynamic> _answers = <String, dynamic>{};
  final Set<String> _flagged = <String>{};

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final exam = context.read<AppController>().examById(widget.examId);
    if (exam != null && _secondsLeft == 0) {
      _secondsLeft = exam.durationMinutes * 60;
      _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
        if (!mounted) return;
        if (_secondsLeft <= 1) {
          timer.cancel();
          _submit();
          return;
        }
        setState(() => _secondsLeft -= 1);
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _submit() async {
    final controller = context.read<AppController>();
    final exam = controller.examById(widget.examId);
    if (exam == null) return;
    final result = await controller.submitExam(exam: exam, answers: _answers);
    if (!mounted) return;
    Navigator.of(context).pushReplacementNamed(
      AppRoutes.examResults,
      arguments: ExamResultArguments(examId: exam.id, result: result),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<AppController>();
    final exam = controller.examById(widget.examId);
    if (exam == null) {
      return const Scaffold(body: SizedBox.shrink());
    }
    final question = exam.questions[_index];
    final minutes = (_secondsLeft ~/ 60).toString().padLeft(2, '0');
    final seconds = (_secondsLeft % 60).toString().padLeft(2, '0');

    return Scaffold(
      appBar: AppBar(
        title: Text('Question ${_index + 1}/${exam.questions.length}'),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Center(
              child: Text(
                '$minutes:$seconds',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: _secondsLeft < 120 ? Colors.red : AppTheme.primary,
                    ),
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        children: [
          SectionCard(
            title: exam.title,
            subtitle: 'Decree #${exam.decreeNumber}',
            trailing: IconButton(
              onPressed: () {
                setState(() {
                  if (_flagged.contains(question.id)) {
                    _flagged.remove(question.id);
                  } else {
                    _flagged.add(question.id);
                  }
                });
              },
              icon: Icon(
                _flagged.contains(question.id)
                    ? Icons.flag_rounded
                    : Icons.outlined_flag_rounded,
                color: _flagged.contains(question.id) ? AppTheme.gold : null,
              ),
            ),
            child: Text(question.text),
          ),
          const SizedBox(height: 16),
          _QuestionInput(
            question: question,
            value: _answers[question.id],
            onChanged: (value) => setState(() => _answers[question.id] = value),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () async {
              if (_index == exam.questions.length - 1) {
                await _submit();
                return;
              }
              setState(() => _index += 1);
            },
            child: Text(_index == exam.questions.length - 1 ? 'Submit Exam' : 'Next Question'),
          ),
        ],
      ),
    );
  }
}

class ExamResultsScreen extends StatelessWidget {
  const ExamResultsScreen({
    super.key,
    required this.args,
  });

  final ExamResultArguments args;

  @override
  Widget build(BuildContext context) {
    final exam = context.watch<AppController>().examById(args.examId);
    final result = args.result;
    final ringColor = result.passed ? AppTheme.primary : Colors.red;

    return Scaffold(
      appBar: AppBar(title: const Text('Exam Results')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        children: [
          SectionCard(
            child: Column(
              children: [
                ScoreRing(score: result.score, color: ringColor),
                const SizedBox(height: 16),
                Text(
                  result.passed ? 'PASSED' : 'FAILED',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(color: ringColor),
                ),
                const SizedBox(height: 8),
                Text('${result.correct}/${result.totalQuestions} correct'),
                const SizedBox(height: 4),
                Text('Pass mark: ${result.passMark}%'),
              ],
            ),
          ),
          const SizedBox(height: 16),
          SectionCard(
            title: 'Breakdown',
            child: Column(
              children: [
                _ResultRow(label: 'Correct', value: '${result.correct}'),
                _ResultRow(label: 'Incorrect', value: '${result.incorrect}'),
                _ResultRow(label: 'Unanswered', value: '${result.unanswered}'),
                if (exam != null) _ResultRow(label: 'Exam', value: exam.title),
              ],
            ),
          ),
          const SizedBox(height: 20),
          if (!result.passed)
            OutlinedButton.icon(
              onPressed: () => Navigator.of(context).pushReplacementNamed(
                AppRoutes.examInstructions,
                arguments: args.examId,
              ),
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Retry'),
            ),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            onPressed: () => Navigator.of(context).pushNamedAndRemoveUntil(
              AppRoutes.exams,
              (route) => false,
            ),
            icon: const Icon(Icons.home_rounded),
            label: const Text('Back to Exams'),
          ),
        ],
      ),
    );
  }
}

class _ExamCard extends StatelessWidget {
  const _ExamCard({required this.exam});

  final ExamDefinition exam;

  @override
  Widget build(BuildContext context) {
    String label;
    Color color;
    switch (exam.status) {
      case ExamStatus.available:
        label = 'Available';
        color = AppTheme.primary;
        break;
      case ExamStatus.upcoming:
        label = 'Upcoming';
        color = AppTheme.gold;
        break;
      case ExamStatus.completed:
        label = 'Completed';
        color = Colors.grey;
        break;
    }

    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              StatusBadge(
                label: 'Decree #${exam.decreeNumber}',
                foreground: AppTheme.primary,
                background: AppTheme.primary.withOpacity(0.08),
              ),
              const Spacer(),
              StatusBadge(
                label: label,
                foreground: color == Colors.grey ? Colors.grey.shade700 : color,
                background: color.withOpacity(0.12),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(exam.title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Text(
            '${exam.durationLabel} | ${exam.totalQuestions} questions | ${exam.passMark}% pass mark',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 14),
          if (exam.status == ExamStatus.available)
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton.tonal(
                onPressed: () => Navigator.of(context).pushNamed(
                  AppRoutes.examInstructions,
                  arguments: exam.id,
                ),
                child: const Text('Start'),
              ),
            )
          else if (exam.status == ExamStatus.completed)
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton.tonal(
                onPressed: () => Navigator.of(context).pushNamed(
                  AppRoutes.examResults,
                  arguments: ExamResultArguments(
                    examId: exam.id,
                    result: ExamSubmissionResult(
                      score: exam.score ?? 0,
                      totalQuestions: exam.totalQuestions,
                      correct: ((exam.score ?? 0) / 100 * exam.totalQuestions).round(),
                      incorrect: 0,
                      unanswered: 0,
                      passMark: exam.passMark,
                      decreeNumber: exam.decreeNumber,
                      decreeTitle: exam.title,
                    ),
                  ),
                ),
                child: const Text('Review'),
              ),
            )
          else
            Text(
              'Available on ${exam.availableDate}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
        ],
      ),
    );
  }
}

class _QuestionInput extends StatelessWidget {
  const _QuestionInput({
    required this.question,
    required this.value,
    required this.onChanged,
  });

  final ExamQuestion question;
  final dynamic value;
  final ValueChanged<dynamic> onChanged;

  @override
  Widget build(BuildContext context) {
    switch (question.type) {
      case ExamQuestionType.essay:
        return TextFormField(
          minLines: 5,
          maxLines: 8,
          initialValue: value as String? ?? '',
          onChanged: onChanged,
          decoration: const InputDecoration(labelText: 'Write your answer'),
        );
      case ExamQuestionType.trueFalse:
        return Column(
          children: [
            RadioListTile<int>(
              value: 0,
              groupValue: value as int?,
              onChanged: (nextValue) => onChanged(nextValue),
              title: const Text('True'),
            ),
            RadioListTile<int>(
              value: 1,
              groupValue: value as int?,
              onChanged: (nextValue) => onChanged(nextValue),
              title: const Text('False'),
            ),
          ],
        );
      case ExamQuestionType.mcq:
        return Column(
          children: question.options.asMap().entries.map((entry) {
            return RadioListTile<int>(
              value: entry.key,
              groupValue: value as int?,
              onChanged: (nextValue) => onChanged(nextValue),
              title: Text(entry.value),
            );
          }).toList(),
        );
    }
  }
}

class _ResultRow extends StatelessWidget {
  const _ResultRow({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Text(label, style: Theme.of(context).textTheme.bodyMedium),
          const Spacer(),
          Text(value, style: Theme.of(context).textTheme.titleMedium),
        ],
      ),
    );
  }
}
