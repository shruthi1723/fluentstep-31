import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../providers/app_providers.dart';
import '../providers/auth_provider.dart';
import '../routes/app_router.dart';
import '../theme/app_theme.dart';
import '../widgets/gradient_card.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final progress = ref.watch(progressProvider);
    final auth = ref.watch(authProvider);
    final savedCount = ref.watch(savedPhrasesProvider).length;
    final themeVariant = ref.watch(themeVariantProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final user = auth.user;

    ImageProvider? avatarImage;
    if (!kIsWeb && user?.photoPath != null && File(user!.photoPath!).existsSync()) {
      avatarImage = FileImage(File(user.photoPath!));
    }

    final achievements = [
      (
        icon: Icons.flag_rounded,
        label: 'First Step',
        unlocked: progress.history.isNotEmpty,
      ),
      (
        icon: Icons.local_fire_department_rounded,
        label: '3-Day Streak',
        unlocked: progress.streak >= 3,
      ),
      (
        icon: Icons.bolt_rounded,
        label: '100 XP',
        unlocked: progress.xp >= 100,
      ),
      (
        icon: Icons.bookmark_rounded,
        label: '3+ Saved',
        unlocked: savedCount >= 3,
      ),
    ];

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
                  backgroundImage: avatarImage,
                  child: avatarImage == null
                      ? const Icon(
                          Icons.person_rounded,
                          size: 36,
                          color: AppTheme.deepIndigo,
                        )
                      : null,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user?.displayName ?? 'FluentSteps Learner',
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
          const SizedBox(height: 16),
          Text(
            'Achievements',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: achievements
                  .map(
                    (a) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: Chip(
                        avatar: Icon(
                          a.icon,
                          size: 18,
                          color: a.unlocked
                              ? scheme.primary
                              : scheme.onSurfaceVariant.withValues(alpha: 0.45),
                        ),
                        label: Text(
                          a.label,
                          style: TextStyle(
                            color: a.unlocked
                                ? scheme.onSurface
                                : scheme.onSurfaceVariant.withValues(alpha: 0.5),
                          ),
                        ),
                        side: BorderSide.none,
                        backgroundColor: a.unlocked
                            ? scheme.primaryContainer
                            : scheme.surfaceContainerHighest,
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: scheme.primaryContainer,
                child: Icon(
                  Icons.edit_outlined,
                  color: scheme.onPrimaryContainer,
                ),
              ),
              title: const Text(
                'Edit Profile',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: Text(user?.learningGoal ?? 'Name, photo & preferences'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => context.push(AppRoutes.editProfile),
            ),
          ),
          const SizedBox(height: 10),
          Card(
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: scheme.secondaryContainer,
                child: Icon(
                  Icons.air_rounded,
                  color: scheme.onSecondaryContainer,
                ),
              ),
              title: const Text(
                'Easy-Onset Training',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: const Text('Breathing & gentle voice initiation'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => context.push(AppRoutes.easyOnset),
            ),
          ),
          const SizedBox(height: 10),
          Card(
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: scheme.secondaryContainer,
                child: Icon(
                  Icons.speed_rounded,
                  color: scheme.onSecondaryContainer,
                ),
              ),
              title: const Text(
                'Slow-Speech Practice',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: const Text('Adjustable WPM pacing & rhythm'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => context.push(AppRoutes.slowSpeech),
            ),
          ),
          const SizedBox(height: 10),
          Card(
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: scheme.secondaryContainer,
                child: Icon(
                  Icons.mic_rounded,
                  color: scheme.onSecondaryContainer,
                ),
              ),
              title: const Text(
                'Voice Recorder',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: const Text('Record, waveform & self-review'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => context.push(AppRoutes.recorder),
            ),
          ),
          const SizedBox(height: 10),
          Card(
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: scheme.primaryContainer,
                child: Icon(
                  Icons.call_rounded,
                  color: scheme.onPrimaryContainer,
                ),
              ),
              title: const Text(
                'Simulated Calls',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: const Text('Roleplay phone calls & replies'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => context.push(AppRoutes.calls),
            ),
          ),
          const SizedBox(height: 10),
          Card(
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: scheme.primaryContainer,
                child: Icon(
                  Icons.calendar_month_rounded,
                  color: scheme.onPrimaryContainer,
                ),
              ),
              title: const Text(
                'Practice Plans',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: const Text('Daily schedules & exercise goals'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => context.push(AppRoutes.plans),
            ),
          ),
          const SizedBox(height: 10),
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
          const SizedBox(height: 10),
          Card(
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: scheme.surfaceContainerHighest,
                child: Icon(
                  user == null || user.isGuest
                      ? Icons.login_rounded
                      : Icons.logout_rounded,
                  color: scheme.primary,
                ),
              ),
              title: Text(
                user == null || user.isGuest ? 'Sign In or Register' : 'Sign Out',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: Text(
                user == null
                    ? 'Sync your progress with an account'
                    : user.isGuest
                        ? 'Using Guest Mode'
                        : user.email,
              ),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () {
                if (user == null || user.isGuest) {
                  context.push(AppRoutes.auth);
                } else {
                  ref.read(authProvider.notifier).signOut();
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}
