import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:permission_handler/permission_handler.dart';

class RecordingEntry {
  final String id;
  final String title;
  final int durationSeconds;
  final DateTime createdAt;
  final int selfRating; // 1..5
  final String note;

  const RecordingEntry({
    required this.id,
    required this.title,
    required this.durationSeconds,
    required this.createdAt,
    this.selfRating = 0,
    this.note = '',
  });

  RecordingEntry copyWith({int? selfRating, String? note}) => RecordingEntry(
        id: id,
        title: title,
        durationSeconds: durationSeconds,
        createdAt: createdAt,
        selfRating: selfRating ?? this.selfRating,
        note: note ?? this.note,
      );
}

class RecorderScreen extends StatefulWidget {
  const RecorderScreen({super.key});

  @override
  State<RecorderScreen> createState() => _RecorderScreenState();
}

class _RecorderScreenState extends State<RecorderScreen> {
  bool _isRecording = false;
  bool _isPaused = false;
  int _elapsedSeconds = 0;
  String? _playingId;
  String _permissionStatus = 'Microphone ready';

  final _rng = Random();
  List<double> _waveform = List<double>.filled(24, 0.18);
  final List<RecordingEntry> _recordings = [];

  Timer? _timer;
  Timer? _waveTimer;

  Future<bool> _ensureMicPermission() async {
    try {
      final status = await Permission.microphone.request();
      if (status.isGranted) {
        setState(() => _permissionStatus = 'Microphone permission granted');
        return true;
      }
      if (status.isPermanentlyDenied) {
        setState(
          () => _permissionStatus =
              'Microphone permanently denied — enable in Settings',
        );
        return false;
      }
      setState(() => _permissionStatus = 'Microphone permission denied');
      return false;
    } catch (_) {
      // On desktop/web test environments, proceed with simulated capture.
      setState(() => _permissionStatus = 'Local practice mode (simulated mic)');
      return true;
    }
  }

  void _startTimers() {
    _timer?.cancel();
    _waveTimer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _elapsedSeconds++);
    });
    _waveTimer = Timer.periodic(const Duration(milliseconds: 140), (_) {
      if (!mounted) return;
      setState(() {
        _waveform = List.generate(
          24,
          (_) => 0.15 + _rng.nextDouble() * 0.85,
        );
      });
    });
  }

  void _stopTimers() {
    _timer?.cancel();
    _waveTimer?.cancel();
  }

  Future<void> _start() async {
    final ok = await _ensureMicPermission();
    if (!ok || !mounted) return;
    setState(() {
      _isRecording = true;
      _isPaused = false;
      _elapsedSeconds = 0;
      _playingId = null;
    });
    _startTimers();
  }

  void _pauseOrResume() {
    if (!_isRecording) return;
    if (_isPaused) {
      setState(() => _isPaused = false);
      _startTimers();
    } else {
      _stopTimers();
      setState(() => _isPaused = true);
    }
  }

  void _stopAndSave() {
    _stopTimers();
    if (!_isRecording) return;
    final entry = RecordingEntry(
      id: 'rec_${DateTime.now().millisecondsSinceEpoch}',
      title: 'Practice Take ${_recordings.length + 1}',
      durationSeconds: _elapsedSeconds.clamp(1, 3600),
      createdAt: DateTime.now(),
    );
    setState(() {
      _isRecording = false;
      _isPaused = false;
      _elapsedSeconds = 0;
      _waveform = List<double>.filled(24, 0.18);
      _recordings.insert(0, entry);
    });
  }

  void _togglePlayback(RecordingEntry entry) {
    if (_playingId == entry.id) {
      setState(() => _playingId = null);
      return;
    }
    setState(() => _playingId = entry.id);
    Future<void>.delayed(
      Duration(seconds: entry.durationSeconds.clamp(1, 4)),
      () {
        if (mounted && _playingId == entry.id) {
          setState(() => _playingId = null);
        }
      },
    );
  }

  void _deleteRecording(String id) {
    setState(() {
      _recordings.removeWhere((r) => r.id == id);
      if (_playingId == id) _playingId = null;
    });
  }

  void _rateRecording(String id, int rating) {
    setState(() {
      final idx = _recordings.indexWhere((r) => r.id == id);
      if (idx != -1) {
        _recordings[idx] = _recordings[idx].copyWith(selfRating: rating);
      }
    });
  }

  String _formatDuration(int totalSeconds) {
    final m = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final s = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  void dispose() {
    _stopTimers();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Voice Recorder')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Text(
                    _permissionStatus,
                    style: Theme.of(context)
                        .textTheme
                        .labelMedium
                        ?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    _formatDuration(_elapsedSeconds),
                    style: Theme.of(context)
                        .textTheme
                        .displaySmall
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 16),
                  // Live waveform bars
                  SizedBox(
                    height: 54,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: _waveform
                          .map(
                            (h) => AnimatedContainer(
                              duration: const Duration(milliseconds: 120),
                              margin: const EdgeInsets.symmetric(horizontal: 2),
                              width: 4,
                              height: 10 + (h * 42),
                              decoration: BoxDecoration(
                                color: _isRecording && !_isPaused
                                    ? scheme.primary
                                    : scheme.outlineVariant,
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                          )
                          .toList(),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (!_isRecording)
                        FilledButton.icon(
                          onPressed: _start,
                          icon: const Icon(Icons.mic_rounded),
                          label: const Text('Start Recording'),
                        )
                      else ...[
                        FilledButton.tonalIcon(
                          onPressed: _pauseOrResume,
                          icon: Icon(
                            _isPaused
                                ? Icons.play_arrow_rounded
                                : Icons.pause_rounded,
                          ),
                          label: Text(_isPaused ? 'Resume' : 'Pause'),
                        ),
                        const SizedBox(width: 12),
                        FilledButton.icon(
                          style: FilledButton.styleFrom(
                            backgroundColor: scheme.error,
                            foregroundColor: scheme.onError,
                          ),
                          onPressed: _stopAndSave,
                          icon: const Icon(Icons.stop_rounded),
                          label: const Text('Stop & Save'),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Recording History & Self-Review',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 10),
          if (_recordings.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Text(
                  'No recordings yet. Capture a practice take above to review and rate your fluency.',
                  style: Theme.of(context)
                      .textTheme
                      .bodyMedium
                      ?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ),
            )
          else
            ..._recordings.map((rec) {
              final isPlaying = _playingId == rec.id;
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            IconButton.filledTonal(
                              onPressed: () => _togglePlayback(rec),
                              icon: Icon(
                                isPlaying
                                    ? Icons.stop_rounded
                                    : Icons.play_arrow_rounded,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    rec.title,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  Text(
                                    _formatDuration(rec.durationSeconds),
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelMedium
                                        ?.copyWith(
                                          color: scheme.onSurfaceVariant,
                                        ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              tooltip: 'Delete recording',
                              icon: const Icon(Icons.delete_outline_rounded),
                              onPressed: () => _deleteRecording(rec.id),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Text(
                              'Self-review:',
                              style: Theme.of(context).textTheme.labelSmall,
                            ),
                            const SizedBox(width: 8),
                            ...List.generate(
                              5,
                              (i) => InkWell(
                                onTap: () => _rateRecording(rec.id, i + 1),
                                child: Icon(
                                  i < rec.selfRating
                                      ? Icons.star_rounded
                                      : Icons.star_outline_rounded,
                                  size: 22,
                                  color: Colors.amber.shade600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }
}
