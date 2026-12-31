import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../models/lesson.dart';
import '../providers/app_providers.dart';

class PracticeScreen extends ConsumerStatefulWidget {
  const PracticeScreen({super.key});

  @override
  ConsumerState<PracticeScreen> createState() => _PracticeScreenState();
}

class _PracticeScreenState extends ConsumerState<PracticeScreen> {
  String? _lastLessonId;
  int _index = 0;
  bool _showMeaning = true;
  int? _selectedOption;
  int _correctCount = 0;
  bool _completed = false;

  void _reset() {
    setState(() {
      _index = 0;
      _showMeaning = true;
      _selectedOption = null;
      _correctCount = 0;
      _completed = false;
    });
  }

  void _selectAnswer(PhraseItem phrase, int optionIndex) {
    if (_selectedOption != null) return;
    setState(() {
      _selectedOption = optionIndex;
      if (optionIndex == phrase.correctOptionIndex) _correctCount++;
    });
  }

  void _next(Lesson lesson) {
    if (_index < lesson.phrases.length - 1) {
      setState(() {
        _index++;
        _showMeaning = true;
        _selectedOption = null;
      });
    } else {
      setState(() => _completed = true);
      ref.read(progressProvider.notifier).recordLessonCompletion(
            lesson: lesson,
            score: _correctCount,
            total: lesson.phrases.length,
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final lesson = ref.watch(activeLessonProvider);
    final savedPhraseIds = ref.watch(progressProvider).savedPhraseIds;

    if (_lastLessonId != lesson.id) {
      _lastLessonId = lesson.id;
      _index = 0;
      _showMeaning = true;
      _selectedOption = null;
      _correctCount = 0;
      _completed = false;
    }

    if (_completed) {
      return Scaffold(
        appBar: AppBar(title: Text(lesson.title)),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.celebration_rounded,
                        size: 64, color: scheme.primary),
                    const SizedBox(height: 16),
                    Text(
                      'Step Complete!',
                      style: Theme.of(context)
                          .textTheme
                          .headlineSmall
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'You scored $_correctCount / ${lesson.phrases.length} and earned +${lesson.xpReward} XP.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context)
                          .textTheme
                          .bodyLarge
                          ?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                    const SizedBox(height: 24),
                    FilledButton.icon(
                      onPressed: _reset,
                      icon: const Icon(Icons.replay_rounded),
                      label: const Text('Practice Again'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    final phrase = lesson.phrases[_index];
    final isSaved = savedPhraseIds.contains(phrase.id);
    final progress = (_index + 1) / lesson.phrases.length;

    return Scaffold(
      appBar: AppBar(
        title: Text(lesson.title),
        actions: [
          IconButton(
            tooltip: isSaved ? 'Remove bookmark' : 'Save phrase',
            icon: Icon(
              isSaved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
            ),
            onPressed: () => ref
                .read(progressProvider.notifier)
                .toggleSavedPhrase(phrase.id),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(value: progress, minHeight: 8),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                '${_index + 1}/${lesson.phrases.length}',
                style: Theme.of(context).textTheme.labelLarge,
              ),
            ],
          ),
          const SizedBox(height: 20),
          Card(
            color: scheme.primaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'KEY PHRASE',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          letterSpacing: 1.2,
                          color:
                              scheme.onPrimaryContainer.withValues(alpha: 0.75),
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    phrase.phrase,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: scheme.onPrimaryContainer,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '/${phrase.pronunciation}/',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontStyle: FontStyle.italic,
                          color:
                              scheme.onPrimaryContainer.withValues(alpha: 0.85),
                        ),
                  ),
                  const SizedBox(height: 12),
                  TextButton.icon(
                    onPressed: () =>
                        setState(() => _showMeaning = !_showMeaning),
                    icon: Icon(
                      _showMeaning
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                    ),
                    label: Text(_showMeaning ? 'Hide meaning' : 'Show meaning'),
                  ),
                  if (_showMeaning) ...[
                    const SizedBox(height: 4),
                    Text(
                      phrase.meaning,
                      style: Theme.of(context)
                          .textTheme
                          .bodyMedium
                          ?.copyWith(color: scheme.onPrimaryContainer),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: scheme.surface.withValues(alpha: 0.65),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.format_quote_rounded,
                            size: 18,
                            color: scheme.primary,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              phrase.example,
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Quick Check',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          Text(
            phrase.quizQuestion,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: 12),
          ...List.generate(phrase.quizOptions.length, (i) {
            final isSelected = _selectedOption == i;
            final isCorrect = i == phrase.correctOptionIndex;
            Color? bg;
            if (_selectedOption != null) {
              if (isCorrect) {
                bg = Colors.green.withValues(alpha: 0.16);
              } else if (isSelected) {
                bg = Colors.red.withValues(alpha: 0.16);
              }
            }
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Card(
                color: bg,
                child: ListTile(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  title: Text(phrase.quizOptions[i]),
                  leading: Icon(
                    _selectedOption == null
                        ? Icons.radio_button_unchecked_rounded
                        : isCorrect
                            ? Icons.check_circle_rounded
                            : isSelected
                                ? Icons.cancel_rounded
                                : Icons.radio_button_unchecked_rounded,
                    color: _selectedOption == null
                        ? scheme.onSurfaceVariant
                        : isCorrect
                            ? Colors.green
                            : isSelected
                                ? Colors.red
                                : scheme.onSurfaceVariant,
                  ),
                  onTap: () => _selectAnswer(phrase, i),
                ),
              ),
            );
          }),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: _selectedOption != null ? () => _next(lesson) : null,
              child: Text(
                _index < lesson.phrases.length - 1
                    ? 'Next Phrase'
                    : 'Finish Lesson',
              ),
            ),
          ),
        ],
      ),
    );
  }
}
