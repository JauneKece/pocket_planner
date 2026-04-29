import 'package:equatable/equatable.dart';

class HabitStats extends Equatable {
  final int totalHabits;
  final int activeHabits;
  final int completedToday;
  final double completionRateToday; // 0.0 - 1.0
  final int completedThisWeek;
  final double completionRateThisWeek; // 0.0 - 1.0
  final Map<String, double> habitCompletionRates; // habitId -> completion rate
  final Map<String, int> habitStreaks; // habitId -> streak count

  const HabitStats({
    required this.totalHabits,
    required this.activeHabits,
    required this.completedToday,
    required this.completionRateToday,
    required this.completedThisWeek,
    required this.completionRateThisWeek,
    required this.habitCompletionRates,
    required this.habitStreaks,
  });

  @override
  List<Object?> get props => [
    totalHabits,
    activeHabits,
    completedToday,
    completionRateToday,
    completedThisWeek,
    completionRateThisWeek,
    habitCompletionRates,
    habitStreaks,
  ];
}
