import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../tasks/domain/entities/task.dart';
import '../../../tasks/presentation/bloc/task_bloc.dart';
import '../widgets/quadrant_card.dart';

class EisenhowerMatrixScreen extends StatefulWidget {
  const EisenhowerMatrixScreen({Key? key}) : super(key: key);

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
    return Scaffold(
      appBar: AppBar(
        title: const Text('Eisenhower Matrix'),
        centerTitle: false,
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

            return SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Column(
                  children: [
                    // Header legend
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Text(
                            'Organize your tasks by urgency and importance',
                            style: TextStyle(fontSize: 14, color: Colors.grey),
                          ),
                        ],
                      ),
                    ),
                    // Matrix grid
                    Column(
                      children: [
                        // Top row
                        SizedBox(
                          height: 350,
                          child: Row(
                            children: [
                              // Quadrant 1: Urgent & Important (Do First)
                              Expanded(
                                child: QuadrantCard(
                                  title: 'Do First',
                                  subtitle: 'Urgent & Important',
                                  color: const Color(0xFFEF4444),
                                  tasks: urgentImportantTasks,
                                  quadrantId: 1,
                                ),
                              ),
                              const SizedBox(width: 8),
                              // Quadrant 2: Not Urgent & Important (Schedule)
                              Expanded(
                                child: QuadrantCard(
                                  title: 'Schedule',
                                  subtitle: 'Not Urgent & Important',
                                  color: const Color(0xFF3B82F6),
                                  tasks: notUrgentImportantTasks,
                                  quadrantId: 2,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                        // Bottom row
                        SizedBox(
                          height: 350,
                          child: Row(
                            children: [
                              // Quadrant 3: Urgent & Not Important (Delegate)
                              Expanded(
                                child: QuadrantCard(
                                  title: 'Delegate',
                                  subtitle: 'Urgent & Not Important',
                                  color: const Color(0xFFF59E0B),
                                  tasks: urgentNotImportantTasks,
                                  quadrantId: 3,
                                ),
                              ),
                              const SizedBox(width: 8),
                              // Quadrant 4: Not Urgent & Not Important (Eliminate)
                              Expanded(
                                child: QuadrantCard(
                                  title: 'Eliminate',
                                  subtitle: 'Not Urgent & Not Important',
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
                  ],
                ),
              ),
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
