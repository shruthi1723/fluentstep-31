import 'package:material_ui/material_ui.dart';

import '../models/lesson.dart';

class LessonCard extends StatelessWidget {
  final Lesson lesson;
  final bool isCompleted;
  final VoidCallback onTap;

  const LessonCard({
    super.key,
    required this.lesson,
    required this.isCompleted,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final statusLabel = isCompleted ? 'Completed' : 'Not started';
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Semantics(
        button: true,
        label:
            '${lesson.title}, ${lesson.durationMinutes} minutes, ${lesson.phrases.length} phrases, plus ${lesson.xpReward} XP. $statusLabel.',
        child: Card(
          child: ListTile(
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            leading: CircleAvatar(
              backgroundColor: isCompleted
                  ? scheme.secondaryContainer
                  : scheme.surfaceContainerHighest,
              child: Icon(
                isCompleted
                    ? Icons.check_rounded
                    : Icons.record_voice_over_outlined,
                color:
                    isCompleted ? scheme.onSecondaryContainer : scheme.primary,
              ),
            ),
            title: Text(
              lesson.title,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            subtitle: Text(
              '${lesson.durationMinutes} min • ${lesson.phrases.length} phrases • +${lesson.xpReward} XP',
            ),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: onTap,
          ),
        ),
      ),
    );
  }
}
