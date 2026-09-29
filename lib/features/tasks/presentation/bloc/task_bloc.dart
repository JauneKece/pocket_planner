import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import '../../domain/entities/task.dart';
import '../../domain/usecases/get_tasks.dart';
import '../../domain/usecases/create_task.dart';
import '../../domain/usecases/update_task.dart';
import '../../domain/usecases/delete_task.dart';
import '../../domain/usecases/complete_task.dart';

import '../../../../shared/services/notification_service.dart';

part 'task_event.dart';
part 'task_state.dart';

class TaskBloc extends Bloc<TaskEvent, TaskState> {
  final GetTasks getTasks;
  final CreateTask createTask;
  final UpdateTask updateTask;
  final DeleteTask deleteTask;
  final CompleteTask completeTask;

  TaskBloc({
    required this.getTasks,
    required this.createTask,
    required this.updateTask,
    required this.deleteTask,
    required this.completeTask,
  }) : super(TaskInitial()) {
    on<LoadTasksEvent>(_onLoadTasks);
    on<LoadTasksByStatusEvent>(_onLoadTasksByStatus);
    on<CreateTaskEvent>(_onCreateTask);
    on<UpdateTaskEvent>(_onUpdateTask);
    on<DeleteTaskEvent>(_onDeleteTask);
    on<CompleteTaskEvent>(_onCompleteTask);
    on<RefreshTasksEvent>(_onRefreshTasks);
  }

  Future<void> _onLoadTasks(
    LoadTasksEvent event,
    Emitter<TaskState> emit,
  ) async {
    emit(TaskLoading());
    try {
      final tasks = await getTasks.call();
      emit(TaskLoaded(tasks));
    } catch (e) {
      emit(TaskError(e.toString()));
    }
  }

  Future<void> _onLoadTasksByStatus(
    LoadTasksByStatusEvent event,
    Emitter<TaskState> emit,
  ) async {
    emit(TaskLoading());
    try {
      final tasks = await getTasks.call();
      final filteredTasks = tasks
          .where((task) => task.status == event.status)
          .toList();
      emit(TaskLoaded(filteredTasks));
    } catch (e) {
      emit(TaskError(e.toString()));
    }
  }

  Future<void> _onCreateTask(
    CreateTaskEvent event,
    Emitter<TaskState> emit,
  ) async {
    try {
      await createTask.call(event.task);
      if (event.task.dueDate != null) {
        // FIX: await to ensure notification is scheduled before state change
        try {
          await NotificationService().scheduleTaskDeadlineNotification(
            taskId: event.task.id,
            taskTitle: event.task.title,
            deadline: event.task.dueDate!,
            isOneDayBefore: true,
          );
        } catch (e) {
          debugPrint('[TaskBloc] Failed to schedule deadline notification: $e');
        }
      }
      emit(TaskAdded(event.task));
      add(LoadTasksEvent());
    } catch (e) {
      emit(TaskError(e.toString()));
    }
  }

  Future<void> _onUpdateTask(
    UpdateTaskEvent event,
    Emitter<TaskState> emit,
  ) async {
    try {
      await updateTask.call(event.task);
      if (event.task.dueDate != null) {
        // FIX: await to ensure notification is rescheduled before state change
        try {
          await NotificationService().scheduleTaskDeadlineNotification(
            taskId: event.task.id,
            taskTitle: event.task.title,
            deadline: event.task.dueDate!,
            isOneDayBefore: true,
          );
        } catch (e) {
          debugPrint('[TaskBloc] Failed to reschedule deadline notification: $e');
        }
      }
      emit(TaskUpdated(event.task));
      add(LoadTasksEvent());
    } catch (e) {
      emit(TaskError(e.toString()));
    }
  }

  Future<void> _onDeleteTask(
    DeleteTaskEvent event,
    Emitter<TaskState> emit,
  ) async {
    try {
      await deleteTask.call(event.taskId);
      NotificationService().cancelNotificationById(event.taskId);
      emit(TaskDeleted(event.taskId));
      add(LoadTasksEvent());
    } catch (e) {
      emit(TaskError(e.toString()));
    }
  }

  Future<void> _onCompleteTask(
    CompleteTaskEvent event,
    Emitter<TaskState> emit,
  ) async {
    try {
      await completeTask.call(event.taskId);
      NotificationService().cancelNotificationById(event.taskId);
      emit(TaskCompleted(event.taskId));
      add(LoadTasksEvent());
    } catch (e) {
      emit(TaskError(e.toString()));
    }
  }

  Future<void> _onRefreshTasks(
    RefreshTasksEvent event,
    Emitter<TaskState> emit,
  ) async {
    add(LoadTasksEvent());
  }
}
