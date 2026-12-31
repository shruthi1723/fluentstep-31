import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../models/lesson.dart';
import '../providers/app_providers.dart';

class SlowSpeechScreen extends ConsumerStatefulWidget {
  const SlowSpeechScreen({super.key});

  @override
  ConsumerState<SlowSpeechScreen> createState() => _SlowSpeechScreenState();
}

class _SlowSpeechScreenState extends ConsumerState<SlowSpeechScreen> {
  static const _sentences = [
    'Take your time and let every word breathe naturally.',
    'Slow, steady speech helps your listener follow every idea.',
    'Pause gently between phrases to stay calm and relaxed.',
    'Clear rhythm matters far more than speaking quickly.',
  ];

  int _sentenceIndex = 0;
  int _wordIndex = -1;
  double _wpm = 70; // 40..120 words per minute
  int _reps = 0;
  int _elapsedSeconds = 0;
  bool _isRunning = false;

  bool _isRecording = false;
  bool _hasRecording = false;
  bool _isPlaying = false;
  int _recordSeconds = 0;

  Timer? _wordTimer;
  Timer? _clockTimer;
  Timer? _recordTimer;

  List<String> get _words => _sentences[_sentenceIndex].split(' ');

  void _cancelTimers() {
    _wordTimer?.cancel();
    _clockTimer?.cancel();
  }

  void _startOrPause() {
    if (_isRunning) {
      _cancelTimers();
      setState(() => _isRunning = false);
      return;
    }
    setState(() => _isRunning = true);
    final msPerWord = (60000 / _wpm).round().clamp(450, 1600);
    _wordTimer = Timer.periodic(Duration(milliseconds: msPerWord), (_) {
      if (!mounted) return;
      if (_wordIndex < _words.length - 1) {
        setState(() => _wordIndex++);
      } else {
        setState(() {
          _reps++;
          _wordIndex = 0;
        });
      }
    });
    _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _elapsedSeconds++);
    });
  }

  void _restart() {
    _cancelTimers();
    setState(() {
      _wordIndex = -1;
      _elapsedSeconds = 0;
      _isRunning = false;
    });
  }

  void _toggleRecord() {
    if (_isRecording) {
      _recordTimer?.cancel();
      setState(() {
        _isRecording = false;
        _hasRecording = true;
      });
      return;
    }
    setState(() {
      _isRecording = true;
      _hasRecording = false;
      _isPlaying = false;
      _recordSeconds = 0;
    });
    _recordTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _recordSeconds++);
    });
  }

  void _togglePlayback() {
    if (!_hasRecording) return;
    setState(() => _isPlaying = !_isPlaying);
    if (_isPlaying) {
      Future<void>.delayed(
        Duration(seconds: _recordSeconds.clamp(1, 5)),
        () {
          if (mounted) setState(() => _isPlaying = false);
        },
      );
    }
  }

  void _saveSession() {
    _cancelTimers();
    _recordTimer?.cancel();
    final lesson = Lesson(
      id: 'slow_speech',
      title: 'Slow-Speech Exercise',
      category: 'Pacing',
      level: '${_wpm.round()} WPM',
      description: 'Guided slow-speech pacing practice',
      xpReward: 35,
      durationMinutes: (_elapsedSeconds / 60).ceil().clamp(1, 30),
      phrases: const [],
    );
    ref.read(progressProvider.notifier).recordLessonCompletion(
          lesson: lesson,
          score: _reps.clamp(1, 10),
          total: 10,
        );
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Slow-Speech session saved ($_reps reps • ${_wpm.round()} WPM • +35 XP).',
        ),
      ),
    );
    Navigator.of(context).maybePop();
  }

  @override
  void dispose() {
    _cancelTimers();
    _recordTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final words = _words;
    final progress = words.isEmpty
        ? 0.0
        : ((_wordIndex + 1) / words.length).clamp(0.0, 1.0);
    final mins = (_elapsedSeconds ~/ 60).toString().padLeft(2, '0');
    final secs = (_elapsedSeconds % 60).toString().padLeft(2, '0');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Slow-Speech Practice'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Text(
                '$mins:$secs',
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
                        'Sentence ${_sentenceIndex + 1}/${_sentences.length}',
                        style: Theme.of(context)
                            .textTheme
                            .labelLarge
                            ?.copyWith(color: scheme.onSurfaceVariant),
                      ),
                      Chip(
                        label: Text('$_reps reps'),
                        side: BorderSide.none,
                        backgroundColor: scheme.secondaryContainer,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // Visual pacing indicator
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 8,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Wrap(
                    spacing: 6,
                    runSpacing: 8,
                    children: List.generate(words.length, (i) {
                      final active = i == _wordIndex;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 160),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: active
                              ? scheme.primaryContainer
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          words[i],
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight:
                                active ? FontWeight.w700 : FontWeight.w400,
                            color: active ? scheme.primary : scheme.onSurface,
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
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton.filledTonal(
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
                onPressed: _startOrPause,
                icon: Icon(
                  _isRunning ? Icons.pause_rounded : Icons.play_arrow_rounded,
                ),
                label: Text(_isRunning ? 'Pause' : 'Start Pacing'),
              ),
              const SizedBox(width: 12),
              IconButton.filledTonal(
                onPressed: _sentenceIndex < _sentences.length - 1
                    ? () => setState(() {
                          _sentenceIndex++;
                          _wordIndex = -1;
                        })
                    : null,
                icon: const Icon(Icons.skip_next_rounded),
              ),
              const SizedBox(width: 8),
              IconButton(
                onPressed: _restart,
                icon: const Icon(Icons.replay_rounded),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Pacing Speed'),
                      Text('${_wpm.round()} WPM'),
                    ],
                  ),
                  Slider(
                    value: _wpm,
                    min: 40,
                    max: 120,
                    divisions: 8,
                    onChanged: (v) {
                      setState(() => _wpm = v);
                      if (_isRunning) {
                        _cancelTimers();
                        _isRunning = false;
                        _startOrPause();
                      }
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  FilledButton.tonalIcon(
                    onPressed: _toggleRecord,
                    icon: Icon(
                      _isRecording
                          ? Icons.stop_circle_outlined
                          : Icons.mic_none_rounded,
                    ),
                    label: Text(
                      _isRecording ? 'Stop (${_recordSeconds}s)' : 'Record',
                    ),
                  ),
                  const SizedBox(width: 10),
                  OutlinedButton.icon(
                    onPressed: _hasRecording ? _togglePlayback : null,
                    icon: Icon(
                      _isPlaying
                          ? Icons.pause_rounded
                          : Icons.play_arrow_rounded,
                    ),
                    label: Text(_isPlaying ? 'Playing…' : 'Playback'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
            ),
            onPressed: _saveSession,
            icon: const Icon(Icons.check_rounded),
            label: Text('Save Summary ($_reps reps • +35 XP)'),
          ),
        ],
      ),
    );
  }
}
