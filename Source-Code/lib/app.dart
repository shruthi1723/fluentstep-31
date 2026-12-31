import 'package:material_ui/material_ui.dart';

import 'data/lessons_data.dart';
import 'models/lesson.dart';
import 'screens/guide_screen.dart';
import 'screens/home_screen.dart';
import 'screens/practice_screen.dart';
import 'screens/progress_screen.dart';
import 'services/storage_service.dart';
import 'theme/app_theme.dart';

class FluentStepsApp extends StatefulWidget {
  final StorageService? storage;

  const FluentStepsApp({super.key, this.storage});

  @override
  State<FluentStepsApp> createState() => _FluentStepsAppState();
}

class _FluentStepsAppState extends State<FluentStepsApp> {
  ThemeMode _themeMode = ThemeMode.system;
  int _selectedIndex = 0;
  Lesson _activeLesson = kCuratedLessons.first;

  int _xp = 0;
  int _streak = 1;
  int _dailyGoalXp = 50;
  Set<String> _completedLessonIds = {};
  Set<String> _savedPhraseIds = {};
  List<PracticeRecord> _history = [];

  @override
  void initState() {
    super.initState();
    _loadFromStorage();
  }

  void _loadFromStorage() {
    final s = widget.storage;
    if (s == null) return;
    _xp = s.xp;
    _streak = s.streak;
    _dailyGoalXp = s.dailyGoalXp;
    _completedLessonIds = s.completedLessonIds;
    _savedPhraseIds = s.savedPhraseIds;
    _history = s.history;
  }

  int get _todayXp {
    final now = DateTime.now();
    return _history
        .where(
          (r) =>
              r.completedAt.year == now.year &&
              r.completedAt.month == now.month &&
              r.completedAt.day == now.day,
        )
        .fold(0, (sum, r) => sum + r.xpEarned);
  }

  List<PhraseItem> get _savedPhrases {
    final all = kCuratedLessons.expand((l) => l.phrases);
    return all.where((p) => _savedPhraseIds.contains(p.id)).toList();
  }

  Future<void> _handleLessonFinished(int score, int total) async {
    final record = PracticeRecord(
      lessonId: _activeLesson.id,
      lessonTitle: _activeLesson.title,
      score: score,
      total: total,
      xpEarned: _activeLesson.xpReward,
      completedAt: DateTime.now(),
    );
    await widget.storage?.recordLessonCompletion(record);
    setState(() {
      if (widget.storage != null) {
        _loadFromStorage();
      } else {
        _xp += record.xpEarned;
        _completedLessonIds = {..._completedLessonIds, record.lessonId};
        _history = [record, ..._history];
      }
    });
  }

  Future<void> _handleToggleSavePhrase(String phraseId) async {
    await widget.storage?.toggleSavedPhrase(phraseId);
    setState(() {
      if (widget.storage != null) {
        _savedPhraseIds = widget.storage!.savedPhraseIds;
      } else {
        final next = {..._savedPhraseIds};
        if (next.contains(phraseId)) {
          next.remove(phraseId);
        } else {
          next.add(phraseId);
        }
        _savedPhraseIds = next;
      }
    });
  }

  Future<void> _handleClearHistory() async {
    await widget.storage?.clearHistory();
    setState(() {
      _history = [];
      _completedLessonIds = {};
      _xp = 0;
    });
  }

  Future<void> _handleDailyGoalChanged(int goal) async {
    await widget.storage?.setDailyGoalXp(goal);
    setState(() => _dailyGoalXp = goal);
  }

  @override
  Widget build(BuildContext context) {
    final destinations = <Widget>[
      HomeScreen(
        lessons: kCuratedLessons,
        completedLessonIds: _completedLessonIds,
        xp: _xp,
        todayXp: _todayXp,
        dailyGoalXp: _dailyGoalXp,
        streak: _streak,
        onStartLesson: (lesson) => setState(() {
          _activeLesson = lesson;
          _selectedIndex = 1;
        }),
      ),
      PracticeScreen(
        lesson: _activeLesson,
        savedPhraseIds: _savedPhraseIds,
        onToggleSavePhrase: _handleToggleSavePhrase,
        onLessonFinished: _handleLessonFinished,
      ),
      ProgressScreen(
        xp: _xp,
        streak: _streak,
        history: _history,
        savedPhrases: _savedPhrases,
        onClearHistory: _handleClearHistory,
      ),
      GuideScreen(
        themeMode: _themeMode,
        onThemeModeChanged: (mode) => setState(() => _themeMode = mode),
        dailyGoalXp: _dailyGoalXp,
        onDailyGoalChanged: _handleDailyGoalChanged,
      ),
    ];

    return MaterialApp(
      title: 'FluentSteps',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: _themeMode,
      home: Scaffold(
        body: IndexedStack(index: _selectedIndex, children: destinations),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _selectedIndex,
          onDestinationSelected: (index) => setState(() => _selectedIndex = index),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Home'),
            NavigationDestination(icon: Icon(Icons.play_lesson_outlined), selectedIcon: Icon(Icons.play_lesson), label: 'Practice'),
            NavigationDestination(icon: Icon(Icons.insights_outlined), selectedIcon: Icon(Icons.insights), label: 'Progress'),
            NavigationDestination(icon: Icon(Icons.menu_book_outlined), selectedIcon: Icon(Icons.menu_book), label: 'Guide'),
          ],
        ),
      ),
    );
  }
}
