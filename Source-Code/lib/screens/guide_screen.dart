import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../providers/app_providers.dart';
import '../providers/auth_provider.dart';
import '../theme/app_theme.dart';

class GuideScreen extends ConsumerWidget {
  const GuideScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final themeVariant = ref.watch(themeVariantProvider);
    final dailyGoalXp = ref.watch(progressProvider).dailyGoalXp;
    final fontScale = ref.watch(fontScaleProvider);
    final notificationsEnabled = ref.watch(notificationsEnabledProvider);
    final offlineOnly = ref.watch(privacyOfflineOnlyProvider);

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
                  const SizedBox(height: 18),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Text Size Scaling',
                        style: Theme.of(context)
                            .textTheme
                            .titleSmall
                            ?.copyWith(fontWeight: FontWeight.w600),
                      ),
                      Text('${(fontScale * 100).round()}%'),
                    ],
                  ),
                  Slider(
                    value: fontScale,
                    min: 0.85,
                    max: 1.3,
                    divisions: 9,
                    onChanged: (v) =>
                        ref.read(fontScaleProvider.notifier).setScale(v),
                  ),
                  const Divider(height: 24),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Daily Practice Reminders'),
                    subtitle: const Text('Gentle notifications to keep your streak'),
                    value: notificationsEnabled,
                    onChanged: (v) => ref
                        .read(notificationsEnabledProvider.notifier)
                        .toggle(v),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Offline-Only Privacy Mode'),
                    subtitle: const Text('Keep all recordings and logs on device'),
                    value: offlineOnly,
                    onChanged: (v) => ref
                        .read(privacyOfflineOnlyProvider.notifier)
                        .toggle(v),
                  ),
                  const Divider(height: 24),
                  Text(
                    'Data Management',
                    style: Theme.of(context)
                        .textTheme
                        .titleSmall
                        ?.copyWith(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(Icons.history_rounded, color: scheme.error),
                    title: const Text('Clear Practice History'),
                    subtitle: const Text('Remove all completed sessions and XP'),
                    onTap: () async {
                      final ok = await showDialog<bool>(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          title: const Text('Clear Practice History?'),
                          content: const Text(
                            'This will permanently delete your local practice history and XP.',
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(ctx, false),
                              child: const Text('Cancel'),
                            ),
                            FilledButton(
                              style: FilledButton.styleFrom(
                                backgroundColor: scheme.error,
                                foregroundColor: scheme.onError,
                              ),
                              onPressed: () => Navigator.pop(ctx, true),
                              child: const Text('Clear'),
                            ),
                          ],
                        ),
                      );
                      if (ok == true && context.mounted) {
                        await ref
                            .read(progressProvider.notifier)
                            .clearHistory();
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Practice history cleared.'),
                            ),
                          );
                        }
                      }
                    },
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(
                      Icons.delete_forever_rounded,
                      color: scheme.error,
                    ),
                    title: const Text('Delete Account & Personal Data'),
                    subtitle: const Text(
                      'Remove profile, history, and local session',
                    ),
                    onTap: () async {
                      final ok = await showDialog<bool>(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          title: const Text('Delete All Personal Data?'),
                          content: const Text(
                            'This removes your local profile, session, and practice history.',
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(ctx, false),
                              child: const Text('Cancel'),
                            ),
                            FilledButton(
                              style: FilledButton.styleFrom(
                                backgroundColor: scheme.error,
                                foregroundColor: scheme.onError,
                              ),
                              onPressed: () => Navigator.pop(ctx, true),
                              child: const Text('Delete All'),
                            ),
                          ],
                        ),
                      );
                      if (ok == true && context.mounted) {
                        await ref.read(authProvider.notifier).deleteAccount();
                        await ref
                            .read(progressProvider.notifier)
                            .clearHistory();
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('All personal data deleted.'),
                            ),
                          );
                        }
                      }
                    },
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
