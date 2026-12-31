import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/reading_passages.dart';
import '../models/lesson.dart';
import '../providers/app_providers.dart';

class ReadingScreen extends ConsumerStatefulWidget {
  const ReadingScreen({super.key});

  @override
  ConsumerState<ReadingScreen> createState() => _ReadingScreenState();
}

class _ReadingScreenState extends ConsumerState<ReadingScreen> {
  ReadingPassage _passage = kReadingPassages.first;
  int _sentenceIndex = 0;
  int _wordIndex = -1;
  double _speed = 1.0;
  double _fontSize = 20.0;
  int _elapsedSeconds = 0;
  bool _isRunning = false;
  bool _isCompleted = false;

  Timer? _wordTimer;
  Timer? _clockTimer;

  List<String> get _currentWords =>
      _passage.sentences[_sentenceIndex].trim().split(RegExp(r'\s+'));

  void _cancelTimers() {
    _wordTimer?.cancel();
    _clockTimer?.cancel();
  }

  void _startOrResume() {
    if (_isCompleted) return;
    _cancelTimers();
    setState(() => _isRunning = true);

    final intervalMs = (550 / _speed).round().clamp(180, 1200);
    _wordTimer = Timer.periodic(Duration(milliseconds: intervalMs), (_) {
      if (!mounted) return;
      final words = _currentWords;
      if (_wordIndex < words.length - 1) {
        setState(() => _wordIndex++);
      } else if (_sentenceIndex < _passage.sentences.length - 1) {
        setState(() {
          _sentenceIndex++;
          _wordIndex = 0;
        });
      } else {
        _finishReading();
      }
    });

    _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _elapsedSeconds++);
    });
  }

  void _pause() {
    _cancelTimers();
    setState(() => _isRunning = false);
  }

  void _restart() {
    _cancelTimers();
    setState(() {
      _sentenceIndex = 0;
      _wordIndex = -1;
      _elapsedSeconds = 0;
      _isRunning = false;
      _isCompleted = false;
    });
  }

  void _finishReading() {
    _cancelTimers();
    setState(() {
      _isRunning = false;
      _isCompleted = true;
    });
    final lesson = Lesson(
      id: _passage.id,
      title: 'Reading: ${_passage.title}',
      category: _passage.category,
      level: _passage.level,
      description: 'Guided reading session',
      xpReward: 30,
      durationMinutes: (_elapsedSeconds / 60).ceil().clamp(1, 30),
      phrases: const [],
    );
    ref.read(progressProvider.notifier).recordLessonCompletion(
          lesson: lesson,
          score: _passage.sentences.length,
          total: _passage.sentences.length,
        );
  }

  void _selectPassage(ReadingPassage passage) {
    _cancelTimers();
    setState(() {
      _passage = passage;
      _sentenceIndex = 0;
      _wordIndex = -1;
      _elapsedSeconds = 0;
      _isRunning = false;
      _isCompleted = false;
    });
  }

  void _changeSpeed(double value) {
    setState(() => _speed = value);
    if (_isRunning) _startOrResume();
  }

  @override
  void dispose() {
    _cancelTimers();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final words = _currentWords;
    final minutes = (_elapsedSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (_elapsedSeconds % 60).toString().padLeft(2, '0');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Guided Reading'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Text(
                '$minutes:$seconds',
                style: Theme.of(context)
                    .textTheme
                    .titleSmall
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          // Level / Passage Selector
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: kReadingPassages.map((p) {
                final selected = p.id == _passage.id;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text('${p.level} • ${p.category}'),
                    selected: selected,
                    onSelected: (_) => _selectPassage(p),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 16),

          if (_isCompleted)
            Card(
              color: scheme.primaryContainer,
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    Icon(
                      Icons.check_circle_rounded,
                      size: 56,
                      color: scheme.primary,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Reading Complete!',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${_passage.wordCount} words • $minutes:$seconds • ${_speed.toStringAsFixed(1)}× speed • +30 XP saved',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 18),
                    FilledButton.icon(
                      onPressed: _restart,
                      icon: const Icon(Icons.replay_rounded),
                      label: const Text('Read Again'),
                    ),
                  ],
                ),
              ),
            )
          else ...[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _passage.title,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        Text(
                          '${_sentenceIndex + 1}/${_passage.sentences.length}',
                          style: Theme.of(context)
                              .textTheme
                              .labelMedium
                              ?.copyWith(color: scheme.onSurfaceVariant),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 6,
                      runSpacing: 8,
                      children: List.generate(words.length, (i) {
                        final isHighlighted = i == _wordIndex;
                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 140),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: isHighlighted
                                ? scheme.primaryContainer
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            words[i],
                            style: TextStyle(
                              fontSize: _fontSize,
                              fontWeight: isHighlighted
                                  ? FontWeight.w700
                                  : FontWeight.w400,
                              color: isHighlighted
                                  ? scheme.primary
                                  : scheme.onSurface,
                            ),
                          ),
                        );
                      }),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),

            // Playback & Sentence Navigation Controls
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton.filledTonal(
                  tooltip: 'Previous sentence',
                  onPressed: _sentenceIndex > 0
                      ? () => setState(() {
                            _sentenceIndex--;
                            _wordIndex = -1;
                          })
                      : null,
                  icon: const Icon(Icons.skip_previous_rounded),
                ),
                const SizedBox(width: 12),
                FilledButton.icon(
                  onPressed: _isRunning ? _pause : _startOrResume,
                  icon: Icon(
                    _isRunning ? Icons.pause_rounded : Icons.play_arrow_rounded,
                  ),
                  label: Text(
                    _isRunning
                        ? 'Pause'
                        : (_wordIndex >= 0 || _sentenceIndex > 0
                            ? 'Resume'
                            : 'Start'),
                  ),
                ),
                const SizedBox(width: 12),
                IconButton.filledTonal(
                  tooltip: 'Next sentence',
                  onPressed: _sentenceIndex < _passage.sentences.length - 1
                      ? () => setState(() {
                            _sentenceIndex++;
                            _wordIndex = -1;
                          })
                      : null,
                  icon: const Icon(Icons.skip_next_rounded),
                ),
                const SizedBox(width: 8),
                IconButton(
                  tooltip: 'Restart',
                  onPressed: _restart,
                  icon: const Icon(Icons.replay_rounded),
                ),
              ],
            ),
            const SizedBox(height: 18),

            // Speed & Font Size Adjustments
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Reading Speed'),
                        Text('${_speed.toStringAsFixed(1)}×'),
                      ],
                    ),
                    Slider(
                      value: _speed,
                      min: 0.5,
                      max: 2.0,
                      divisions: 6,
                      onChanged: _changeSpeed,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Font Size'),
                        Text('${_fontSize.round()} px'),
                      ],
                    ),
                    Slider(
                      value: _fontSize,
                      min: 16,
                      max: 26,
                      divisions: 5,
                      onChanged: (v) => setState(() => _fontSize = v),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
