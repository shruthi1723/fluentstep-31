import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../models/lesson.dart';
import '../providers/app_providers.dart';
import '../theme/app_theme.dart';

class EasyOnsetScreen extends ConsumerStatefulWidget {
  const EasyOnsetScreen({super.key});

  @override
  ConsumerState<EasyOnsetScreen> createState() => _EasyOnsetScreenState();
}

class _EasyOnsetScreenState extends ConsumerState<EasyOnsetScreen> {
  static const _exampleWords = [
    'Easy',
    'Open',
    'Apple',
    'Always',
    'Evening',
    'Again',
  ];

  static const _exampleSentences = [
    'Easy does it—take a calm breath before speaking.',
    'Always start the first sound softly and gently.',
    'Open your voice smoothly without forcing the air.',
  ];

  int _step = 0; // 0: Breath, 1: Voice, 2: Words, 3: Sentences
  int _reps = 0;
  bool _isBreathing = false;
  int _breathPhase = 0; // 0: Inhale (4s), 1: Hold (2s), 2: Exhale (4s)
  int _breathSeconds = 4;
  Timer? _breathTimer;

  bool _isRecording = false;
  bool _hasRecording = false;
  bool _isPlaying = false;
  int _recordSeconds = 0;
  Timer? _recordTimer;

  String get _breathLabel => switch (_breathPhase) {
        0 => 'Inhale gently',
        1 => 'Hold softly',
        _ => 'Exhale & relax',
      };

  void _toggleBreathing() {
    if (_isBreathing) {
      _breathTimer?.cancel();
      setState(() => _isBreathing = false);
      return;
    }
    setState(() {
      _isBreathing = true;
      _breathPhase = 0;
      _breathSeconds = 4;
    });
    _breathTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {
        if (_breathSeconds > 1) {
          _breathSeconds--;
        } else {
          _breathPhase = (_breathPhase + 1) % 3;
          _breathSeconds = _breathPhase == 1 ? 2 : 4;
          if (_breathPhase == 0) _reps++;
        }
      });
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

  void _completeSession() {
    _breathTimer?.cancel();
    _recordTimer?.cancel();
    const lesson = Lesson(
      id: 'easy_onset',
      title: 'Easy-Onset Training',
      category: 'Fluency',
      level: 'Guided',
      description: 'Breathing & gentle voice initiation session',
      xpReward: 35,
      durationMinutes: 5,
      phrases: [],
    );
    ref.read(progressProvider.notifier).recordLessonCompletion(
          lesson: lesson,
          score: _reps.clamp(1, 10),
          total: 10,
        );
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Easy-Onset session saved! +35 XP earned.'),
      ),
    );
    Navigator.of(context).maybePop();
  }

  @override
  void dispose() {
    _breathTimer?.cancel();
    _recordTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final breathScale = _isBreathing ? (_breathPhase == 2 ? 0.8 : 1.08) : 0.92;

    return Scaffold(
      appBar: AppBar(title: const Text('Easy-Onset Training')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          // Step selector
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final (idx, label) in [
                  (0, '1. Breathing'),
                  (1, '2. Voice Onset'),
                  (2, '3. Words'),
                  (3, '4. Sentences'),
                ])
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(label),
                      selected: _step == idx,
                      onSelected: (_) => setState(() => _step = idx),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          if (_step == 0)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    AnimatedScale(
                      scale: breathScale,
                      duration: const Duration(milliseconds: 900),
                      curve: Curves.easeInOut,
                      child: Container(
                        width: 140,
                        height: 140,
                        decoration: BoxDecoration(
                          gradient: AppTheme.heroGradientLight,
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Text(
                            _isBreathing ? '$_breathSeconds' : 'Ready',
                            style: Theme.of(context)
                                .textTheme
                                .headlineSmall
                                ?.copyWith(color: AppTheme.deepIndigo),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      _isBreathing ? _breathLabel : 'Belly Breathing Guide',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Cycles completed: $_reps',
                      style: Theme.of(context)
                          .textTheme
                          .bodyMedium
                          ?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: _toggleBreathing,
                      icon: Icon(
                        _isBreathing
                            ? Icons.stop_rounded
                            : Icons.air_rounded,
                      ),
                      label: Text(
                        _isBreathing ? 'Stop Breathing' : 'Start Breathing',
                      ),
                    ),
                  ],
                ),
              ),
            )
          else if (_step == 1)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Gentle Voice Initiation',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      '• Start exhaling softly with a quiet "hhh" sound.\n'
                      '• Ease smoothly into an open vowel: "hhh-aaa", "hhh-ooo".\n'
                      '• Keep your throat and jaw relaxed—no hard push.',
                    ),
                    const SizedBox(height: 16),
                    FilledButton.tonalIcon(
                      onPressed: () => setState(() => _reps++),
                      icon: const Icon(Icons.add_rounded),
                      label: Text('Log Repetition ($_reps)'),
                    ),
                  ],
                ),
              ),
            )
          else if (_step == 2)
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: _exampleWords
                  .map(
                    (word) => ActionChip(
                      label: Text(
                        word,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      onPressed: () => setState(() => _reps++),
                    ),
                  )
                  .toList(),
            )
          else
            Column(
              children: _exampleSentences
                  .map(
                    (s) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Card(
                        child: ListTile(
                          title: Text(s),
                          trailing: IconButton(
                            tooltip: 'Mark practiced',
                            icon: const Icon(Icons.check_circle_outline),
                            onPressed: () => setState(() => _reps++),
                          ),
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),

          const SizedBox(height: 20),

          // Recording & Playback Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Practice Recording',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      FilledButton.tonalIcon(
                        onPressed: _toggleRecord,
                        icon: Icon(
                          _isRecording
                              ? Icons.stop_circle_outlined
                              : Icons.mic_none_rounded,
                        ),
                        label: Text(
                          _isRecording
                              ? 'Stop (${_recordSeconds}s)'
                              : 'Record',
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
            onPressed: _completeSession,
            icon: const Icon(Icons.check_rounded),
            label: Text('Complete Session ($_reps reps • +35 XP)'),
          ),
        ],
      ),
    );
  }
}
