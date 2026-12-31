import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../models/lesson.dart';
import '../providers/app_providers.dart';
import '../providers/auth_provider.dart';
import '../routes/app_router.dart';
import '../theme/app_theme.dart';
import '../widgets/gradient_card.dart';
import '../widgets/lesson_card.dart';
import '../widgets/stat_tile.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  String _motivation(double ratio, int streak) {
    if (ratio >= 1.0) {
      return 'Daily goal crushed! Your $streak-day streak is glowing.';
    }
    if (ratio >= 0.5) {
      return 'You are over halfway there—one more step completes today!';
    }
    return 'Small daily steps build lasting confidence. Ready to begin?';
  }

  void _startLesson(BuildContext context, WidgetRef ref, Lesson lesson) {
    ref.read(activeLessonProvider.notifier).select(lesson);
    context.go(AppRoutes.practice);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final lessons = ref.watch(lessonsProvider);
    final progress = ref.watch(progressProvider);
    final user = ref.watch(authProvider).user;
    final themeVariant = ref.watch(themeVariantProvider);

    final goalRatio = (progress.dailyGoalXp > 0
            ? progress.todayXp / progress.dailyGoalXp
            : 0.0)
        .clamp(0.0, 1.0);
    final nextLesson = lessons.firstWhere(
      (l) => !progress.completedLessonIds.contains(l.id),
      orElse: () => lessons.first,
    );
    final totalMinutes = progress.history.length * 5;
    final displayName = (user != null && user.displayName.trim().isNotEmpty)
        ? user.displayName.trim().split(' ').first
        : 'Learner';

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${_greeting()}, $displayName',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                    fontWeight: FontWeight.w500,
                  ),
            ),
            const Text(
              'FluentSteps',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 22),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Chip(
              avatar: Icon(
                Icons.local_fire_department,
                size: 18,
                color: Colors.deepOrange.shade400,
              ),
              label: Text('${progress.streak}d'),
              side: BorderSide.none,
              backgroundColor: scheme.surfaceContainerHighest,
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          // Hero Daily Goal Card
          GradientCard(
            gradient: isDark
                ? (themeVariant == AppThemeVariant.highContrast
                    ? AppTheme.heroGradientHighContrast
                    : AppTheme.heroGradientDark)
                : AppTheme.heroGradientLight,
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
                            color: isDark ? Colors.white : AppTheme.deepIndigo,
                          ),
                    ),
                    Text(
                      '${progress.todayXp} / ${progress.dailyGoalXp} XP',
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: isDark ? Colors.white : AppTheme.deepIndigo,
                          ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 0, end: goalRatio),
                  duration: const Duration(milliseconds: 600),
                  curve: Curves.easeOutCubic,
                  builder: (context, value, _) => ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: LinearProgressIndicator(
                      value: value,
                      minHeight: 10,
                      backgroundColor: Colors.white.withValues(alpha: 0.35),
                      color: isDark ? AppTheme.pastelBlue : AppTheme.deepIndigo,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  _motivation(goalRatio, progress.streak),
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: (isDark ? Colors.white : AppTheme.deepIndigo)
                            .withValues(alpha: 0.88),
                      ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Quick Stats Row
          Row(
            children: [
              Expanded(
                child: StatTile(
                  icon: Icons.bolt_rounded,
                  label: 'Total XP',
                  value: '${progress.xp}',
                  color: scheme.secondary,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: StatTile(
                  icon: Icons.timer_outlined,
                  label: 'Minutes',
                  value: '$totalMinutes',
                  color: scheme.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Quick Actions
          Row(
            children: [
              _QuickAction(
                icon: Icons.play_arrow_rounded,
                label: 'Practice',
                onTap: () => _startLesson(context, ref, nextLesson),
              ),
              const SizedBox(width: 10),
              _QuickAction(
                icon: Icons.insights_rounded,
                label: 'Progress',
                onTap: () => context.go(AppRoutes.progress),
              ),
              const SizedBox(width: 10),
              _QuickAction(
                icon: Icons.auto_stories_rounded,
                label: 'Reading',
                onTap: () => context.push(AppRoutes.reading),
              ),
              const SizedBox(width: 10),
              _QuickAction(
                icon: Icons.person_outline_rounded,
                label: 'Profile',
                onTap: () => context.go(AppRoutes.profile),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Weekly Progress Summary Card
          _WeeklyProgressCard(history: progress.history),
          const SizedBox(height: 20),

          // Recommended Next Step
          Text(
            'Continue Practice',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.w700),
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
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: scheme.secondaryContainer,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '${nextLesson.category} • ${nextLesson.level}',
                          style:
                              Theme.of(context).textTheme.labelSmall?.copyWith(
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
                    style: Theme.of(context)
                        .textTheme
                        .titleLarge
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    nextLesson.description,
                    style: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () => _startLesson(context, ref, nextLesson),
                      icon: const Icon(Icons.play_arrow_rounded),
                      label: const Text('Continue Lesson'),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),

          Text(
            'Your Learning Path',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          ...lessons.map(
            (lesson) => LessonCard(
              lesson: lesson,
              isCompleted: progress.completedLessonIds.contains(lesson.id),
              onTap: () => _startLesson(context, ref, lesson),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _QuickAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Expanded(
      child: Semantics(
        button: true,
        label: 'Open $label',
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: scheme.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: scheme.outlineVariant.withValues(alpha: 0.45),
              ),
            ),
            child: Column(
              children: [
                Icon(icon, color: scheme.primary),
                const SizedBox(height: 4),
                Text(
                  label,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _WeeklyProgressCard extends StatelessWidget {
  final List<PracticeRecord> history;

  const _WeeklyProgressCard({required this.history});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    const labels = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    final now = DateTime.now();
    final counts = List<int>.filled(7, 0);
    for (final r in history) {
      final diff = now.difference(r.completedAt).inDays;
      if (diff >= 0 && diff < 7) {
        counts[r.completedAt.weekday - 1] += r.xpEarned;
      }
    }
    final maxVal = counts.fold<int>(1, (m, v) => v > m ? v : m);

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
                  'Weekly Progress',
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                Text(
                  '${history.length} completed',
                  style: Theme.of(context)
                      .textTheme
                      .labelMedium
                      ?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: List.generate(7, (i) {
                final ratio = counts[i] / maxVal;
                final barHeight = 14.0 + (ratio * 46.0);
                final isToday = i == now.weekday - 1;
                return Column(
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 450),
                      curve: Curves.easeOutCubic,
                      width: 18,
                      height: barHeight,
                      decoration: BoxDecoration(
                        color: counts[i] > 0
                            ? scheme.primary
                            : (isToday
                                ? AppTheme.lavender.withValues(alpha: 0.55)
                                : scheme.surfaceContainerHighest),
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      labels[i],
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            fontWeight:
                                isToday ? FontWeight.w800 : FontWeight.w500,
                            color: isToday
                                ? scheme.primary
                                : scheme.onSurfaceVariant,
                          ),
                    ),
                  ],
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}
