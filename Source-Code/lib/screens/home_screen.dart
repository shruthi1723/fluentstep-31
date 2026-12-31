import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../models/lesson.dart';
import '../providers/app_providers.dart';
import '../routes/app_router.dart';
import '../theme/app_theme.dart';
import '../widgets/gradient_card.dart';
import '../widgets/lesson_card.dart';
import '../widgets/stat_tile.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  void _startLesson(BuildContext context, WidgetRef ref, Lesson lesson) {
    ref.read(activeLessonProvider.notifier).select(lesson);
    context.go(AppRoutes.practice);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final lessons = ref.watch(lessonsProvider);
    final progress = ref.watch(progressProvider);
    final goalRatio = (progress.dailyGoalXp > 0
            ? progress.todayXp / progress.dailyGoalXp
            : 0.0)
        .clamp(0.0, 1.0);
    final nextLesson = lessons.firstWhere(
      (l) => !progress.completedLessonIds.contains(l.id),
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
              avatar: Icon(
                Icons.local_fire_department,
                size: 18,
                color: Colors.deepOrange.shade400,
              ),
              label: Text('${progress.streak} day streak'),
              side: BorderSide.none,
              backgroundColor: scheme.surfaceContainerHighest,
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          GradientCard(
            gradient: Theme.of(context).brightness == Brightness.dark
                ? (ref.watch(themeVariantProvider) == AppThemeVariant.highContrast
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
                            color: Theme.of(context).brightness == Brightness.dark
                                ? Colors.white
                                : AppTheme.deepIndigo,
                          ),
                    ),
                    Text(
                      '${progress.todayXp} / ${progress.dailyGoalXp} XP',
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: Theme.of(context).brightness == Brightness.dark
                                ? Colors.white
                                : AppTheme.deepIndigo,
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
                      color: Theme.of(context).brightness == Brightness.dark
                          ? AppTheme.pastelBlue
                          : AppTheme.deepIndigo,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  goalRatio >= 1.0
                      ? 'Goal complete for today! Keep building momentum.'
                      : 'One quick step takes just 4–6 minutes.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: (Theme.of(context).brightness == Brightness.dark
                                ? Colors.white
                                : AppTheme.deepIndigo)
                            .withValues(alpha: 0.85),
                      ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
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
              const SizedBox(width: 12),
              Expanded(
                child: StatTile(
                  icon: Icons.check_circle_outline_rounded,
                  label: 'Completed',
                  value: '${progress.completedLessonIds.length}/${lessons.length}',
                  color: scheme.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            'Recommended Next Step',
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
                      label: const Text('Start Practice'),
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
