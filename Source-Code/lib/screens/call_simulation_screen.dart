import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../models/lesson.dart';
import '../providers/app_providers.dart';
import '../theme/app_theme.dart';

class _CallScenario {
  final String id;
  final String title;
  final String caller;
  final bool isIncoming;
  final List<(String prompt, List<String> replies)> turns;

  const _CallScenario({
    required this.id,
    required this.title,
    required this.caller,
    required this.isIncoming,
    required this.turns,
  });
}

const List<_CallScenario> _kScenarios = [
  _CallScenario(
    id: 'call_food',
    title: 'Ordering Food',
    caller: 'Corner Bistro',
    isIncoming: false,
    turns: [
      (
        'Hello! Thank you for calling Corner Bistro. How can I help you today?',
        [
          'Hi, I would like to place an order for pickup, please.',
          'Hello, could I order a meal to go?',
        ],
      ),
      (
        'Sure! What would you like to order?',
        [
          'I would like a vegetable pasta and a sparkling water.',
          'Could I get the grilled sandwich combo, please?',
        ],
      ),
    ],
  ),
  _CallScenario(
    id: 'call_appt',
    title: 'Appointments',
    caller: 'Wellness Clinic',
    isIncoming: false,
    turns: [
      (
        'Good morning, Wellness Clinic. Would you like to book an appointment?',
        [
          'Yes, please. Do you have any openings tomorrow afternoon?',
          'Hi, I would like to schedule a check-up this week.',
        ],
      ),
      (
        'We have 3:00 PM available tomorrow. Shall I reserve that for you?',
        [
          '3:00 PM works great, thank you very much!',
          'Yes, please confirm 3:00 PM under my name.',
        ],
      ),
    ],
  ),
  _CallScenario(
    id: 'call_dir',
    title: 'Directions',
    caller: 'Sam (Friend)',
    isIncoming: true,
    turns: [
      (
        'Hey! I am near the central station—how do I get to the café?',
        [
          'Walk straight for two blocks, then turn left at the bookstore.',
          'Take the east exit and keep walking until you see the green sign.',
        ],
      ),
      (
        'Got it! About how long will it take?',
        [
          'Just about five minutes on foot. See you soon!',
          'Around five minutes. Text me if you need help!',
        ],
      ),
    ],
  ),
  _CallScenario(
    id: 'call_intro',
    title: 'Introductions',
    caller: 'Alex (Team Lead)',
    isIncoming: true,
    turns: [
      (
        'Hi! Welcome to the team. Could you tell me a little about yourself?',
        [
          'Thanks! I am excited to join and help with our upcoming projects.',
          'Happy to be here! I enjoy collaborating and learning new skills.',
        ],
      ),
      (
        'Wonderful! Do you have any questions before we get started?',
        [
          'Could you share our main priorities for this week?',
          'No questions yet—I am ready to dive in!',
        ],
      ),
    ],
  ),
  _CallScenario(
    id: 'call_support',
    title: 'Customer Support',
    caller: 'Parcel Help Desk',
    isIncoming: false,
    turns: [
      (
        'Hello, Parcel Help Desk. What can I assist you with today?',
        [
          'Hi, I am calling to check the delivery status of my recent order.',
          'Hello, my package seems delayed and I would love an update.',
        ],
      ),
      (
        'I see it is out for delivery today by 6 PM. Anything else I can help with?',
        [
          'That is super helpful—thank you for checking!',
          'All clear, thanks so much for your help!',
        ],
      ),
    ],
  ),
];

class CallSimulationScreen extends ConsumerStatefulWidget {
  const CallSimulationScreen({super.key});

  @override
  ConsumerState<CallSimulationScreen> createState() =>
      _CallSimulationScreenState();
}

class _CallSimulationScreenState extends ConsumerState<CallSimulationScreen> {
  _CallScenario? _active;
  int _turnIndex = 0;
  int _elapsedSeconds = 0;
  bool _isRecording = false;
  bool _completed = false;
  Timer? _timer;

  void _startScenario(_CallScenario scenario) {
    _timer?.cancel();
    setState(() {
      _active = scenario;
      _turnIndex = 0;
      _elapsedSeconds = 0;
      _isRecording = false;
      _completed = false;
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _elapsedSeconds++);
    });
  }

  void _reply() {
    final scenario = _active;
    if (scenario == null) return;
    if (_turnIndex < scenario.turns.length - 1) {
      setState(() => _turnIndex++);
    } else {
      _timer?.cancel();
      setState(() {
        _isRecording = false;
        _completed = true;
      });
      final lesson = Lesson(
        id: scenario.id,
        title: 'Call: ${scenario.title}',
        category: 'Simulated Call',
        level: scenario.isIncoming ? 'Incoming' : 'Outgoing',
        description: 'Interactive roleplay call simulation',
        xpReward: 40,
        durationMinutes: (_elapsedSeconds / 60).ceil().clamp(1, 20),
        phrases: const [],
      );
      ref.read(progressProvider.notifier).recordLessonCompletion(
            lesson: lesson,
            score: scenario.turns.length,
            total: scenario.turns.length,
          );
    }
  }

  void _exitCall() {
    _timer?.cancel();
    setState(() {
      _active = null;
      _isRecording = false;
      _completed = false;
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _fmt(int s) {
    final m = (s ~/ 60).toString().padLeft(2, '0');
    final r = (s % 60).toString().padLeft(2, '0');
    return '$m:$r';
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final scenario = _active;

    if (scenario == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Simulated Calls')),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
          children: [
            Text(
              'Practice real-life phone conversations with zero pressure—no real calls are placed.',
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: 14),
            ..._kScenarios.map(
              (s) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: s.isIncoming
                          ? scheme.secondaryContainer
                          : scheme.primaryContainer,
                      child: Icon(
                        s.isIncoming
                            ? Icons.call_received_rounded
                            : Icons.call_made_rounded,
                        color: s.isIncoming
                            ? scheme.onSecondaryContainer
                            : scheme.onPrimaryContainer,
                      ),
                    ),
                    title: Text(
                      s.title,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(
                      '${s.isIncoming ? "Incoming" : "Outgoing"} • ${s.caller}',
                    ),
                    trailing: const Icon(Icons.call_rounded),
                    onTap: () => _startScenario(s),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    if (_completed) {
      return Scaffold(
        appBar: AppBar(title: Text(scenario.title)),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.check_circle_rounded,
                      size: 60,
                      color: scheme.primary,
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'Call Complete!',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Duration: ${_fmt(_elapsedSeconds)} • +40 XP saved to history.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        OutlinedButton(
                          onPressed: _exitCall,
                          child: const Text('All Scenarios'),
                        ),
                        const SizedBox(width: 12),
                        FilledButton.icon(
                          onPressed: () => _startScenario(scenario),
                          icon: const Icon(Icons.replay_rounded),
                          label: const Text('Retry'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    final turn = scenario.turns[_turnIndex];
    return Scaffold(
      appBar: AppBar(
        title: Text(scenario.caller),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(child: Text(_fmt(_elapsedSeconds))),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: AppTheme.heroGradientLight,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${scenario.isIncoming ? "Incoming" : "Outgoing"} Call • Step ${_turnIndex + 1}/${scenario.turns.length}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppTheme.deepIndigo,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  '"${turn.$1}"',
                  style: Theme.of(context)
                      .textTheme
                      .titleLarge
                      ?.copyWith(color: AppTheme.deepIndigo),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Choose your reply:',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 10),
          ...turn.$2.map(
            (reply) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Card(
                child: ListTile(
                  title: Text(reply),
                  trailing: const Icon(Icons.send_rounded),
                  onTap: _reply,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              FilledButton.tonalIcon(
                onPressed: () => setState(() => _isRecording = !_isRecording),
                icon: Icon(
                  _isRecording
                      ? Icons.stop_circle_outlined
                      : Icons.mic_none_rounded,
                ),
                label: Text(_isRecording ? 'Recording…' : 'Record Reply'),
              ),
              const SizedBox(width: 12),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: scheme.error,
                  foregroundColor: scheme.onError,
                ),
                onPressed: _exitCall,
                icon: const Icon(Icons.call_end_rounded),
                label: const Text('End Call'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
