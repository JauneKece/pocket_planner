import 'package:equatable/equatable.dart';

class TaskStats extends Equatable {
  final int totalTasks;
  final int completedTasks;
  final int completedToday;
  final int completedThisWeek;
  final int completedThisMonth;
  final double completionRate; // 0.0 - 1.0
  final Map<DateTime, int> dailyCompletion; // date -> count of completed tasks
  final Map<String, int> priorityBreakdown; // priority -> count

  const TaskStats({
    required this.totalTasks,
    required this.completedTasks,
    required this.completedToday,
    required this.completedThisWeek,
    required this.completedThisMonth,
    required this.completionRate,
    required this.dailyCompletion,
    required this.priorityBreakdown,
  });

  @override
  List<Object?> get props => [
    totalTasks,
    completedTasks,
    completedToday,
    completedThisWeek,
    completedThisMonth,
    completionRate,
    dailyCompletion,
    priorityBreakdown,
  ];
}
