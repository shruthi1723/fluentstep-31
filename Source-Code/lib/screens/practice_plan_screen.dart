import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../providers/app_providers.dart';

class PracticePlanScreen extends ConsumerStatefulWidget {
  const PracticePlanScreen({super.key});

  @override
  ConsumerState<PracticePlanScreen> createState() => _PracticePlanScreenState();
}

class _PracticePlanScreenState extends ConsumerState<PracticePlanScreen> {
  static const _keyLevel = 'fluent_plan_level';
  static const _keyMinutes = 'fluent_plan_minutes';
  static const _keyExercises = 'fluent_plan_exercises';

  static const _allExercises = [
    'Guided Reading',
    'Easy-Onset Training',
    'Slow-Speech Practice',
    'Simulated Calls',
    'Voice Recorder',
  ];

  String _level = 'Beginner';
  double _dailyMinutes = 15;
  Set<String> _selectedExercises = {
    'Guided Reading',
    'Easy-Onset Training',
  };

  @override
  void initState() {
    super.initState();
    _loadPlan();
  }

  Future<void> _loadPlan() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (!mounted) return;
      setState(() {
        _level = prefs.getString(_keyLevel) ?? _level;
        _dailyMinutes = (prefs.getDouble(_keyMinutes) ?? _dailyMinutes);
        final saved = prefs.getStringList(_keyExercises);
        if (saved != null && saved.isNotEmpty) {
          _selectedExercises = saved.toSet();
        }
      });
    } catch (_) {}
  }

  Future<void> _savePlan() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_keyLevel, _level);
      await prefs.setDouble(_keyMinutes, _dailyMinutes);
      await prefs.setStringList(_keyExercises, _selectedExercises.toList());
    } catch (_) {}
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Saved $_level plan (${_dailyMinutes.round()} min/day, ${_selectedExercises.length} exercises).',
        ),
      ),
    );
  }

  String _recommendation(int totalSessions) {
    if (totalSessions == 0) {
      return 'Start with Guided Reading and Easy-Onset Training for a calm foundation.';
    }
    if (totalSessions < 5) {
      return 'Great momentum! Add Slow-Speech Practice to strengthen your rhythm.';
    }
    return 'You are consistent—try Simulated Calls to apply fluency in real-world chats.';
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final totalSessions = ref.watch(progressProvider).history.length;

    return Scaffold(
      appBar: AppBar(title: const Text('Practice Plans')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          Card(
            color: scheme.primaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(Icons.lightbulb_outline_rounded, color: scheme.primary),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      _recommendation(totalSessions),
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: scheme.onPrimaryContainer,
                          ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            'Plan Level',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 10),
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'Beginner', label: Text('Beginner')),
              ButtonSegment(value: 'Intermediate', label: Text('Intermediate')),
              ButtonSegment(value: 'Advanced', label: Text('Advanced')),
            ],
            selected: {_level},
            onSelectionChanged: (s) => setState(() => _level = s.first),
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
                      const Text('Daily Duration Goal'),
                      Text('${_dailyMinutes.round()} min/day'),
                    ],
                  ),
                  Slider(
                    value: _dailyMinutes,
                    min: 5,
                    max: 45,
                    divisions: 8,
                    onChanged: (v) => setState(() => _dailyMinutes = v),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            'Selected Exercises',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          ..._allExercises.map(
            (name) => Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: CheckboxListTile(
                title: Text(name),
                value: _selectedExercises.contains(name),
                onChanged: (checked) {
                  setState(() {
                    if (checked == true) {
                      _selectedExercises.add(name);
                    } else if (_selectedExercises.length > 1) {
                      _selectedExercises.remove(name);
                    }
                  });
                },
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
            onPressed: _savePlan,
            icon: const Icon(Icons.save_outlined),
            label: const Text('Save Practice Plan'),
          ),
        ],
      ),
    );
  }
}
