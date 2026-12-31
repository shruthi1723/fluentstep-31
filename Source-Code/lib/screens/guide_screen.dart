import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../providers/app_providers.dart';
import '../theme/app_theme.dart';

class GuideScreen extends ConsumerWidget {
  const GuideScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final themeVariant = ref.watch(themeVariantProvider);
    final dailyGoalXp = ref.watch(progressProvider).dailyGoalXp;

    const tips = [
      (
        icon: Icons.record_voice_over_rounded,
        title: 'Speak Out Loud',
        body:
            'Say every key phrase aloud twice. Muscle memory builds speaking fluency far faster than silent reading.',
      ),
      (
        icon: Icons.schedule_rounded,
        title: 'Short Daily Steps',
        body:
            'Five focused minutes every day beats a two-hour session once a week. Protect your streak.',
      ),
      (
        icon: Icons.repeat_rounded,
        title: 'Review Saved Phrases',
        body:
            'Bookmark phrases that feel useful in real life and revisit them in your Progress tab before conversations.',
      ),
      (
        icon: Icons.psychology_rounded,
        title: 'Learn in Context',
        body:
            'Memorize complete example sentences instead of isolated words so grammar comes naturally.',
      ),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Guide & Settings')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          Text(
            'Fluency Tips',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          ...tips.map(
            (tip) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Card(
                child: ListTile(
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  leading: CircleAvatar(
                    backgroundColor: scheme.primaryContainer,
                    child: Icon(tip.icon, color: scheme.onPrimaryContainer),
                  ),
                  title: Text(
                    tip.title,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(tip.body),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Preferences',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Daily XP Goal',
                    style: Theme.of(context)
                        .textTheme
                        .titleSmall
                        ?.copyWith(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 10),
                  SegmentedButton<int>(
                    segments: const [
                      ButtonSegment(value: 30, label: Text('30 XP')),
                      ButtonSegment(value: 50, label: Text('50 XP')),
                      ButtonSegment(value: 100, label: Text('100 XP')),
                    ],
                    selected: {dailyGoalXp},
                    onSelectionChanged: (s) => ref
                        .read(progressProvider.notifier)
                        .setDailyGoalXp(s.first),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'Appearance',
                    style: Theme.of(context)
                        .textTheme
                        .titleSmall
                        ?.copyWith(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 10),
                  SegmentedButton<AppThemeVariant>(
                    segments: const [
                      ButtonSegment(
                          value: AppThemeVariant.system, label: Text('Auto')),
                      ButtonSegment(
                          value: AppThemeVariant.light, label: Text('Light')),
                      ButtonSegment(
                          value: AppThemeVariant.dark, label: Text('Dark')),
                      ButtonSegment(
                          value: AppThemeVariant.highContrast,
                          label: Text('High')),
                    ],
                    selected: {themeVariant},
                    onSelectionChanged: (s) => ref
                        .read(themeVariantProvider.notifier)
                        .setVariant(s.first),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
