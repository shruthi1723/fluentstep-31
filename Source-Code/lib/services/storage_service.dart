import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/lesson.dart';

class StorageService {
  static const _keyXp = 'fluent_xp';
  static const _keyStreak = 'fluent_streak';
  static const _keyDailyGoal = 'fluent_daily_goal';
  static const _keyCompletedLessons = 'fluent_completed_lessons';
  static const _keySavedPhrases = 'fluent_saved_phrases';
  static const _keyHistory = 'fluent_history';
  static const _keyLastPracticeDate = 'fluent_last_practice_date';
  static const _keyOnboardingCompleted = 'fluent_onboarding_completed';

  final SharedPreferences _prefs;

  StorageService(this._prefs);

  static Future<StorageService> init() async {
    final prefs = await SharedPreferences.getInstance();
    return StorageService(prefs);
  }

  int get xp => _prefs.getInt(_keyXp) ?? 0;
  int get streak => _prefs.getInt(_keyStreak) ?? 1;
  int get dailyGoalXp => _prefs.getInt(_keyDailyGoal) ?? 50;
  bool get hasCompletedOnboarding =>
      _prefs.getBool(_keyOnboardingCompleted) ?? false;

  Future<void> setOnboardingCompleted(bool value) async {
    await _prefs.setBool(_keyOnboardingCompleted, value);
  }

  Set<String> get completedLessonIds =>
      (_prefs.getStringList(_keyCompletedLessons) ?? []).toSet();

  Set<String> get savedPhraseIds =>
      (_prefs.getStringList(_keySavedPhrases) ?? []).toSet();

  List<PracticeRecord> get history {
    final raw = _prefs.getStringList(_keyHistory) ?? [];
    return raw
        .map((e) {
          try {
            return PracticeRecord.fromJson(
              jsonDecode(e) as Map<String, dynamic>,
            );
          } catch (_) {
            return null;
          }
        })
        .whereType<PracticeRecord>()
        .toList();
  }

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

  Future<void> recordLessonCompletion(PracticeRecord record) async {
    final newXp = xp + record.xpEarned;
    await _prefs.setInt(_keyXp, newXp);

    final completed = completedLessonIds..add(record.lessonId);
    await _prefs.setStringList(_keyCompletedLessons, completed.toList());

    final list = history..insert(0, record);
    final trimmed = list.take(50).map((e) => jsonEncode(e.toJson())).toList();
    await _prefs.setStringList(_keyHistory, trimmed);

    final todayStr = _dateKey(DateTime.now());
    final lastStr = _prefs.getString(_keyLastPracticeDate);
    if (lastStr != todayStr) {
      final yesterdayStr = _dateKey(
        DateTime.now().subtract(const Duration(days: 1)),
      );
      final nextStreak = (lastStr == yesterdayStr) ? streak + 1 : 1;
      await _prefs.setInt(_keyStreak, nextStreak);
      await _prefs.setString(_keyLastPracticeDate, todayStr);
    }
  }

  Future<void> toggleSavedPhrase(String phraseId) async {
    final saved = savedPhraseIds;
    if (saved.contains(phraseId)) {
      saved.remove(phraseId);
    } else {
      saved.add(phraseId);
    }
    await _prefs.setStringList(_keySavedPhrases, saved.toList());
  }

  Future<void> setDailyGoalXp(int goal) async {
    await _prefs.setInt(_keyDailyGoal, goal);
  }

  Future<void> clearHistory() async {
    await _prefs.remove(_keyHistory);
    await _prefs.remove(_keyCompletedLessons);
    await _prefs.setInt(_keyXp, 0);
  }

  String _dateKey(DateTime d) => '${d.year}-${d.month}-${d.day}';
}
