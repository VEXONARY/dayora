import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:dayora/core/theme/app_spacing.dart';
import 'package:dayora/features/tasks/domain/entities/checklist_item.dart';
import 'package:dayora/features/tasks/presentation/providers/tasks_providers.dart';

class ChecklistEditor extends ConsumerStatefulWidget {
  const ChecklistEditor({super.key, required this.taskId});

  final String taskId;

  @override
  ConsumerState<ChecklistEditor> createState() => _ChecklistEditorState();
}

class _ChecklistEditorState extends ConsumerState<ChecklistEditor> {
  final _newItemController = TextEditingController();

  @override
  void dispose() {
    _newItemController.dispose();
    super.dispose();
  }

  Future<void> _addItem(int nextOrder) async {
    final text = _newItemController.text.trim();
    if (text.isEmpty) return;
    _newItemController.clear();
    await ref.read(tasksActionsProvider).addChecklistItem(
          taskId: widget.taskId,
          title: text,
          sortOrder: nextOrder,
        );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final itemsAsync = ref.watch(taskChecklistProvider(widget.taskId));
    final items = itemsAsync.value ?? const <ChecklistItem>[];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Checklist', style: theme.textTheme.titleSmall),
        const SizedBox(height: AppSpacing.xs),
        if (items.isEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.xs),
            child: Text(
              'Aún no hay pasos en esta tarea.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          )
        else
          for (final item in items)
            CheckboxListTile(
              value: item.isCompleted,
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              title: Text(
                item.title,
                style: item.isCompleted
                    ? const TextStyle(decoration: TextDecoration.lineThrough)
                    : null,
              ),
              onChanged: (value) {
                if (value == null) return;
                ref.read(tasksActionsProvider).toggleChecklistItem(
                      itemId: item.id,
                      isCompleted: value,
                    );
              },
            ),
        const SizedBox(height: AppSpacing.xs),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _newItemController,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _addItem(items.length),
                decoration: const InputDecoration(
                  hintText: 'Agregar paso...',
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            IconButton.filledTonal(
              tooltip: 'Agregar paso',
              onPressed: () => _addItem(items.length),
              icon: const Icon(Icons.add),
            ),
          ],
        ),
      ],
    );
  }
}
