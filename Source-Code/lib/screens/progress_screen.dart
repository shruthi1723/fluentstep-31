import 'package:material_ui/material_ui.dart';

import '../models/lesson.dart';

class ProgressScreen extends StatelessWidget {
  final int xp;
  final int streak;
  final List<PracticeRecord> history;
  final List<PhraseItem> savedPhrases;
  final VoidCallback onClearHistory;

  const ProgressScreen({
    super.key,
    required this.xp,
    required this.streak,
    required this.history,
    required this.savedPhrases,
    required this.onClearHistory,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Progress'),
        actions: [
          if (history.isNotEmpty)
            IconButton(
              tooltip: 'Clear history',
              icon: const Icon(Icons.delete_outline_rounded),
              onPressed: onClearHistory,
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          Card(
            color: scheme.secondaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _MiniMetric(label: 'Total XP', value: '$xp'),
                  _MiniMetric(label: 'Streak', value: '$streak d'),
                  _MiniMetric(label: 'Sessions', value: '${history.length}'),
                  _MiniMetric(label: 'Saved', value: '${savedPhrases.length}'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),

          Text(
            'Saved Phrases',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          if (savedPhrases.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Text(
                  'Tap the bookmark icon during practice to save favorite phrases here.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ),
            )
          else
            ...savedPhrases.map(
              (p) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Card(
                  child: ListTile(
                    leading: Icon(Icons.bookmark_rounded, color: scheme.primary),
                    title: Text(p.phrase, style: const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: Text(p.meaning),
                  ),
                ),
              ),
            ),

          const SizedBox(height: 20),
          Text(
            'Recent Sessions',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          if (history.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Text(
                  'Complete your first lesson to start tracking your fluency journey.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ),
            )
          else
            ...history.map((r) {
              final d = r.completedAt;
              final dateText = '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: scheme.primaryContainer,
                      child: Text(
                        '${r.score}/${r.total}',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: scheme.onPrimaryContainer,
                        ),
                      ),
                    ),
                    title: Text(r.lessonTitle, style: const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: Text(dateText),
                    trailing: Text(
                      '+${r.xpEarned} XP',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: scheme.primary,
                      ),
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

class _MiniMetric extends StatelessWidget {
  final String label;
  final String value;

  const _MiniMetric({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      children: [
        Text(
          value,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
                color: scheme.onSecondaryContainer,
              ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: scheme.onSecondaryContainer.withValues(alpha: 0.8),
              ),
        ),
      ],
    );
  }
}
