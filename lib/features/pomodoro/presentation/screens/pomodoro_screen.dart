import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/pomodoro_bloc.dart';
import '../widgets/pomodoro_progress_circle.dart';
import '../widgets/pomodoro_controls_widget.dart';
import '../../../tasks/presentation/bloc/task_bloc.dart';
import '../../../tasks/domain/entities/task.dart';

class PomodoroScreen extends StatefulWidget {
  final String? taskId;

  const PomodoroScreen({super.key, this.taskId});

  @override
  State<PomodoroScreen> createState() => _PomodoroScreenState();
}

class _PomodoroScreenState extends State<PomodoroScreen>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Initialize Pomodoro
    context.read<PomodoroBloc>().add(PomodoroInitialize(taskId: widget.taskId));
    // Load tasks for task selector
    context.read<TaskBloc>().add(LoadTasksEvent());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pomodoro Timer'),
        centerTitle: true,
        elevation: 0,
      ),
      body: BlocBuilder<PomodoroBloc, PomodoroState>(
        builder: (context, state) {
          return SingleChildScrollView(
            child: Column(
              children: [
                const SizedBox(height: 24),
                // Timer circle
                _buildTimerCircle(context, state),
                const SizedBox(height: 32),
                // Controls
                _buildControls(context, state),
                const SizedBox(height: 32),
                // Task selector
                _buildTaskSelector(context, state),
                const SizedBox(height: 32),
                // History
                _buildHistory(context, state),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildTimerCircle(BuildContext context, PomodoroState state) {
    if (state is PomodoroIdleState) {
      return PomodoroProgressCircle(
        remainingSeconds: state.remainingSeconds,
        totalSeconds: state.workDuration,
        phase: state.phase.label,
      );
    } else if (state is PomodoroRunningState) {
      return PomodoroProgressCircle(
        remainingSeconds: state.remainingSeconds,
        totalSeconds: 1500, // Default work duration
        phase: state.phase.label,
      );
    } else if (state is PomodoroTimerUpdatedState) {
      return PomodoroProgressCircle(
        remainingSeconds: state.remainingSeconds,
        totalSeconds: 1500,
        phase: state.phase.label,
      );
    } else if (state is PomodoroPhaseCompletedState) {
      return Column(
        children: [
          PomodoroProgressCircle(
            remainingSeconds: 0,
            totalSeconds: 1,
            phase: state.completedPhase.label,
          ),
          const SizedBox(height: 16),
          Text(
            'Phase completed!',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: Colors.green,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Next: ${state.nextPhase.label}',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      );
    } else if (state is PomodoroLoadingState) {
      return const CircularProgressIndicator();
    } else if (state is PomodoroErrorState) {
      return Text('Error: ${state.message}');
    }

    return const SizedBox();
  }

  Widget _buildControls(BuildContext context, PomodoroState state) {
    bool isRunning = false;
    if (state is PomodoroRunningState || state is PomodoroTimerUpdatedState) {
      isRunning = true;
    }

    return PomodoroControlsWidget(
      isRunning: isRunning,
      onPlayPressed: () {
        context.read<PomodoroBloc>().add(const PomodoroStart());
      },
      onPausePressed: () {
        context.read<PomodoroBloc>().add(const PausePomodoroTimer());
      },
      onSkipPressed: () {
        context.read<PomodoroBloc>().add(const SkipPomodoroPhase());
      },
      onResetPressed: () {
        context.read<PomodoroBloc>().add(const ResetPomodoroTimer());
      },
    );
  }

  Widget _buildTaskSelector(BuildContext context, PomodoroState state) {
    String? selectedTaskId;
    if (state is PomodoroIdleState) {
      selectedTaskId = state.selectedTaskId;
    } else if (state is PomodoroRunningState) {
      selectedTaskId = state.selectedTaskId;
    } else if (state is PomodoroTimerUpdatedState) {
      selectedTaskId = state.selectedTaskId;
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Select Task for Pomodoro',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          BlocBuilder<TaskBloc, TaskState>(
            builder: (context, taskState) {
              if (taskState is TaskLoaded) {
                final tasks = taskState.tasks
                    .where((task) => task.status != 'done')
                    .toList();

                return Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: tasks.isEmpty
                      ? Padding(
                          padding: const EdgeInsets.all(12),
                          child: Text(
                            'No tasks available',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        )
                      : DropdownButton<String>(
                          isExpanded: true,
                          value: selectedTaskId,
                          underline: const SizedBox(),
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          onChanged: (String? newValue) {
                            if (newValue != null) {
                              context.read<PomodoroBloc>().add(
                                SetTaskForSession(newValue),
                              );
                            }
                          },
                          items: [
                            DropdownMenuItem<String>(
                              value: null,
                              child: Text(
                                'No task selected',
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                            ),
                            ...tasks.map((Task task) {
                              return DropdownMenuItem<String>(
                                value: task.id,
                                child: Text(
                                  task.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                              );
                            }),
                          ],
                        ),
                );
              } else if (taskState is TaskLoading) {
                return Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  padding: const EdgeInsets.all(12),
                  child: const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                );
              } else {
                return Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  padding: const EdgeInsets.all(12),
                  child: Text(
                    selectedTaskId ?? 'No task selected',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                );
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildHistory(BuildContext context, PomodoroState state) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Recent Sessions',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          if (state is PomodoroHistoryLoadedState)
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: state.sessions.length,
              itemBuilder: (context, index) {
                return const Text('Session'); // Placeholder
              },
            )
          else
            const Text('No sessions yet'),
        ],
      ),
    );
  }
}
