import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/task.dart';
import '../bloc/task_bloc.dart';
import '../widgets/task_card.dart';
import 'add_edit_task_screen.dart';
import '../../../categories/presentation/bloc/category_bloc.dart';
import '../../../categories/domain/entities/category.dart';

class TaskListScreen extends StatefulWidget {
  const TaskListScreen({Key? key}) : super(key: key);

  @override
  State<TaskListScreen> createState() => _TaskListScreenState();
}

class _TaskListScreenState extends State<TaskListScreen> {
  String? _selectedCategoryFilter;
  Map<String, Category> _categoryMap = {};

  @override
  void initState() {
    super.initState();
    context.read<TaskBloc>().add(LoadTasksEvent());
    context.read<CategoryBloc>().add(const LoadCategoriesEvent());
  }

  void _showDeleteConfirmation(BuildContext context, Task task) {
    showDialog(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: const Text('Delete Task'),
        content: Text('Are you sure you want to delete "${task.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              context.read<TaskBloc>().add(DeleteTaskEvent(task.id));
              Navigator.of(context).pop();
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tasks'), centerTitle: false),
      body: BlocBuilder<CategoryBloc, CategoryState>(
        builder: (context, categoryState) {
          if (categoryState is CategoryLoadedState) {
            _categoryMap = {
              for (var cat in categoryState.categories) cat.id: cat,
            };
          }

          return RefreshIndicator(
            onRefresh: () async {
              context.read<TaskBloc>().add(RefreshTasksEvent());
              context.read<CategoryBloc>().add(const LoadCategoriesEvent());
            },
            child: Column(
              children: [
                // Category Filter
                if (categoryState is CategoryLoadedState &&
                    categoryState.categories.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          // All Categories option
                          GestureDetector(
                            onTap: () {
                              setState(() => _selectedCategoryFilter = null);
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              margin: const EdgeInsets.only(right: 8),
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: _selectedCategoryFilter == null
                                      ? Colors.blue
                                      : Colors.grey[300]!,
                                  width: _selectedCategoryFilter == null
                                      ? 2
                                      : 1,
                                ),
                                borderRadius: BorderRadius.circular(20),
                                color: _selectedCategoryFilter == null
                                    ? Colors.blue.withValues(alpha: 0.1)
                                    : Colors.transparent,
                              ),
                              child: const Text(
                                'All',
                                style: TextStyle(fontSize: 12),
                              ),
                            ),
                          ),
                          // Category filters
                          ...categoryState.categories.map((category) {
                            final isSelected =
                                _selectedCategoryFilter == category.id;
                            return GestureDetector(
                              onTap: () {
                                setState(
                                  () => _selectedCategoryFilter = isSelected
                                      ? null
                                      : category.id,
                                );
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                                margin: const EdgeInsets.only(right: 8),
                                decoration: BoxDecoration(
                                  color: Color(
                                    category.color,
                                  ).withValues(alpha: isSelected ? 0.8 : 0.2),
                                  border: Border.all(
                                    color: Color(category.color),
                                    width: isSelected ? 2 : 1,
                                  ),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    if (category.icon != null) ...[
                                      Text(
                                        category.icon!,
                                        style: const TextStyle(fontSize: 14),
                                      ),
                                      const SizedBox(width: 4),
                                    ],
                                    Text(
                                      category.name,
                                      style: TextStyle(
                                        color: Color(category.color),
                                        fontWeight: isSelected
                                            ? FontWeight.bold
                                            : FontWeight.normal,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }).toList(),
                        ],
                      ),
                    ),
                  ),
                // Task list
                Expanded(
                  child: BlocBuilder<TaskBloc, TaskState>(
                    builder: (context, state) {
                      if (state is TaskLoading) {
                        return const Center(child: CircularProgressIndicator());
                      } else if (state is TaskLoaded) {
                        // Filter tasks by category
                        final filteredTasks = _selectedCategoryFilter == null
                            ? state.tasks
                            : state.tasks
                                  .where(
                                    (task) =>
                                        task.categoryId ==
                                        _selectedCategoryFilter,
                                  )
                                  .toList();

                        if (filteredTasks.isEmpty) {
                          return Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(
                                  Icons.task_alt,
                                  size: 64,
                                  color: Colors.grey,
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  _selectedCategoryFilter == null
                                      ? 'No tasks yet'
                                      : 'No tasks in this category',
                                ),
                                const SizedBox(height: 16),
                                ElevatedButton(
                                  onPressed: () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (context) =>
                                            const AddEditTaskScreen(),
                                      ),
                                    );
                                  },
                                  child: const Text('Create Task'),
                                ),
                              ],
                            ),
                          );
                        }

                        return ListView.builder(
                          itemCount: filteredTasks.length,
                          itemBuilder: (context, index) {
                            final task = filteredTasks[index];
                            final category = _categoryMap[task.categoryId];
                            return TaskCard(
                              task: task,
                              category: category,
                              onTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        AddEditTaskScreen(task: task),
                                  ),
                                );
                              },
                              onDelete: () =>
                                  _showDeleteConfirmation(context, task),
                              onComplete: () {
                                context.read<TaskBloc>().add(
                                  CompleteTaskEvent(task.id),
                                );
                              },
                            );
                          },
                        );
                      } else if (state is TaskError) {
                        return Center(child: Text('Error: ${state.message}'));
                      }
                      return const SizedBox();
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (context) => const AddEditTaskScreen()),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
