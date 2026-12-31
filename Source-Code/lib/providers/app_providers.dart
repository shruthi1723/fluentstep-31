import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/lesson.dart';
import '../repositories/lesson_repository.dart';
import '../repositories/progress_repository.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';

/// Overridden at app startup in `main.dart` once `StorageService.init()` completes.
/// Defaults to `null` so widget tests run cleanly without platform channels.
final storageServiceProvider = Provider<StorageService?>((ref) => null);

final lessonRepositoryProvider = Provider<LessonRepository>(
  (ref) => const LocalLessonRepository(),
);

final progressRepositoryProvider = Provider<ProgressRepository>(
  (ref) => LocalProgressRepository(ref.watch(storageServiceProvider)),
);

final lessonsProvider = Provider<List<Lesson>>(
  (ref) => ref.watch(lessonRepositoryProvider).getAllLessons(),
);

final themeVariantProvider =
    NotifierProvider<ThemeVariantNotifier, AppThemeVariant>(
  ThemeVariantNotifier.new,
);

class ThemeVariantNotifier extends Notifier<AppThemeVariant> {
  @override
  AppThemeVariant build() => AppThemeVariant.system;

  void setVariant(AppThemeVariant variant) => state = variant;
}

final fontScaleProvider = NotifierProvider<FontScaleNotifier, double>(
  FontScaleNotifier.new,
);

class FontScaleNotifier extends Notifier<double> {
  @override
  double build() => 1.0;

  void setScale(double scale) => state = scale.clamp(0.85, 1.3);
}

final notificationsEnabledProvider =
    NotifierProvider<NotificationsEnabledNotifier, bool>(
  NotificationsEnabledNotifier.new,
);

class NotificationsEnabledNotifier extends Notifier<bool> {
  @override
  bool build() => true;

  void toggle(bool value) => state = value;
}

final privacyOfflineOnlyProvider =
    NotifierProvider<PrivacyOfflineOnlyNotifier, bool>(
  PrivacyOfflineOnlyNotifier.new,
);

class PrivacyOfflineOnlyNotifier extends Notifier<bool> {
  @override
  bool build() => true;

  void toggle(bool value) => state = value;
}

final onboardingCompletedProvider =
    NotifierProvider<OnboardingCompletedNotifier, bool>(
  OnboardingCompletedNotifier.new,
);

class OnboardingCompletedNotifier extends Notifier<bool> {
  @override
  bool build() =>
      ref.watch(storageServiceProvider)?.hasCompletedOnboarding ?? false;

  Future<void> complete() async {
    await ref.read(storageServiceProvider)?.setOnboardingCompleted(true);
    state = true;
  }
}

final activeLessonProvider = NotifierProvider<ActiveLessonNotifier, Lesson>(
  ActiveLessonNotifier.new,
);

class ActiveLessonNotifier extends Notifier<Lesson> {
  @override
  Lesson build() => ref.watch(lessonsProvider).first;

  void select(Lesson lesson) => state = lesson;
}

class ProgressState {
  final int xp;
  final int streak;
  final int dailyGoalXp;
  final Set<String> completedLessonIds;
  final Set<String> savedPhraseIds;
  final List<PracticeRecord> history;
  final String? errorMessage;

  const ProgressState({
    required this.xp,
    required this.streak,
    required this.dailyGoalXp,
    required this.completedLessonIds,
    required this.savedPhraseIds,
    required this.history,
    this.errorMessage,
  });

  int get todayXp {
    final now = DateTime.now();
    return history
        .where(
          (r) =>
              r.completedAt.year == now.year &&
              r.completedAt.month == now.month &&
              r.completedAt.day == now.day,
        )
        .fold(0, (sum, r) => sum + r.xpEarned);
  }

  ProgressState copyWith({
    int? xp,
    int? streak,
    int? dailyGoalXp,
    Set<String>? completedLessonIds,
    Set<String>? savedPhraseIds,
    List<PracticeRecord>? history,
    String? errorMessage,
  }) {
    return ProgressState(
      xp: xp ?? this.xp,
      streak: streak ?? this.streak,
      dailyGoalXp: dailyGoalXp ?? this.dailyGoalXp,
      completedLessonIds: completedLessonIds ?? this.completedLessonIds,
      savedPhraseIds: savedPhraseIds ?? this.savedPhraseIds,
      history: history ?? this.history,
      errorMessage: errorMessage,
    );
  }
}

final progressProvider = NotifierProvider<ProgressNotifier, ProgressState>(
  ProgressNotifier.new,
);

class ProgressNotifier extends Notifier<ProgressState> {
  @override
  ProgressState build() {
    final repo = ref.watch(progressRepositoryProvider);
    return ProgressState(
      xp: repo.getXp(),
      streak: repo.getStreak(),
      dailyGoalXp: repo.getDailyGoalXp(),
      completedLessonIds: repo.getCompletedLessonIds(),
      savedPhraseIds: repo.getSavedPhraseIds(),
      history: repo.getHistory(),
    );
  }

  Future<void> recordLessonCompletion({
    required Lesson lesson,
    required int score,
    required int total,
  }) async {
    final record = PracticeRecord(
      lessonId: lesson.id,
      lessonTitle: lesson.title,
      score: score,
      total: total,
      xpEarned: lesson.xpReward,
      completedAt: DateTime.now(),
    );

    try {
      final repo = ref.read(progressRepositoryProvider);
      await repo.recordLessonCompletion(record);
      state = state.copyWith(
        xp: state.xp + record.xpEarned,
        completedLessonIds: {...state.completedLessonIds, record.lessonId},
        history: [record, ...state.history],
      );
    } catch (e) {
      state = state.copyWith(errorMessage: 'Failed to save progress: $e');
    }
  }

  Future<void> toggleSavedPhrase(String phraseId) async {
    try {
      final repo = ref.read(progressRepositoryProvider);
      await repo.toggleSavedPhrase(phraseId);
      final next = {...state.savedPhraseIds};
      if (next.contains(phraseId)) {
        next.remove(phraseId);
      } else {
        next.add(phraseId);
      }
      state = state.copyWith(savedPhraseIds: next);
    } catch (e) {
      state = state.copyWith(errorMessage: 'Failed to update bookmark: $e');
    }
  }

  Future<void> setDailyGoalXp(int goal) async {
    try {
      final repo = ref.read(progressRepositoryProvider);
      await repo.setDailyGoalXp(goal);
      state = state.copyWith(dailyGoalXp: goal);
    } catch (e) {
      state = state.copyWith(errorMessage: 'Failed to update daily goal: $e');
    }
  }

  Future<void> clearHistory() async {
    try {
      final repo = ref.read(progressRepositoryProvider);
      await repo.clearHistory();
      state = state.copyWith(
        xp: 0,
        completedLessonIds: {},
        history: [],
      );
    } catch (e) {
      state = state.copyWith(errorMessage: 'Failed to clear history: $e');
    }
  }
}

final savedPhrasesProvider = Provider<List<PhraseItem>>((ref) {
  final savedIds = ref.watch(progressProvider).savedPhraseIds;
  final allPhrases = ref.watch(lessonRepositoryProvider).getAllPhrases();
  return allPhrases.where((p) => savedIds.contains(p.id)).toList();
});
