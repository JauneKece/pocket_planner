import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';
import '../../domain/entities/task.dart';
import '../bloc/task_bloc.dart';
import '../../../../../core/utils/constants.dart';
import 'package:pocket_planner/features/categories/presentation/bloc/category_bloc.dart';
import 'package:pocket_planner/features/categories/domain/entities/category.dart';
import 'package:pocket_planner/features/categories/presentation/widgets/category_chip.dart';

class AddEditTaskScreen extends StatefulWidget {
  final Task? task;

  const AddEditTaskScreen({Key? key, this.task}) : super(key: key);

  @override
  State<AddEditTaskScreen> createState() => _AddEditTaskScreenState();
}

class _AddEditTaskScreenState extends State<AddEditTaskScreen> {
  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  int _priority = AppConstants.priorityMedium;
  int _urgency = AppConstants.urgencyNotUrgent;
  int _importance = AppConstants.importanceNotImportant;
  DateTime? _dueDate;
  String _status = AppConstants.taskStatusTodo;
  String? _selectedCategoryId;
  List<Category> _categories = [];

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.task?.title ?? '');
    _descriptionController = TextEditingController(
      text: widget.task?.description ?? '',
    );
    if (widget.task != null) {
      _priority = widget.task!.priority;
      _urgency = widget.task!.urgency;
      _importance = widget.task!.importance;
      _dueDate = widget.task!.dueDate;
      _status = widget.task!.status;
      _selectedCategoryId = widget.task!.categoryId;
    }
    // Load categories
    context.read<CategoryBloc>().add(const LoadCategoriesEvent());
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _saveTask() {
    if (_titleController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a task title')),
      );
      return;
    }

    final task = Task(
      id: widget.task?.id ?? const Uuid().v4(),
      title: _titleController.text,
      description: _descriptionController.text.isEmpty
          ? null
          : _descriptionController.text,
      priority: _priority,
      urgency: _urgency,
      importance: _importance,
      status: _status,
      dueDate: _dueDate,
      categoryId: _selectedCategoryId,
      createdAt: widget.task?.createdAt ?? DateTime.now(),
      updatedAt: DateTime.now(),
    );

    if (widget.task != null) {
      context.read<TaskBloc>().add(UpdateTaskEvent(task));
    } else {
      context.read<TaskBloc>().add(CreateTaskEvent(task));
    }

    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.task != null ? 'Edit Task' : 'New Task'),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Title
              TextField(
                controller: _titleController,
                decoration: const InputDecoration(
                  hintText: 'Task title',
                  labelText: 'Title',
                ),
              ),
              const SizedBox(height: 16),

              // Description
              TextField(
                controller: _descriptionController,
                decoration: const InputDecoration(
                  hintText: 'Task description',
                  labelText: 'Description',
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 24),

              // Priority
              Text('Priority', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: SegmentedButton<int>(
                      segments: const [
                        ButtonSegment(label: Text('Low'), value: 1),
                        ButtonSegment(label: Text('Medium'), value: 2),
                        ButtonSegment(label: Text('High'), value: 3),
                      ],
                      selected: {_priority},
                      onSelectionChanged: (Set<int> newSelection) {
                        setState(() => _priority = newSelection.first);
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Urgency & Importance
              Text(
                'Eisenhower Matrix',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              CheckboxListTile(
                title: const Text('Urgent'),
                value: _urgency == 1,
                onChanged: (value) {
                  setState(() => _urgency = value! ? 1 : 0);
                },
              ),
              CheckboxListTile(
                title: const Text('Important'),
                value: _importance == 1,
                onChanged: (value) {
                  setState(() => _importance = value! ? 1 : 0);
                },
              ),
              const SizedBox(height: 24),

              // Category
              Text('Category', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              BlocBuilder<CategoryBloc, CategoryState>(
                builder: (context, state) {
                  if (state is CategoryLoadedState) {
                    _categories = state.categories;
                    return SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          // None option
                          GestureDetector(
                            onTap: () {
                              setState(() => _selectedCategoryId = null);
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              margin: const EdgeInsets.only(right: 8),
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: _selectedCategoryId == null
                                      ? Colors.blue
                                      : Colors.grey[300]!,
                                  width: _selectedCategoryId == null ? 2 : 1,
                                ),
                                borderRadius: BorderRadius.circular(20),
                                color: _selectedCategoryId == null
                                    ? Colors.blue.withValues(alpha: 0.1)
                                    : Colors.transparent,
                              ),
                              child: const Text(
                                'None',
                                style: TextStyle(fontSize: 12),
                              ),
                            ),
                          ),
                          // Categories
                          ...state.categories.map((category) {
                            final isSelected =
                                _selectedCategoryId == category.id;
                            return GestureDetector(
                              onTap: () {
                                setState(
                                  () => _selectedCategoryId = category.id,
                                );
                              },
                              child: CategoryChip(
                                category: category,
                                selected: isSelected,
                              ),
                            );
                          }).toList(),
                        ],
                      ),
                    );
                  }
                  return const SizedBox(
                    height: 40,
                    child: Center(child: CircularProgressIndicator()),
                  );
                },
              ),
              const SizedBox(height: 24),

              // Due Date
              Text('Due Date', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      _dueDate != null
                          ? '${_dueDate!.year}-${_dueDate!.month.toString().padLeft(2, '0')}-${_dueDate!.day.toString().padLeft(2, '0')}'
                          : 'No date selected',
                    ),
                  ),
                  ElevatedButton(
                    onPressed: () async {
                      final date = await showDatePicker(
                        context: context,
                        initialDate: _dueDate ?? DateTime.now(),
                        firstDate: DateTime.now(),
                        lastDate: DateTime.now().add(const Duration(days: 365)),
                      );
                      if (date != null) {
                        setState(() => _dueDate = date);
                      }
                    },
                    child: const Text('Pick Date'),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Status
              Text('Status', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              DropdownButton<String>(
                value: _status,
                isExpanded: true,
                items: const [
                  DropdownMenuItem(
                    value: AppConstants.taskStatusTodo,
                    child: Text('To Do'),
                  ),
                  DropdownMenuItem(
                    value: AppConstants.taskStatusInProgress,
                    child: Text('In Progress'),
                  ),
                  DropdownMenuItem(
                    value: AppConstants.taskStatusDone,
                    child: Text('Done'),
                  ),
                ],
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _status = value);
                  }
                },
              ),
              const SizedBox(height: 32),

              // Save Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _saveTask,
                  child: const Text('Save Task'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
