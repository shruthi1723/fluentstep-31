import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../models/lesson.dart';
import '../providers/app_providers.dart';
import '../widgets/empty_state_card.dart';

class ProgressScreen extends ConsumerWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final progress = ref.watch(progressProvider);
    final savedPhrases = ref.watch(savedPhrasesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Progress'),
        actions: [
          if (progress.history.isNotEmpty)
            IconButton(
              tooltip: 'Clear history',
              icon: const Icon(Icons.delete_outline_rounded),
              onPressed: () =>
                  ref.read(progressProvider.notifier).clearHistory(),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          if (progress.errorMessage != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Card(
                color: scheme.errorContainer,
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Text(
                    progress.errorMessage!,
                    style: TextStyle(color: scheme.onErrorContainer),
                  ),
                ),
              ),
            ),
          Card(
            color: scheme.secondaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _MiniMetric(label: 'Total XP', value: '${progress.xp}'),
                  _MiniMetric(label: 'Streak', value: '${progress.streak} d'),
                  _MiniMetric(
                    label: 'Sessions',
                    value: '${progress.history.length}',
                  ),
                  _MiniMetric(label: 'Saved', value: '${savedPhrases.length}'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          _AnalyticsChartCard(history: progress.history),
          const SizedBox(height: 20),
          _PracticeCalendarCard(
            history: progress.history,
            dailyGoalXp: progress.dailyGoalXp,
          ),
          const SizedBox(height: 20),
          _SpeechInsightsCard(history: progress.history),
          const SizedBox(height: 20),
          Text(
            'Saved Phrases',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          if (savedPhrases.isEmpty)
            const EmptyStateCard(
              message:
                  'Tap the bookmark icon during practice to save favorite phrases here.',
            )
          else
            ...savedPhrases.map(
              (p) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Card(
                  child: ListTile(
                    leading: Icon(Icons.bookmark_rounded, color: scheme.primary),
                    title: Text(
                      p.phrase,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(p.meaning),
                  ),
                ),
              ),
            ),
          const SizedBox(height: 20),
          Text(
            'Recent Sessions',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          if (progress.history.isEmpty)
            const EmptyStateCard(
              message:
                  'Complete your first lesson to start tracking your fluency journey.',
            )
          else
            ...progress.history.map((r) {
              final d = r.completedAt;
              final dateText =
                  '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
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
                    title: Text(
                      r.lessonTitle,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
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

class _AnalyticsChartCard extends StatefulWidget {
  final List<PracticeRecord> history;

  const _AnalyticsChartCard({required this.history});

  @override
  State<_AnalyticsChartCard> createState() => _AnalyticsChartCardState();
}

enum _AnalyticsPeriod { daily, weekly, monthly }

class _AnalyticsChartCardState extends State<_AnalyticsChartCard> {
  _AnalyticsPeriod _period = _AnalyticsPeriod.weekly;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final history = widget.history;
    final now = DateTime.now();

    final buckets = <String, int>{};
    if (_period == _AnalyticsPeriod.daily) {
      for (final h in ['AM', 'PM']) {
        buckets[h] = 0;
      }
      for (final r in history) {
        if (r.completedAt.year == now.year &&
            r.completedAt.month == now.month &&
            r.completedAt.day == now.day) {
          final key = r.completedAt.hour < 12 ? 'AM' : 'PM';
          buckets[key] = (buckets[key] ?? 0) + r.xpEarned;
        }
      }
    } else if (_period == _AnalyticsPeriod.weekly) {
      const labels = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
      for (var i = 0; i < 7; i++) {
        buckets['$i'] = 0;
      }
      for (final r in history) {
        final diff = now.difference(r.completedAt).inDays;
        if (diff >= 0 && diff < 7) {
          final key = '${r.completedAt.weekday - 1}';
          buckets[key] = (buckets[key] ?? 0) + r.xpEarned;
        }
      }
      // Re-map labels for display below
      final mapped = <String, int>{};
      for (var i = 0; i < 7; i++) {
        mapped['${labels[i]}$i'] = buckets['$i'] ?? 0;
      }
      buckets
        ..clear()
        ..addAll(mapped);
    } else {
      for (var w = 1; w <= 4; w++) {
        buckets['W$w'] = 0;
      }
      for (final r in history) {
        final diff = now.difference(r.completedAt).inDays;
        if (diff >= 0 && diff < 28) {
          final w = ((diff ~/ 7) + 1).clamp(1, 4);
          buckets['W$w'] = (buckets['W$w'] ?? 0) + r.xpEarned;
        }
      }
    }

    final entries = buckets.entries.toList();
    final maxY = entries.fold<double>(
      10,
      (m, e) => e.value > m ? e.value.toDouble() : m,
    );

    final exerciseCounts = <String, int>{};
    for (final r in history) {
      final category = r.lessonTitle.startsWith('Reading:')
          ? 'Reading'
          : r.lessonTitle.startsWith('Call:')
              ? 'Calls'
              : r.lessonTitle.contains('Easy-Onset')
                  ? 'Easy-Onset'
                  : r.lessonTitle.contains('Slow-Speech')
                      ? 'Slow-Speech'
                      : 'Lessons';
      exerciseCounts[category] = (exerciseCounts[category] ?? 0) + 1;
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Analytics',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                Text(
                  '~${history.length * 5} min total',
                  style: Theme.of(context)
                      .textTheme
                      .labelMedium
                      ?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SegmentedButton<_AnalyticsPeriod>(
              segments: const [
                ButtonSegment(
                  value: _AnalyticsPeriod.daily,
                  label: Text('Daily'),
                ),
                ButtonSegment(
                  value: _AnalyticsPeriod.weekly,
                  label: Text('Weekly'),
                ),
                ButtonSegment(
                  value: _AnalyticsPeriod.monthly,
                  label: Text('Monthly'),
                ),
              ],
              selected: {_period},
              onSelectionChanged: (s) => setState(() => _period = s.first),
            ),
            const SizedBox(height: 16),
            if (history.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Text(
                  'No practice data yet. Complete any exercise to populate your real progress chart.',
                  style: Theme.of(context)
                      .textTheme
                      .bodyMedium
                      ?.copyWith(color: scheme.onSurfaceVariant),
                ),
              )
            else ...[
              SizedBox(
                height: 150,
                child: BarChart(
                  BarChartData(
                    maxY: maxY * 1.2,
                    borderData: FlBorderData(show: false),
                    gridData: const FlGridData(show: false),
                    titlesData: FlTitlesData(
                      topTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      rightTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      leftTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          getTitlesWidget: (val, _) {
                            final idx = val.toInt();
                            if (idx < 0 || idx >= entries.length) {
                              return const SizedBox.shrink();
                            }
                            final raw = entries[idx].key;
                            final label = _period == _AnalyticsPeriod.weekly
                                ? raw.substring(0, 1)
                                : raw;
                            return Text(
                              label,
                              style: Theme.of(context).textTheme.labelSmall,
                            );
                          },
                        ),
                      ),
                    ),
                    barGroups: List.generate(
                      entries.length,
                      (i) => BarChartGroupData(
                        x: i,
                        barRods: [
                          BarChartRodData(
                            toY: entries[i].value.toDouble(),
                            width: 16,
                            borderRadius: BorderRadius.circular(6),
                            color: scheme.primary,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: exerciseCounts.entries
                    .map(
                      (e) => Chip(
                        label: Text('${e.key}: ${e.value}'),
                        side: BorderSide.none,
                        backgroundColor: scheme.surfaceContainerHighest,
                      ),
                    )
                    .toList(),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _PracticeCalendarCard extends StatefulWidget {
  final List<PracticeRecord> history;
  final int dailyGoalXp;

  const _PracticeCalendarCard({
    required this.history,
    required this.dailyGoalXp,
  });

  @override
  State<_PracticeCalendarCard> createState() => _PracticeCalendarCardState();
}

class _PracticeCalendarCardState extends State<_PracticeCalendarCard> {
  late DateTime _selectedDate;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedDate = DateTime(now.year, now.month, now.day);
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final days = List.generate(
      14,
      (i) => today.subtract(Duration(days: 13 - i)),
    );

    final selectedRecords = widget.history
        .where((r) => _isSameDay(r.completedAt, _selectedDate))
        .toList();
    final selectedXp = selectedRecords.fold<int>(0, (s, r) => s + r.xpEarned);
    final goalRatio = (widget.dailyGoalXp > 0
            ? selectedXp / widget.dailyGoalXp
            : 0.0)
        .clamp(0.0, 1.0);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Practice Calendar',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                Text(
                  '$selectedXp / ${widget.dailyGoalXp} XP',
                  style: Theme.of(context)
                      .textTheme
                      .labelMedium
                      ?.copyWith(color: scheme.primary),
                ),
              ],
            ),
            const SizedBox(height: 12),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                mainAxisSpacing: 6,
                crossAxisSpacing: 6,
              ),
              itemCount: days.length,
              itemBuilder: (context, index) {
                final d = days[index];
                final isSelected = _isSameDay(d, _selectedDate);
                final hasActivity = widget.history.any(
                  (r) => _isSameDay(r.completedAt, d),
                );
                return InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: () => setState(() => _selectedDate = d),
                  child: Container(
                    decoration: BoxDecoration(
                      color: isSelected
                          ? scheme.primary
                          : (hasActivity
                              ? scheme.primaryContainer
                              : scheme.surfaceContainerHighest),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '${d.day}',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: isSelected
                                ? scheme.onPrimary
                                : scheme.onSurface,
                          ),
                        ),
                        if (hasActivity)
                          Container(
                            margin: const EdgeInsets.only(top: 2),
                            width: 4,
                            height: 4,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isSelected
                                  ? scheme.onPrimary
                                  : scheme.primary,
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(value: goalRatio, minHeight: 6),
            ),
            const SizedBox(height: 10),
            if (selectedRecords.isEmpty)
              Text(
                'No sessions recorded on ${_selectedDate.year}-${_selectedDate.month.toString().padLeft(2, '0')}-${_selectedDate.day.toString().padLeft(2, '0')}.',
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(color: scheme.onSurfaceVariant),
              )
            else
              ...selectedRecords.map(
                (r) => Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(child: Text(r.lessonTitle)),
                      Text(
                        '+${r.xpEarned} XP',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: scheme.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _SpeechInsightsCard extends StatelessWidget {
  final List<dynamic> history;

  const _SpeechInsightsCard({required this.history});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final sessions = history.length;
    final estMinutes = sessions * 5;
    final paceLabel = sessions == 0
        ? 'No data yet'
        : (sessions >= 5 ? 'Steady & relaxed' : 'Building rhythm');
    final feedback = sessions == 0
        ? 'Complete a short practice session to unlock gentle pace and pause insights.'
        : 'Your recent practice shows consistent effort. Try taking a calm 1-second pause between sentences to keep your flow comfortable.';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.auto_awesome_rounded, color: scheme.primary),
                const SizedBox(width: 8),
                Text(
                  'Speech Activity Insights',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Estimated Pace: $paceLabel',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                Text('~$estMinutes min active'),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              feedback,
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: 10),
            Text(
              'Note: Estimates are for gentle self-reflection only and are not a clinical diagnosis.',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                    fontStyle: FontStyle.italic,
                  ),
            ),
          ],
        ),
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
