import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:dayora/core/domain/value_objects/local_date.dart';
import 'package:dayora/core/domain/value_objects/local_time_of_day.dart';
import 'package:dayora/core/theme/app_spacing.dart';
import 'package:dayora/features/tasks/domain/entities/category.dart';
import 'package:dayora/features/tasks/domain/entities/task.dart';
import 'package:dayora/features/tasks/presentation/providers/tasks_providers.dart';

class TaskFormSheet extends ConsumerStatefulWidget {
  const TaskFormSheet({
    super.key,
    required this.initialDate,
    this.existingTask,
  });

  final LocalDate initialDate;
  final Task? existingTask;

  static Future<void> show(
    BuildContext context, {
    required LocalDate initialDate,
    Task? existingTask,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => TaskFormSheet(
        initialDate: initialDate,
        existingTask: existingTask,
      ),
    );
  }

  @override
  ConsumerState<TaskFormSheet> createState() => _TaskFormSheetState();
}

class _TaskFormSheetState extends ConsumerState<TaskFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _durationController;

  late LocalDate _selectedDate;
  LocalTimeOfDay? _selectedTime;
  late TaskPriority _priority;
  String? _categoryId;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingTask;
    _titleController = TextEditingController(text: existing?.title ?? '');
    _descriptionController = TextEditingController(
      text: existing?.description ?? '',
    );
    _durationController = TextEditingController(
      text: existing?.durationMinutes?.toString() ?? '',
    );
    _selectedDate = existing?.scheduledDate ?? widget.initialDate;
    _selectedTime = existing?.scheduledTime;
    _priority = existing?.priority ?? TaskPriority.medium;
    _categoryId = existing?.categoryId;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _durationController.dispose();
    super.dispose();
  }

  int? get _parsedDuration {
    final text = _durationController.text.trim();
    if (text.isEmpty) return null;
    final value = int.tryParse(text);
    return (value != null && value > 0) ? value : null;
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate.toDateTime(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2040),
    );
    if (picked != null) {
      setState(() => _selectedDate = LocalDate.fromDateTime(picked));
    }
  }

  Future<void> _pickTime() async {
    final initial = _selectedTime != null
        ? TimeOfDay(
            hour: _selectedTime!.hour,
            minute: _selectedTime!.minute,
          )
        : const TimeOfDay(hour: 9, minute: 0);
    final picked = await showTimePicker(context: context, initialTime: initial);
    if (picked != null) {
      setState(
        () => _selectedTime = LocalTimeOfDay(picked.hour, picked.minute),
      );
    }
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false) || _saving) return;
    setState(() => _saving = true);

    final actions = ref.read(tasksActionsProvider);
    final existing = widget.existingTask;
    final description = _descriptionController.text.trim();

    final result = existing == null
        ? await actions.createTask(
            title: _titleController.text,
            description: description.isEmpty ? null : description,
            scheduledDate: _selectedDate,
            scheduledTime: _selectedTime,
            durationMinutes: _parsedDuration,
            priority: _priority,
            categoryId: _categoryId,
          )
        : await actions.updateTask(
            existing.copyWith(
              title: _titleController.text,
              description: description.isEmpty ? null : description,
              scheduledDate: _selectedDate,
              scheduledTime: _selectedTime,
              durationMinutes: _parsedDuration,
              priority: _priority,
              categoryId: _categoryId,
            ),
          );

    if (!mounted) return;
    result.when(
      success: (_) => Navigator.of(context).pop(),
      failure: (failure) {
        setState(() => _saving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(failure.message)),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final viewInsets = MediaQuery.viewInsetsOf(context);

    final categories =
        ref.watch(categoriesProvider).value ?? const <Category>[];
    final tasksOnDate =
        ref.watch(tasksForDateProvider(_selectedDate)).value ?? const <Task>[];

    final candidate = Task(
      id: widget.existingTask?.id ?? '__draft__',
      title: _titleController.text,
      scheduledDate: _selectedDate,
      scheduledTime: _selectedTime,
      durationMinutes: _parsedDuration,
      priority: _priority,
      createdAtEpochMs: 0,
      updatedAtEpochMs: 0,
    );
    final conflicts = ref.watch(timeConflictDetectorProvider).detectConflicts(
          candidate: candidate,
          existingTasks: tasksOnDate,
        );

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.md,
          0,
          AppSpacing.md,
          viewInsets.bottom + AppSpacing.md,
        ),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  widget.existingTask == null ? 'Nueva tarea' : 'Editar tarea',
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: AppSpacing.sm),
                TextFormField(
                  controller: _titleController,
                  autofocus: widget.existingTask == null,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Título',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Escribe un título para la tarea';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: AppSpacing.sm),
                TextFormField(
                  controller: _descriptionController,
                  minLines: 1,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Notas (opcional)',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  children: [
                    ActionChip(
                      avatar: const Icon(Icons.calendar_today, size: 18),
                      label: Text(_selectedDate.iso),
                      onPressed: _pickDate,
                    ),
                    ActionChip(
                      avatar: const Icon(Icons.schedule, size: 18),
                      label: Text(_selectedTime?.formatted ?? 'Sin hora'),
                      onPressed: _pickTime,
                    ),
                    if (_selectedTime != null)
                      IconButton(
                        tooltip: 'Quitar hora',
                        icon: const Icon(Icons.clear),
                        onPressed: () => setState(() => _selectedTime = null),
                      ),
                  ],
                ),
                if (_selectedTime != null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  TextFormField(
                    controller: _durationController,
                    keyboardType: TextInputType.number,
                    onChanged: (_) => setState(() {}),
                    decoration: const InputDecoration(
                      labelText: 'Duración en minutos (opcional)',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      final trimmed = value?.trim() ?? '';
                      if (trimmed.isEmpty) return null;
                      final parsed = int.tryParse(trimmed);
                      if (parsed == null || parsed <= 0) {
                        return 'Usa un número mayor que 0';
                      }
                      return null;
                    },
                  ),
                ],
                if (conflicts.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.sm),
                    decoration: BoxDecoration(
                      color: colorScheme.tertiaryContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.warning_amber_rounded,
                          color: colorScheme.onTertiaryContainer,
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Expanded(
                          child: Text(
                            'Se cruza con: ${conflicts.map((c) => c.otherTaskTitle).join(', ')}. Igual puedes guardarla.',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colorScheme.onTertiaryContainer,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.sm),
                Text('Prioridad', style: theme.textTheme.labelLarge),
                const SizedBox(height: AppSpacing.xxs),
                SegmentedButton<TaskPriority>(
                  segments: const [
                    ButtonSegment(
                      value: TaskPriority.low,
                      label: Text('Baja'),
                    ),
                    ButtonSegment(
                      value: TaskPriority.medium,
                      label: Text('Media'),
                    ),
                    ButtonSegment(
                      value: TaskPriority.high,
                      label: Text('Alta'),
                    ),
                  ],
                  selected: {_priority},
                  onSelectionChanged: (selection) {
                    setState(() => _priority = selection.first);
                  },
                ),
                if (categories.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.sm),
                  DropdownButtonFormField<String?>(
                    initialValue: _categoryId,
                    decoration: const InputDecoration(
                      labelText: 'Categoría (opcional)',
                      border: OutlineInputBorder(),
                    ),
                    items: [
                      const DropdownMenuItem<String?>(
                        value: null,
                        child: Text('Sin categoría'),
                      ),
                      for (final category in categories)
                        DropdownMenuItem<String?>(
                          value: category.id,
                          child: Text(category.name),
                        ),
                    ],
                    onChanged: (value) => setState(() => _categoryId = value),
                  ),
                ],
                const SizedBox(height: AppSpacing.md),
                FilledButton(
                  onPressed: _saving ? null : _save,
                  child: Text(
                    widget.existingTask == null ? 'Guardar tarea' : 'Actualizar',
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
