import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../services/quiz_service.dart';
import '../theme/app_colors.dart';

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key, required this.moduleId});

  final String moduleId;

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  late Future<List<ApiQuiz>> _quizzesFuture;

  @override
  void initState() {
    super.initState();
    // Load the list first to get the first quiz ID, then fetch full quiz with questions
    _quizzesFuture = QuizService.getByModule(widget.moduleId).then((quizzes) async {
      if (quizzes.isEmpty) return quizzes;
      final full = await QuizService.getOne(quizzes.first.id);
      return [full, ...quizzes.skip(1)];
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: FutureBuilder<List<ApiQuiz>>(
        future: _quizzesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.accent),
            );
          }
          if (snapshot.hasError || !snapshot.hasData || snapshot.data!.isEmpty) {
            return _emptyState(context, 'No quizzes available yet');
          }
          final quiz = snapshot.data!.first;
          if (quiz.questions.isEmpty) {
            return _emptyState(context, 'No questions available yet');
          }
          return _QuizFlow(quiz: quiz);
        },
      ),
    );
  }

  Widget _emptyState(BuildContext context, String message) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.quiz_outlined, color: AppColors.accent, size: 48),
          const SizedBox(height: 16),
          Text(
            message,
            style: TextStyle(
              color: AppColors.textLight.withOpacity(0.6),
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 24),
          TextButton(
            onPressed: () => context.pop(),
            child: const Text('Go Back', style: TextStyle(color: AppColors.accent)),
          ),
        ],
      ),
    );
  }
}

class _QuizFlow extends StatefulWidget {
  const _QuizFlow({required this.quiz});
  final ApiQuiz quiz;

  @override
  State<_QuizFlow> createState() => _QuizFlowState();
}

class _QuizFlowState extends State<_QuizFlow> {
  int _currentIndex = 0;
  int _score = 0;
  bool _answered = false;
  Set<int> _selected = {};
  bool _finished = false;

  ApiQuestion get _question => widget.quiz.questions[_currentIndex];

  void _selectOption(int index) {
    if (_answered) return;
    setState(() {
      if (_question.isMultiSelect) {
        if (_selected.contains(index)) {
          _selected.remove(index);
        } else {
          _selected.add(index);
        }
      } else {
        _selected = {index};
        _answered = true;
        if (_question.correctAnswers.contains(index)) _score++;
      }
    });
  }

  void _submitMulti() {
    if (_answered || _selected.isEmpty) return;
    setState(() {
      _answered = true;
      final correct = Set<int>.from(_question.correctAnswers);
      if (_selected.containsAll(correct) && correct.containsAll(_selected)) {
        _score++;
      }
    });
  }

  void _next() {
    if (_currentIndex + 1 >= widget.quiz.questions.length) {
      setState(() => _finished = true);
    } else {
      setState(() {
        _currentIndex++;
        _answered = false;
        _selected = {};
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_finished) return _buildResults(context);

    final q = _question;
    final total = widget.quiz.questions.length;
    final progress = (_currentIndex + 1) / total;

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () => context.pop(),
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: AppColors.cardBg,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: AppColors.accent.withOpacity(0.2),
                      ),
                    ),
                    child: const Icon(Icons.close, color: AppColors.textLight, size: 18),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      value: progress,
                      backgroundColor: AppColors.cardBg,
                      valueColor: const AlwaysStoppedAnimation(AppColors.accent),
                      minHeight: 8,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  '${_currentIndex + 1}/$total',
                  style: TextStyle(
                    color: AppColors.textLight.withOpacity(0.6),
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
          // Question
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (q.isMultiSelect)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    margin: const EdgeInsets.only(bottom: 10),
                    decoration: BoxDecoration(
                      color: AppColors.accent.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: AppColors.accent.withOpacity(0.3)),
                    ),
                    child: Text(
                      'Select all that apply',
                      style: TextStyle(
                        color: AppColors.accent,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                Text(
                  q.question,
                  style: const TextStyle(
                    color: AppColors.textLight,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),
          // Options
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: q.options.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, i) {
                final isSelected = _selected.contains(i);
                final isCorrect = q.correctAnswers.contains(i);
                Color bgColor = AppColors.cardBg;
                Color borderColor = AppColors.accent.withOpacity(0.2);
                Color textColor = AppColors.textLight;

                if (_answered) {
                  if (isCorrect) {
                    bgColor = const Color(0xFF1A3A2A);
                    borderColor = const Color(0xFF3DD68C);
                    textColor = const Color(0xFF3DD68C);
                  } else if (isSelected && !isCorrect) {
                    bgColor = const Color(0xFF3A1A1A);
                    borderColor = const Color(0xFFFF6B6B);
                    textColor = const Color(0xFFFF6B6B);
                  }
                } else if (isSelected) {
                  bgColor = AppColors.accent.withOpacity(0.15);
                  borderColor = AppColors.accent;
                }

                return GestureDetector(
                  onTap: () => _selectOption(i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                    decoration: BoxDecoration(
                      color: bgColor,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: borderColor, width: 1.5),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: isSelected
                                ? AppColors.accent.withOpacity(0.2)
                                : AppColors.surface,
                            border: Border.all(
                              color: isSelected
                                  ? AppColors.accent
                                  : AppColors.textLight.withOpacity(0.2),
                            ),
                          ),
                          child: Center(
                            child: Text(
                              String.fromCharCode(65 + i),
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: isSelected
                                    ? AppColors.accent
                                    : AppColors.textLight.withOpacity(0.5),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Text(
                            q.options[i],
                            style: TextStyle(
                              color: textColor,
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        if (_answered)
                          Icon(
                            isCorrect ? Icons.check_circle : (isSelected ? Icons.cancel : null),
                            color: isCorrect
                                ? const Color(0xFF3DD68C)
                                : const Color(0xFFFF6B6B),
                            size: 20,
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          // Bottom actions
          Padding(
            padding: EdgeInsets.fromLTRB(
              20, 12, 20, 16 + MediaQuery.of(context).padding.bottom,
            ),
            child: Column(
              children: [
                if (_answered && q.explanation != null)
                  Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.cardBg,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppColors.accent.withOpacity(0.2),
                      ),
                    ),
                    child: Text(
                      q.explanation!,
                      style: TextStyle(
                        color: AppColors.textLight.withOpacity(0.7),
                        fontSize: 13,
                        height: 1.5,
                      ),
                    ),
                  ),
                if (q.isMultiSelect && !_answered)
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _selected.isNotEmpty ? _submitMulti : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.accent,
                        foregroundColor: AppColors.textLight,
                        disabledBackgroundColor: AppColors.cardBg,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(999),
                        ),
                        elevation: 0,
                      ),
                      child: const Text(
                        'Submit',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                if (_answered)
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _next,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.accent,
                        foregroundColor: AppColors.textLight,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(999),
                        ),
                        elevation: 0,
                      ),
                      child: Text(
                        _currentIndex + 1 >= widget.quiz.questions.length
                            ? 'See Results'
                            : 'Next Question',
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResults(BuildContext context) {
    final total = widget.quiz.questions.length;
    final pct = total > 0 ? (_score / total * 100).round() : 0;
    final emoji = pct >= 80 ? '🎉' : pct >= 50 ? '💪' : '📚';

    return SafeArea(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(emoji, style: const TextStyle(fontSize: 64)),
              const SizedBox(height: 24),
              Text(
                '$pct%',
                style: const TextStyle(
                  color: AppColors.textLight,
                  fontSize: 72,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '$_score of $total correct',
                style: TextStyle(
                  color: AppColors.textLight.withOpacity(0.6),
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                widget.quiz.name,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.textLight.withOpacity(0.4),
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 48),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => context.pop(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.accent,
                    foregroundColor: AppColors.textLight,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(999),
                    ),
                    elevation: 0,
                  ),
                  child: const Text(
                    'Done',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
