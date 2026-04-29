part of 'task_bloc.dart';

abstract class TaskEvent extends Equatable {
  const TaskEvent();
}

class LoadTasksEvent extends TaskEvent {
  @override
  List<Object?> get props => [];
}

class LoadTasksByStatusEvent extends TaskEvent {
  final String status;

  const LoadTasksByStatusEvent(this.status);

  @override
  List<Object?> get props => [status];
}

class CreateTaskEvent extends TaskEvent {
  final Task task;

  const CreateTaskEvent(this.task);

  @override
  List<Object?> get props => [task];
}

class UpdateTaskEvent extends TaskEvent {
  final Task task;

  const UpdateTaskEvent(this.task);

  @override
  List<Object?> get props => [task];
}

class DeleteTaskEvent extends TaskEvent {
  final String taskId;

  const DeleteTaskEvent(this.taskId);

  @override
  List<Object?> get props => [taskId];
}

class CompleteTaskEvent extends TaskEvent {
  final String taskId;

  const CompleteTaskEvent(this.taskId);

  @override
  List<Object?> get props => [taskId];
}

class RefreshTasksEvent extends TaskEvent {
  @override
  List<Object?> get props => [];
}
