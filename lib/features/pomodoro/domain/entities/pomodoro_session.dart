import 'package:equatable/equatable.dart';

class PomodoroSession extends Equatable {
  final String id;
  final String? taskId;
  final DateTime startTime;
  final DateTime? endTime;
  final int duration; // dalam detik (default 1500 = 25 menit)
  final bool completed;

  const PomodoroSession({
    required this.id,
    this.taskId,
    required this.startTime,
    this.endTime,
    required this.duration,
    required this.completed,
  });

  PomodoroSession copyWith({
    String? id,
    String? taskId,
    DateTime? startTime,
    DateTime? endTime,
    int? duration,
    bool? completed,
  }) {
    return PomodoroSession(
      id: id ?? this.id,
      taskId: taskId ?? this.taskId,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      duration: duration ?? this.duration,
      completed: completed ?? this.completed,
    );
  }

  @override
  List<Object?> get props => [
    id,
    taskId,
    startTime,
    endTime,
    duration,
    completed,
  ];
}
