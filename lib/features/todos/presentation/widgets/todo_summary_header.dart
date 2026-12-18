import 'package:material_ui/material_ui.dart';

import '../../../../app/theme.dart';

/// Displays completion progress across all To-Do items with a smooth progress bar.
class TodoSummaryHeader extends StatelessWidget {
  const TodoSummaryHeader({
    super.key,
    required this.total,
    required this.completed,
  });

  final int total;
  final int completed;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final progress = total == 0 ? 0.0 : completed / total;
    final allDone = total > 0 && completed == total;

    return Card(
      color: allDone ? cs.primaryContainer : cs.surfaceContainerLow,
      margin: const EdgeInsets.fromLTRB(
        AppSpacing.m,
        AppSpacing.s,
        AppSpacing.m,
        AppSpacing.s,
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.m),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  allDone ? Icons.celebration_outlined : Icons.checklist_rounded,
                  color: allDone ? cs.onPrimaryContainer : cs.primary,
                ),
                const SizedBox(width: AppSpacing.s),
                Expanded(
                  child: Text(
                    allDone
                        ? 'All tasks completed!'
                        : '$completed of $total completed',
                    style: tt.titleMedium?.copyWith(
                      color: allDone ? cs.onPrimaryContainer : cs.onSurface,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Text(
                  '${(progress * 100).round()}%',
                  style: tt.labelLarge?.copyWith(
                    color: allDone ? cs.onPrimaryContainer : cs.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.s),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: TweenAnimationBuilder<double>(
                tween: Tween<double>(end: progress),
                duration: reduceMotion
                    ? Duration.zero
                    : const Duration(milliseconds: 300),
                curve: Curves.easeOutCubic,
                builder: (context, value, _) => LinearProgressIndicator(
                  value: value,
                  minHeight: 8,
                  backgroundColor: cs.surfaceContainerHighest,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
