import 'package:material_ui/material_ui.dart';

import '../../../../app/theme.dart';

/// Shown when the To-Do list has no items.
class EmptyTodosView extends StatelessWidget {
  const EmptyTodosView({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: cs.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.task_alt_rounded,
                size: 36,
                color: cs.onPrimaryContainer,
              ),
            ),
            const SizedBox(height: AppSpacing.m),
            Text('No to-dos yet', style: tt.titleLarge),
            const SizedBox(height: AppSpacing.s),
            Text(
              'Tap "Add To-Do" below to create your first task.',
              textAlign: TextAlign.center,
              style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}
