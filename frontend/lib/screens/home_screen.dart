import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../services/module_service.dart';
import '../state/providers.dart';
import '../theme/app_colors.dart';
import '../widgets/bottom_nav.dart';
import '../widgets/glass_helpers.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  bool _quizEnabled = true;

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.path;
    final userId = ref.watch(userIdProvider);
    final modulesAsync = userId != null
        ? ref.watch(modulesProvider(userId))
        : const AsyncValue<List<ApiModule>>.loading();

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHero(context, modulesAsync),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: GestureDetector(
                  onTap: _showQuizModeSheet,
                  child: FrostedGlass(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    tintColor: AppColors.cardBg.withValues(alpha: 0.6),
                    borderColor: AppColors.accent.withValues(alpha: 0.4),
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.accent.withValues(alpha: 0.15),
                            blurRadius: 20,
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 52,
                            height: 52,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(14),
                              gradient: AppGradients.primary,
                            ),
                            child: const Icon(
                              Icons.flash_on,
                              color: AppColors.textLight,
                              size: 28,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '# Quiz Mode',
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium
                                      ?.copyWith(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 18,
                                        color: AppColors.textLight,
                                      ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Test your knowledge',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(
                                        fontSize: 13,
                                        color: AppColors.textLight
                                            .withValues(alpha: 0.6),
                                      ),
                                ),
                              ],
                            ),
                          ),
                          GestureDetector(
                            onTap: () =>
                                setState(() => _quizEnabled = !_quizEnabled),
                            child: Container(
                              width: 44,
                              height: 24,
                              padding: const EdgeInsets.all(2),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(999),
                                gradient: _quizEnabled
                                    ? const LinearGradient(
                                        colors: [
                                          AppColors.accent,
                                          AppColors.cardBg,
                                        ],
                                      )
                                    : null,
                                color: _quizEnabled ? null : AppColors.surface,
                              ),
                              child: AnimatedAlign(
                                duration: const Duration(milliseconds: 200),
                                alignment: _quizEnabled
                                    ? Alignment.centerRight
                                    : Alignment.centerLeft,
                                child: Container(
                                  width: 20,
                                  height: 20,
                                  decoration: const BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: AppColors.textLight,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Other Modules',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    GestureDetector(
                      onTap: () => context.go('/leaderboard'),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.emoji_events,
                            color: AppColors.accent,
                            size: 18,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Leaderboard',
                            style:
                                Theme.of(context).textTheme.bodyMedium?.copyWith(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.accent,
                                    ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: modulesAsync.when(
                  loading: () => const Center(
                    child: Padding(
                      padding: EdgeInsets.all(32),
                      child: CircularProgressIndicator(color: AppColors.accent),
                    ),
                  ),
                  error: (e, _) => Center(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        'Failed to load modules',
                        style: TextStyle(
                          color: AppColors.textLight.withValues(alpha: 0.5),
                        ),
                      ),
                    ),
                  ),
                  data: (modules) {
                    // Show all modules except the first (first shown in hero)
                    final rest = modules.length > 1 ? modules.skip(1).toList() : modules;
                    if (rest.isEmpty) {
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.all(32),
                          child: Text(
                            'No modules yet. Add one in the Modules tab.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: AppColors.textLight.withValues(alpha: 0.5),
                            ),
                          ),
                        ),
                      );
                    }
                    return Column(
                      children: rest
                          .map((module) => ModuleListCard(module: module))
                          .toList(),
                    );
                  },
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
      bottomNavigationBar: FlashBottomNav(location: location),
    );
  }

  Widget _buildHero(
    BuildContext context,
    AsyncValue<List<ApiModule>> modulesAsync,
  ) {
    final firstModule = modulesAsync.when(
      data: (m) => m.isNotEmpty ? m.first : null,
      loading: () => null,
      error: (_, __) => null,
    );

    return Container(
      height: 200,
      margin: const EdgeInsets.symmetric(horizontal: 0),
      child: Stack(
        children: [
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(24),
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.cardBg,
                borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(24),
                ),
              ),
            ),
          ),
          Positioned(
            top: -30,
            right: -40,
            child: Container(
              width: 180,
              height: 180,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.accent.withValues(alpha: 0.15),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.accent.withValues(alpha: 0.2),
                    blurRadius: 60,
                  ),
                ],
              ),
            ),
          ),
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(24),
                ),
                gradient: AppGradients.heroOverlay,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          firstModule != null
                              ? firstModule.name
                              : 'Your Modules',
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    fontSize: 12,
                                    color: AppColors.textLight
                                        .withValues(alpha: 0.6),
                                  ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            SizedBox(
                              width: 160,
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(999),
                                child: const LinearProgressIndicator(
                                  value: 0.75,
                                  backgroundColor: Color(0x26FFFFFF),
                                  valueColor: AlwaysStoppedAnimation(
                                    AppColors.accent,
                                  ),
                                  minHeight: 8,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '75%',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(fontWeight: FontWeight.w700),
                            ),
                          ],
                        ),
                      ],
                    ),
                    GestureDetector(
                      onTap: () => context.go('/profile'),
                      child: const CircleAvatar(
                        radius: 20,
                        backgroundColor: AppColors.accent,
                        child: Icon(
                          Icons.person,
                          color: AppColors.textLight,
                          size: 20,
                        ),
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.accent,
                      foregroundColor: AppColors.textLight,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                    onPressed: firstModule != null
                        ? () => context.go('/flashcard/${firstModule.id}')
                        : null,
                    child: Text(
                      'Continue',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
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

  void _showQuizModeSheet() {
    final userId = ref.read(userIdProvider);
    if (userId == null) return;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return QuizModeSheet(userId: userId);
      },
    );
  }
}

class ModuleListCard extends StatelessWidget {
  const ModuleListCard({super.key, required this.module});

  final ApiModule module;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AppColors.accent.withValues(alpha: 0.2),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.surface.withValues(alpha: 0.35),
            blurRadius: 12,
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: AppColors.background,
            ),
            child: const Icon(
              Icons.layers_outlined,
              color: AppColors.accent,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              module.name,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                  ),
            ),
          ),
          Row(
            children: [
              _iconBtn(
                icon: Icons.style,
                onTap: () => context.go('/flashcard/${module.id}'),
              ),
              const SizedBox(width: 8),
              _iconBtn(
                icon: Icons.chat_bubble_outline,
                onTap: () => context.go('/chat/${module.id}'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _iconBtn({required IconData icon, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: AppColors.accent.withValues(alpha: 0.2),
          ),
        ),
        child: Icon(
          icon,
          size: 18,
          color: AppColors.textLight,
        ),
      ),
    );
  }
}

class QuizModeSheet extends ConsumerWidget {
  const QuizModeSheet({super.key, required this.userId});

  final String userId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final modulesAsync = ref.watch(modulesProvider(userId));
    final selectedModuleId = ref.watch(selectedModuleProvider);
    final selectedLessonId = ref.watch(selectedLessonProvider);

    return modulesAsync.when(
      loading: () => const SizedBox(
        height: 200,
        child: Center(child: CircularProgressIndicator(color: AppColors.accent)),
      ),
      error: (_, __) => const SizedBox(height: 100),
      data: (modules) {
        final selectedModule = modules.isNotEmpty
            ? modules.firstWhere(
                (m) => m.id == selectedModuleId,
                orElse: () => modules.first,
              )
            : null;

        return DraggableScrollableSheet(
          initialChildSize: 0.6,
          maxChildSize: 0.85,
          minChildSize: 0.4,
          builder: (context, controller) {
            return Container(
              decoration: const BoxDecoration(
                color: AppColors.textLight,
                borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 12),
                  Center(
                    child: glassWrap(
                      shape: liquidPill(),
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: AppColors.background.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Row(
                      children: [
                        Text(
                          '# Quiz',
                          style: Theme.of(context)
                              .textTheme
                              .headlineSmall
                              ?.copyWith(
                                fontWeight: FontWeight.w700,
                                fontSize: 24,
                                color: AppColors.background,
                              ),
                        ),
                        const Spacer(),
                        GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: glassWrap(
                            shape: liquidCircle(),
                            child: Container(
                              width: 32,
                              height: 32,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color:
                                    AppColors.background.withValues(alpha: 0.1),
                              ),
                              child: const Icon(
                                Icons.close,
                                color: AppColors.background,
                                size: 18,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: ListView(
                      controller: controller,
                      padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
                      children: [
                        // Module selector
                        _selectorPill(
                          label: selectedModule?.name ?? 'Select Module',
                          onTap: () {
                            if (modules.isEmpty) return;
                            final currentIdx = selectedModule != null
                                ? modules.indexOf(selectedModule)
                                : 0;
                            final next = modules[(currentIdx + 1) % modules.length];
                            ref.read(selectedModuleProvider.notifier).state =
                                next.id;
                          },
                        ),
                        const SizedBox(height: 12),
                        // Lecture selector (from selected module)
                        if (selectedModule != null)
                          Consumer(builder: (context, ref, _) {
                            final lecturesAsync = ref.watch(
                                lecturesProvider(selectedModule.id));
                            return lecturesAsync.when(
                              loading: () => _selectorPill(
                                label: 'Loading lectures...',
                                onTap: () {},
                              ),
                              error: (_, __) => _selectorPill(
                                label: 'All Lectures',
                                onTap: () {},
                              ),
                              data: (lectures) {
                                final selected = lectures.isNotEmpty
                                    ? lectures.firstWhere(
                                        (l) => l.id == selectedLessonId,
                                        orElse: () => lectures.first,
                                      )
                                    : null;
                                return _selectorPill(
                                  label: selected?.name ?? 'All Lectures',
                                  onTap: () {
                                    if (lectures.isEmpty) return;
                                    final idx = selected != null
                                        ? lectures.indexOf(selected)
                                        : 0;
                                    final next = lectures[
                                        (idx + 1) % lectures.length];
                                    ref
                                        .read(selectedLessonProvider.notifier)
                                        .state = next.id;
                                  },
                                );
                              },
                            );
                          }),
                        const SizedBox(height: 24),
                        GestureDetector(
                          onTap: () => _confirmStart(context, selectedModule?.id),
                          child: Container(
                            width: double.infinity,
                            height: 56,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [
                                  AppColors.accent,
                                  AppColors.background,
                                ],
                              ),
                              borderRadius: BorderRadius.circular(999),
                              boxShadow: [
                                BoxShadow(
                                  color:
                                      AppColors.accent.withValues(alpha: 0.3),
                                  blurRadius: 16,
                                ),
                              ],
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              'Start Quiz',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textLight,
                                  ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _selectorPill({required String label, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(999),
          color: AppColors.background,
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 17,
                  color: AppColors.textLight,
                ),
              ),
            ),
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.textLight.withValues(alpha: 0.12),
              ),
              child: const Icon(
                Icons.expand_more,
                color: AppColors.textLight,
                size: 20,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmStart(BuildContext context, String? moduleId) async {
    if (moduleId == null || !context.mounted) return;
    Navigator.pop(context);
    context.push('/quiz/$moduleId');
  }
}
