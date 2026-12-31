import 'package:material_ui/material_ui.dart';

import '../models/lesson.dart';

class HomeScreen extends StatelessWidget {
  final List<Lesson> lessons;
  final Set<String> completedLessonIds;
  final int xp;
  final int todayXp;
  final int dailyGoalXp;
  final int streak;
  final ValueChanged<Lesson> onStartLesson;

  const HomeScreen({
    super.key,
    required this.lessons,
    required this.completedLessonIds,
    required this.xp,
    required this.todayXp,
    required this.dailyGoalXp,
    required this.streak,
    required this.onStartLesson,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final progress = (dailyGoalXp > 0 ? todayXp / dailyGoalXp : 0.0).clamp(0.0, 1.0);
    final nextLesson = lessons.firstWhere(
      (l) => !completedLessonIds.contains(l.id),
      orElse: () => lessons.first,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'FluentSteps',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Chip(
              avatar: Icon(Icons.local_fire_department, size: 18, color: Colors.deepOrange.shade400),
              label: Text('$streak day streak'),
              side: BorderSide.none,
              backgroundColor: scheme.surfaceContainerHighest,
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          // Daily Goal Card
          Card(
            color: scheme.primaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Daily Fluency Goal',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: scheme.onPrimaryContainer,
                            ),
                      ),
                      Text(
                        '$todayXp / $dailyGoalXp XP',
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: scheme.onPrimaryContainer,
                            ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 10,
                      backgroundColor: scheme.onPrimaryContainer.withValues(alpha: 0.15),
                      color: scheme.primary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    progress >= 1.0
                        ? 'Goal complete for today! Keep building momentum.'
                        : 'One quick step takes just 4–6 minutes.',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: scheme.onPrimaryContainer.withValues(alpha: 0.85),
                        ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Stats Row
          Row(
            children: [
              Expanded(
                child: _StatTile(
                  icon: Icons.bolt_rounded,
                  label: 'Total XP',
                  value: '$xp',
                  color: scheme.secondary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatTile(
                  icon: Icons.check_circle_outline_rounded,
                  label: 'Completed',
                  value: '${completedLessonIds.length}/${lessons.length}',
                  color: scheme.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Up Next Banner
          Text(
            'Recommended Next Step',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: scheme.secondaryContainer,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '${nextLesson.category} • ${nextLesson.level}',
                          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                color: scheme.onSecondaryContainer,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                      ),
                      const Spacer(),
                      Text(
                        '+${nextLesson.xpReward} XP',
                        style: Theme.of(context).textTheme.labelMedium?.copyWith(
                              color: scheme.primary,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    nextLesson.title,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    nextLesson.description,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () => onStartLesson(nextLesson),
                      icon: const Icon(Icons.play_arrow_rounded),
                      label: const Text('Start Practice'),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),

          // All Lessons Path
          Text(
            'Your Learning Path',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          ...lessons.map((lesson) {
            final isDone = completedLessonIds.contains(lesson.id);
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Card(
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  leading: CircleAvatar(
                    backgroundColor: isDone ? scheme.secondaryContainer : scheme.surfaceContainerHighest,
                    child: Icon(
                      isDone ? Icons.check_rounded : Icons.record_voice_over_outlined,
                      color: isDone ? scheme.onSecondaryContainer : scheme.primary,
                    ),
                  ),
                  title: Text(lesson.title, style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text('${lesson.durationMinutes} min • ${lesson.phrases.length} phrases • +${lesson.xpReward} XP'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => onStartLesson(lesson),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _StatTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: color),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                ),
                Text(
                  label,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
