import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../services/module_service.dart';
import '../services/quiz_service.dart';
import '../state/providers.dart';
import '../theme/app_colors.dart';
import '../widgets/bottom_nav.dart';

class QuizSelectScreen extends ConsumerWidget {
  const QuizSelectScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final location = GoRouterState.of(context).uri.path;
    final userId = ref.watch(userIdProvider);
    final modulesAsync = userId != null
        ? ref.watch(modulesProvider(userId))
        : const AsyncValue<List<ApiModule>>.loading();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
              child: Text(
                '# Quiz',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      fontSize: 28,
                      color: AppColors.textLight,
                    ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              child: Text(
                'Pick a module to test yourself',
                style: TextStyle(
                  color: AppColors.textLight.withOpacity(0.5),
                  fontSize: 14,
                ),
              ),
            ),
            Expanded(
              child: modulesAsync.when(
                loading: () => const Center(
                  child: CircularProgressIndicator(color: AppColors.accent),
                ),
                error: (_, __) => Center(
                  child: Text(
                    'Failed to load modules',
                    style: TextStyle(color: AppColors.textLight.withOpacity(0.5)),
                  ),
                ),
                data: (modules) {
                  if (modules.isEmpty) {
                    return Center(
                      child: Text(
                        'No modules yet',
                        style: TextStyle(color: AppColors.textLight.withOpacity(0.5)),
                      ),
                    );
                  }
                  return ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                    itemCount: modules.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 16),
                    itemBuilder: (context, i) =>
                        _ModuleQuizCard(module: modules[i]),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: FlashBottomNav(location: location),
    );
  }
}

class _ModuleQuizCard extends StatelessWidget {
  const _ModuleQuizCard({required this.module});
  final ApiModule module;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.accent.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Module header
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    gradient: AppGradients.primary,
                  ),
                  child: const Icon(Icons.school_outlined,
                      color: AppColors.textLight, size: 22),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    module.name,
                    style: const TextStyle(
                      color: AppColors.textLight,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Quiz list
          FutureBuilder<List<ApiQuiz>>(
            future: QuizService.getByModule(module.id),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Padding(
                  padding: EdgeInsets.all(20),
                  child: Center(
                    child: SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                          color: AppColors.accent, strokeWidth: 2),
                    ),
                  ),
                );
              }
              final quizzes = snapshot.data ?? [];
              if (quizzes.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.all(20),
                  child: Text(
                    'No quizzes available',
                    style: TextStyle(
                        color: AppColors.textLight.withOpacity(0.4),
                        fontSize: 13),
                  ),
                );
              }
              return Column(
                children: quizzes.asMap().entries.map((entry) {
                  final idx = entry.key;
                  final quiz = entry.value;
                  final isLast = idx == quizzes.length - 1;
                  return InkWell(
                    onTap: () => context.push('/quiz/${quiz.id}'),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 16),
                      decoration: BoxDecoration(
                        border: isLast
                            ? null
                            : Border(
                                bottom: BorderSide(
                                  color: AppColors.accent.withOpacity(0.1),
                                ),
                              ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: AppColors.accent.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                  color: AppColors.accent.withOpacity(0.2)),
                            ),
                            child: Center(
                              child: Text(
                                '${idx + 1}',
                                style: const TextStyle(
                                  color: AppColors.accent,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Text(
                              quiz.name,
                              style: const TextStyle(
                                color: AppColors.textLight,
                                fontSize: 15,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          const Icon(Icons.chevron_right,
                              color: AppColors.accent, size: 20),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}
