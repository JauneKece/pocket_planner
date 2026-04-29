import 'package:equatable/equatable.dart';

class DailyStats extends Equatable {
  final DateTime date;
  final int tasksCompleted;
  final int pomodoroMinutes;
  final int habitCompleted;
  final int habitTotal;

  const DailyStats({
    required this.date,
    required this.tasksCompleted,
    required this.pomodoroMinutes,
    required this.habitCompleted,
    required this.habitTotal,
  });

  @override
  List<Object?> get props => [
    date,
    tasksCompleted,
    pomodoroMinutes,
    habitCompleted,
    habitTotal,
  ];
}
