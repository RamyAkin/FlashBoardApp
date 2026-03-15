import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../services/module_service.dart';
import '../state/providers.dart';
import '../theme/app_colors.dart';
import '../widgets/bottom_nav.dart';
import '../widgets/glass_helpers.dart';

class LeaderboardScreen extends ConsumerWidget {
  const LeaderboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final location = GoRouterState.of(context).uri.path;
    final selected = ref.watch(leaderboardModuleProvider);

    return Scaffold(
      body: Stack(
        children: [
          Column(
            children: [
              glassBlendGroup(
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                      color: AppColors.surface,
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.emoji_events,
                                color: AppColors.accent,
                                size: 28,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Leaderboard',
                                style: Theme.of(context)
                                    .textTheme
                                    .headlineMedium
                                    ?.copyWith(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 26,
                                      color: AppColors.accent,
                                    ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Builder(
                            builder: (context) {
                              final userId = ref.watch(userIdProvider);
                              final modulesAsync = userId != null
                                  ? ref.watch(modulesProvider(userId))
                                  : const AsyncValue<List<ApiModule>>.data([]);
                              final modules = modulesAsync.when(
                                data: (m) => m,
                                loading: () => <ApiModule>[],
                                error: (_, __) => <ApiModule>[],
                              );
                              final tabs = [
                                'All Modules',
                                ...modules.map((m) => m.name),
                              ];
                              return SizedBox(
                                height: 40,
                                child: ListView.separated(
                                  scrollDirection: Axis.horizontal,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 4,
                                  ),
                                  itemBuilder: (context, index) {
                                    final label = tabs[index];
                                    final isSelected = label == selected;
                                    return GestureDetector(
                                      onTap: () =>
                                          ref
                                                  .read(
                                                    leaderboardModuleProvider
                                                        .notifier,
                                                  )
                                                  .state =
                                              label,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 16,
                                          vertical: 8,
                                        ),
                                        decoration: BoxDecoration(
                                          color: isSelected
                                              ? AppColors.accent
                                              : AppColors.cardBg,
                                          borderRadius: BorderRadius.circular(
                                            999,
                                          ),
                                          border: Border.all(
                                            color: AppColors.accent.withValues(
                                              alpha: 0.3,
                                            ),
                                          ),
                                        ),
                                        child: Text(
                                          label,
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodySmall
                                              ?.copyWith(
                                                fontSize: 13,
                                                fontWeight: FontWeight.w600,
                                                color: isSelected
                                                    ? AppColors.textLight
                                                    : AppColors.textLight
                                                          .withValues(
                                                            alpha: 0.7,
                                                          ),
                                              ),
                                        ),
                                      ),
                                    );
                                  },
                                  separatorBuilder: (_, __) =>
                                      const SizedBox(width: 8),
                                  itemCount: tabs.length,
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                    Container(
                      height: 160,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [AppColors.accent, AppColors.background],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.accent.withValues(alpha: 0.3),
                            blurRadius: 24,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            '9993',
                            style: Theme.of(context).textTheme.displaySmall
                                ?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 64,
                                  color: AppColors.textLight,
                                ),
                          ),
                          Text(
                            'SCORE',
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 16,
                                  color: AppColors.textLight.withValues(
                                    alpha: 0.7,
                                  ),
                                ),
                          ),
                          Text(
                            'YOUR PLACE: #1',
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                                  fontSize: 13,
                                  color: AppColors.textLight.withValues(
                                    alpha: 0.5,
                                  ),
                                ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Text(
                      'Complete quizzes to appear on the leaderboard.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppColors.textLight.withValues(alpha: 0.4),
                        fontSize: 15,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          Positioned(
            left: 20,
            right: 20,
            bottom: 64 + MediaQuery.of(context).padding.bottom,
            child: Container(
              height: 56,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.accent, AppColors.background],
                ),
                borderRadius: BorderRadius.circular(999),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.accent.withValues(alpha: 0.3),
                    blurRadius: 16,
                  ),
                ],
              ),
              alignment: Alignment.center,
              child: Text(
                'Study to Climb Higher',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  fontSize: 17,
                  color: AppColors.textLight,
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: FlashBottomNav(location: location),
    );
  }
}
