import 'package:equatable/equatable.dart';

class HabitLog extends Equatable {
  final String id;
  final String habitId;
  final String logDate; // format: YYYY-MM-DD
  final bool completed;
  final String? note;

  const HabitLog({
    required this.id,
    required this.habitId,
    required this.logDate,
    required this.completed,
    this.note,
  });

  HabitLog copyWith({
    String? id,
    String? habitId,
    String? logDate,
    bool? completed,
    String? note,
  }) {
    return HabitLog(
      id: id ?? this.id,
      habitId: habitId ?? this.habitId,
      logDate: logDate ?? this.logDate,
      completed: completed ?? this.completed,
      note: note ?? this.note,
    );
  }

  @override
  List<Object?> get props => [id, habitId, logDate, completed, note];
}
