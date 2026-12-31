import '../models/lesson.dart';
import '../services/storage_service.dart';

abstract interface class ProgressRepository {
  int getXp();
  int getStreak();
  int getDailyGoalXp();
  int getTodayXp();
  Set<String> getCompletedLessonIds();
  Set<String> getSavedPhraseIds();
  List<PracticeRecord> getHistory();
  Future<void> recordLessonCompletion(PracticeRecord record);
  Future<void> toggleSavedPhrase(String phraseId);
  Future<void> setDailyGoalXp(int goal);
  Future<void> clearHistory();
}

class LocalProgressRepository implements ProgressRepository {
  final StorageService? _storage;

  const LocalProgressRepository(this._storage);

  @override
  int getXp() => _storage?.xp ?? 0;

  @override
  int getStreak() => _storage?.streak ?? 1;

  @override
  int getDailyGoalXp() => _storage?.dailyGoalXp ?? 50;

  @override
  int getTodayXp() => _storage?.todayXp ?? 0;

  @override
  Set<String> getCompletedLessonIds() => _storage?.completedLessonIds ?? {};

  @override
  Set<String> getSavedPhraseIds() => _storage?.savedPhraseIds ?? {};

  @override
  List<PracticeRecord> getHistory() => _storage?.history ?? [];

  @override
  Future<void> recordLessonCompletion(PracticeRecord record) async {
    await _storage?.recordLessonCompletion(record);
  }

  @override
  Future<void> toggleSavedPhrase(String phraseId) async {
    await _storage?.toggleSavedPhrase(phraseId);
  }

  @override
  Future<void> setDailyGoalXp(int goal) async {
    await _storage?.setDailyGoalXp(goal);
  }

  @override
  Future<void> clearHistory() async {
    await _storage?.clearHistory();
  }
}
