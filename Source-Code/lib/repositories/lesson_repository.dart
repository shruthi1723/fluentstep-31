import '../data/lessons_data.dart';
import '../models/lesson.dart';

abstract interface class LessonRepository {
  List<Lesson> getAllLessons();
  Lesson? getLessonById(String id);
  List<PhraseItem> getAllPhrases();
}

class LocalLessonRepository implements LessonRepository {
  const LocalLessonRepository();

  @override
  List<Lesson> getAllLessons() => kCuratedLessons;

  @override
  Lesson? getLessonById(String id) {
    for (final lesson in kCuratedLessons) {
      if (lesson.id == id) return lesson;
    }
    return null;
  }

  @override
  List<PhraseItem> getAllPhrases() =>
      kCuratedLessons.expand((lesson) => lesson.phrases).toList();
}
