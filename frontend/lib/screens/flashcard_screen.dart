import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../services/card_service.dart';
import '../state/providers.dart';
import '../theme/app_colors.dart';
import '../widgets/bottom_nav.dart';
import '../widgets/glass_helpers.dart';

class FlashcardScreen extends ConsumerWidget {
  const FlashcardScreen({super.key, required this.moduleId});

  final String moduleId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final location = GoRouterState.of(context).uri.path;
    final cardsAsync = ref.watch(cardsProvider(moduleId));
    final lecturesAsync = ref.watch(lecturesProvider(moduleId));
    final selectedLectureId = ref.watch(selectedLessonProvider);
    final selectedTopicId = ref.watch(selectedTopicProvider);
    final currentIndex = ref.watch(currentCardIndexProvider);
    final isFlipped = ref.watch(isCardFlippedProvider);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textLight),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Flashcards',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
                fontSize: 17,
              ),
        ),
      ),
      body: SafeArea(
        child: cardsAsync.when(
          loading: () => const Center(
            child: CircularProgressIndicator(color: AppColors.accent),
          ),
          error: (e, _) => Center(
            child: Text(
              'Failed to load cards',
              style: TextStyle(
                color: AppColors.textLight.withValues(alpha: 0.5),
              ),
            ),
          ),
          data: (allCards) {
            if (allCards.isEmpty) {
              return const Center(
                child: Text(
                  'No cards in this module yet.',
                  style: TextStyle(color: AppColors.textLight),
                ),
              );
            }

            // Filter by selected lecture and/or topic
            var filtered = allCards;
            if (selectedLectureId != null) {
              filtered = filtered
                  .where((c) => c.lectureId == selectedLectureId)
                  .toList();
            }
            if (selectedTopicId != null) {
              filtered = filtered
                  .where((c) => c.topicId == selectedTopicId)
                  .toList();
            }
            // Fall back to all cards if filter yields nothing
            if (filtered.isEmpty) filtered = allCards;

            final safeIndex = currentIndex % filtered.length;
            final card = filtered[safeIndex];

            return Column(
              children: [
                // Lecture filter chips
                lecturesAsync.when(
                  loading: () => const SizedBox(height: 56),
                  error: (_, __) => const SizedBox.shrink(),
                  data: (lectures) {
                    if (lectures.isEmpty) return const SizedBox.shrink();
                    final selectedLecture = selectedLectureId != null
                        ? lectures.where((l) => l.id == selectedLectureId).isNotEmpty
                            ? lectures.firstWhere((l) => l.id == selectedLectureId)
                            : null
                        : null;
                    return Column(
                      children: [
                        const SizedBox(height: 12),
                        SizedBox(
                          height: 40,
                          child: ListView.separated(
                            padding:
                                const EdgeInsets.symmetric(horizontal: 20),
                            scrollDirection: Axis.horizontal,
                            itemCount: lectures.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(width: 8),
                            itemBuilder: (context, i) {
                              final lecture = lectures[i];
                              final isSelected =
                                  lecture.id == selectedLectureId;
                              return _FilterChip(
                                label: lecture.name,
                                isSelected: isSelected,
                                onTap: () {
                                  ref
                                      .read(selectedLessonProvider.notifier)
                                      .state = isSelected ? null : lecture.id;
                                  ref
                                      .read(currentCardIndexProvider.notifier)
                                      .state = 0;
                                  ref
                                      .read(isCardFlippedProvider.notifier)
                                      .state = false;
                                },
                              );
                            },
                          ),
                        ),
                        // Topic chips from selected lecture
                        if (selectedLecture != null &&
                            selectedLecture.topics.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: SizedBox(
                              height: 40,
                              child: ListView.separated(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 20),
                                scrollDirection: Axis.horizontal,
                                itemCount: selectedLecture.topics.length,
                                separatorBuilder: (_, __) =>
                                    const SizedBox(width: 8),
                                itemBuilder: (context, j) {
                                  final topic = selectedLecture.topics[j];
                                  final isSel = topic.id == selectedTopicId;
                                  return _FilterChip(
                                    label: topic.name,
                                    isSelected: isSel,
                                    onTap: () {
                                      ref
                                          .read(
                                              selectedTopicProvider.notifier)
                                          .state = isSel ? null : topic.id;
                                      ref
                                          .read(currentCardIndexProvider
                                              .notifier)
                                          .state = 0;
                                    },
                                  );
                                },
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Positioned(
                        left: 20,
                        child: _arrowBtn(
                          icon: Icons.chevron_left,
                          onTap: () =>
                              _handlePrev(ref, filtered.length),
                        ),
                      ),
                      Positioned(
                        right: 20,
                        child: _arrowBtn(
                          icon: Icons.chevron_right,
                          onTap: () =>
                              _handleNext(ref, filtered.length),
                        ),
                      ),
                      GestureDetector(
                        onTap: () => _toggleFlip(ref),
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 400),
                          transitionBuilder: (child, animation) {
                            return ScaleTransition(
                                scale: animation, child: child);
                          },
                          child: Container(
                            key: ValueKey(isFlipped),
                            width: MediaQuery.of(context).size.width - 96,
                            padding: const EdgeInsets.all(32),
                            constraints:
                                const BoxConstraints(minHeight: 280),
                            decoration: BoxDecoration(
                              color: AppColors.textLight,
                              borderRadius: BorderRadius.circular(24),
                              boxShadow: [
                                BoxShadow(
                                  color:
                                      AppColors.surface.withValues(alpha: 0.6),
                                  blurRadius: 40,
                                ),
                              ],
                            ),
                            child: Stack(
                              children: [
                                Center(
                                  child: Text(
                                    isFlipped ? card.back : card.front,
                                    textAlign: TextAlign.center,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(
                                          fontWeight: FontWeight.w600,
                                          fontSize: 17,
                                          color: AppColors.background,
                                        ),
                                  ),
                                ),
                                Positioned(
                                  bottom: 12,
                                  left: 0,
                                  right: 0,
                                  child: Text(
                                    isFlipped
                                        ? 'Tap to see question'
                                        : 'Tap to flip',
                                    textAlign: TextAlign.center,
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall
                                        ?.copyWith(
                                          fontSize: 11,
                                          color: AppColors.accent,
                                        ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                // Rating buttons shown after card is flipped
                if (isFlipped)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                    child: Row(
                      children: [
                        _ratingBtn(context,
                            label: 'Again',
                            color: Colors.redAccent,
                            onTap: () => _submitRating(
                                ref, card, ReviewRating.again, filtered.length)),
                        const SizedBox(width: 8),
                        _ratingBtn(context,
                            label: 'Hard',
                            color: Colors.orangeAccent,
                            onTap: () => _submitRating(
                                ref, card, ReviewRating.hard, filtered.length)),
                        const SizedBox(width: 8),
                        _ratingBtn(context,
                            label: 'Good',
                            color: AppColors.accent,
                            onTap: () => _submitRating(
                                ref, card, ReviewRating.good, filtered.length)),
                        const SizedBox(width: 8),
                        _ratingBtn(context,
                            label: 'Easy',
                            color: Colors.greenAccent,
                            onTap: () => _submitRating(
                                ref, card, ReviewRating.easy, filtered.length)),
                      ],
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(
                    'Card ${safeIndex + 1} of ${filtered.length}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontSize: 13,
                          color: AppColors.textLight.withValues(alpha: 0.5),
                        ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
      bottomNavigationBar: FlashBottomNav(location: location),
    );
  }

  void _handlePrev(WidgetRef ref, int total) {
    final current = ref.read(currentCardIndexProvider);
    ref.read(currentCardIndexProvider.notifier).state =
        (current - 1 + total) % total;
    ref.read(isCardFlippedProvider.notifier).state = false;
  }

  void _handleNext(WidgetRef ref, int total) {
    final current = ref.read(currentCardIndexProvider);
    ref.read(currentCardIndexProvider.notifier).state =
        (current + 1) % total;
    ref.read(isCardFlippedProvider.notifier).state = false;
  }

  void _toggleFlip(WidgetRef ref) {
    ref.read(isCardFlippedProvider.notifier).state =
        !ref.read(isCardFlippedProvider);
  }

  void _submitRating(
      WidgetRef ref, ApiCard card, ReviewRating rating, int total) {
    // Fire and forget — don't block navigation on network call
    CardService.submitReview(card.id, rating);
    _handleNext(ref, total);
  }

  Widget _arrowBtn({required IconData icon, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: AppColors.cardBg,
          shape: BoxShape.circle,
          border:
              Border.all(color: AppColors.accent.withValues(alpha: 0.2)),
        ),
        child: Icon(icon, color: AppColors.textLight, size: 20),
      ),
    );
  }

  Widget _ratingBtn(
    BuildContext context, {
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: 40,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: color.withValues(alpha: 0.4)),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
          ),
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    const shape = StadiumBorder();

    return GestureDetector(
      onTap: onTap,
      child: FrostedGlass(
        shape: shape,
        tintColor: isSelected
            ? AppColors.accent.withValues(alpha: 0.5)
            : AppColors.cardBg.withValues(alpha: 0.7),
        borderColor: isSelected
            ? AppColors.accent.withValues(alpha: 0.5)
            : AppColors.accent.withValues(alpha: 0.3),
        child: Container(
          padding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: isSelected
                      ? AppColors.textLight
                      : AppColors.textLight.withValues(alpha: 0.7),
                ),
          ),
        ),
      ),
    );
  }
}
