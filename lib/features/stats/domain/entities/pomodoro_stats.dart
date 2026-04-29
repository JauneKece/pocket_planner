import 'package:equatable/equatable.dart';

class PomodoroStats extends Equatable {
  final int totalSessions;
  final int completedSessions;
  final int totalMinutes;
  final int sessionsToday;
  final int minutesToday;
  final int sessionsThisWeek;
  final int minutesThisWeek;
  final Map<DateTime, int> dailyMinutes; // date -> total minutes
  final Map<DateTime, int> dailySessions; // date -> session count

  const PomodoroStats({
    required this.totalSessions,
    required this.completedSessions,
    required this.totalMinutes,
    required this.sessionsToday,
    required this.minutesToday,
    required this.sessionsThisWeek,
    required this.minutesThisWeek,
    required this.dailyMinutes,
    required this.dailySessions,
  });

  @override
  List<Object?> get props => [
    totalSessions,
    completedSessions,
    totalMinutes,
    sessionsToday,
    minutesToday,
    sessionsThisWeek,
    minutesThisWeek,
    dailyMinutes,
    dailySessions,
  ];
}
