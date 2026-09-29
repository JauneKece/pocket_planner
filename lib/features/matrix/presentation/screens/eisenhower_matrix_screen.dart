import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../tasks/domain/entities/task.dart';
import '../../../tasks/presentation/bloc/task_bloc.dart';
import '../widgets/quadrant_card.dart';

class EisenhowerMatrixScreen extends StatefulWidget {
  const EisenhowerMatrixScreen({super.key});

  @override
  State<EisenhowerMatrixScreen> createState() => _EisenhowerMatrixScreenState();
}

class _EisenhowerMatrixScreenState extends State<EisenhowerMatrixScreen> {
  @override
  void initState() {
    super.initState();
    context.read<TaskBloc>().add(LoadTasksEvent());
  }

  List<Task> _getTasksByQuadrant(
    List<Task> tasks,
    int urgency,
    int importance,
  ) {
    return tasks.where((task) {
      return task.urgency == urgency && task.importance == importance;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Eisenhower Matrix'),
        centerTitle: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => context.read<TaskBloc>().add(LoadTasksEvent()),
            tooltip: 'Refresh Matrix',
          ),
        ],
      ),
      body: BlocBuilder<TaskBloc, TaskState>(
        builder: (context, state) {
          if (state is TaskLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is TaskLoaded) {
            final urgentImportantTasks = _getTasksByQuadrant(state.tasks, 1, 1);
            final notUrgentImportantTasks = _getTasksByQuadrant(
              state.tasks,
              0,
              1,
            );
            final urgentNotImportantTasks = _getTasksByQuadrant(
              state.tasks,
              1,
              0,
            );
            final notUrgentNotImportantTasks = _getTasksByQuadrant(
              state.tasks,
              0,
              0,
            );

            return LayoutBuilder(
              builder: (context, constraints) {
                final quadrantHeight = (constraints.maxHeight - 100) / 2;
                final effectiveHeight = quadrantHeight < 280.0
                    ? 280.0
                    : quadrantHeight;

                return SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Header description banner
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.primaryContainer
                                .withValues(alpha: 0.3),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: theme.colorScheme.primary.withValues(
                                alpha: 0.15,
                              ),
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.lightbulb_outline,
                                color: theme.colorScheme.primary,
                                size: 20,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  'Prioritize tasks effectively based on Urgency and Importance.',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                    color: theme.colorScheme.onSurface,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),

                        // Quadrants Grid
                        SizedBox(
                          height: effectiveHeight,
                          child: Row(
                            children: [
                              Expanded(
                                child: QuadrantCard(
                                  title: 'Do First',
                                  subtitle: 'Urgent & Important',
                                  icon: Icons.local_fire_department,
                                  color: const Color(0xFFEF4444),
                                  tasks: urgentImportantTasks,
                                  quadrantId: 1,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: QuadrantCard(
                                  title: 'Schedule',
                                  subtitle: 'Not Urgent & Important',
                                  icon: Icons.calendar_today,
                                  color: const Color(0xFF3B82F6),
                                  tasks: notUrgentImportantTasks,
                                  quadrantId: 2,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),
                        SizedBox(
                          height: effectiveHeight,
                          child: Row(
                            children: [
                              Expanded(
                                child: QuadrantCard(
                                  title: 'Delegate',
                                  subtitle: 'Urgent & Not Important',
                                  icon: Icons.people_outline,
                                  color: const Color(0xFFF59E0B),
                                  tasks: urgentNotImportantTasks,
                                  quadrantId: 3,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: QuadrantCard(
                                  title: 'Eliminate',
                                  subtitle: 'Not Urgent & Not Important',
                                  icon: Icons.delete_outline,
                                  color: const Color(0xFF6B7280),
                                  tasks: notUrgentNotImportantTasks,
                                  quadrantId: 4,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          } else if (state is TaskError) {
            return Center(child: Text('Error: ${state.message}'));
          }
          return const SizedBox();
        },
      ),
    );
  }
}
