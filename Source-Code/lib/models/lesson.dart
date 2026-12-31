class PhraseItem {
  final String id;
  final String phrase;
  final String pronunciation;
  final String meaning;
  final String example;
  final String quizQuestion;
  final List<String> quizOptions;
  final int correctOptionIndex;

  const PhraseItem({
    required this.id,
    required this.phrase,
    required this.pronunciation,
    required this.meaning,
    required this.example,
    required this.quizQuestion,
    required this.quizOptions,
    required this.correctOptionIndex,
  });
}

class Lesson {
  final String id;
  final String title;
  final String category;
  final String level;
  final String description;
  final int xpReward;
  final int durationMinutes;
  final List<PhraseItem> phrases;

  const Lesson({
    required this.id,
    required this.title,
    required this.category,
    required this.level,
    required this.description,
    required this.xpReward,
    required this.durationMinutes,
    required this.phrases,
  });
}

class PracticeRecord {
  final String lessonId;
  final String lessonTitle;
  final int score;
  final int total;
  final int xpEarned;
  final DateTime completedAt;

  const PracticeRecord({
    required this.lessonId,
    required this.lessonTitle,
    required this.score,
    required this.total,
    required this.xpEarned,
    required this.completedAt,
  });

  Map<String, dynamic> toJson() => {
        'lessonId': lessonId,
        'lessonTitle': lessonTitle,
        'score': score,
        'total': total,
        'xpEarned': xpEarned,
        'completedAt': completedAt.toIso8601String(),
      };

  factory PracticeRecord.fromJson(Map<String, dynamic> json) => PracticeRecord(
        lessonId: json['lessonId'] as String? ?? '',
        lessonTitle: json['lessonTitle'] as String? ?? 'Lesson',
        score: json['score'] as int? ?? 0,
        total: json['total'] as int? ?? 1,
        xpEarned: json['xpEarned'] as int? ?? 0,
        completedAt: DateTime.tryParse(json['completedAt'] as String? ?? '') ??
            DateTime.now(),
      );
}
