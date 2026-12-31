import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../providers/app_providers.dart';
import '../routes/app_router.dart';
import '../theme/app_theme.dart';
import '../widgets/gradient_card.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final progress = ref.watch(progressProvider);
    final savedCount = ref.watch(savedPhrasesProvider).length;
    final themeVariant = ref.watch(themeVariantProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          GradientCard(
            gradient: isDark
                ? (themeVariant == AppThemeVariant.highContrast
                    ? AppTheme.heroGradientHighContrast
                    : AppTheme.heroGradientDark)
                : AppTheme.heroGradientLight,
            child: Row(
              children: [
                CircleAvatar(
                  radius: 32,
                  backgroundColor: Colors.white.withValues(alpha: 0.9),
                  child: const Icon(
                    Icons.person_rounded,
                    size: 36,
                    color: AppTheme.deepIndigo,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'FluentSteps Learner',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              color: isDark ? Colors.white : AppTheme.deepIndigo,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${progress.xp} XP • ${progress.streak} day streak • $savedCount saved',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: (isDark ? Colors.white : AppTheme.deepIndigo)
                                  .withValues(alpha: 0.8),
                            ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Card(
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: scheme.primaryContainer,
                child: Icon(
                  Icons.menu_book_rounded,
                  color: scheme.onPrimaryContainer,
                ),
              ),
              title: const Text(
                'Fluency Guide & Settings',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: const Text('Tips, daily XP goal, and appearance'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => context.push(AppRoutes.guide),
            ),
          ),
          const SizedBox(height: 10),
          Card(
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: scheme.secondaryContainer,
                child: Icon(
                  Icons.replay_rounded,
                  color: scheme.onSecondaryContainer,
                ),
              ),
              title: const Text(
                'Replay Onboarding',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: const Text('Review app features and walkthrough'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => context.push(AppRoutes.onboarding),
            ),
          ),
        ],
      ),
    );
  }
}
