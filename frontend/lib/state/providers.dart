import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod/legacy.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/card_service.dart';
import '../services/module_service.dart';

// ── UI state ─────────────────────────────────────────────────────────────────

final userNameProvider = StateProvider<String>((ref) => '');
final userIdProvider = StateProvider<String?>((ref) => null);
final selectedModuleProvider = StateProvider<String?>((ref) => null);
final selectedLessonProvider = StateProvider<String?>((ref) => null);
final currentCardIndexProvider = StateProvider<int>((ref) => 0);
final isCardFlippedProvider = StateProvider<bool>((ref) => false);
final expandedModulesProvider = StateProvider<Set<String>>((ref) => {});
final chatModuleExpandedProvider = StateProvider<bool>((ref) => false);
final selectedSubtopicProvider = StateProvider<String?>((ref) => null);
final leaderboardModuleProvider = StateProvider<String>((ref) => 'All Modules');
final selectedTopicProvider = StateProvider<String?>((ref) => null);

// ── Persistence helpers ───────────────────────────────────────────────────────

Future<void> persistUserId(String id) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString('flashboard_user_id', id);
}

Future<String?> loadPersistedUserId() async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getString('flashboard_user_id');
}

// ── Async data providers ──────────────────────────────────────────────────────

/// Modules for the current user.
final modulesProvider = FutureProvider.family<List<ApiModule>, String>(
  (ref, userId) => ModuleService.getByUser(userId),
);

/// Lectures (with topics) for a given module.
final lecturesProvider = FutureProvider.family<List<ApiLecture>, String>(
  (ref, moduleId) => ModuleService.getLectures(moduleId),
);

/// All cards for a given module.
final cardsProvider = FutureProvider.family<List<ApiCard>, String>(
  (ref, moduleId) => CardService.getByModule(moduleId),
);

/// Today's review queue, optionally scoped to a module.
/// Pass `'$userId|$moduleId'` or just `'$userId'`.
final reviewQueueProvider = FutureProvider.family<List<ApiCard>, String>(
  (ref, key) {
    final parts = key.split('|');
    final userId = parts[0];
    final moduleId = parts.length > 1 ? parts[1] : null;
    return CardService.getReviewQueue(userId, moduleId: moduleId);
  },
);
