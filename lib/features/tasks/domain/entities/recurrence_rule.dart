import 'package:equatable/equatable.dart';

/// Represents the frequency of recurring tasks
enum RecurrenceFrequency { daily, weekly, biweekly, monthly, yearly }

/// Represents a recurrence rule for repeating tasks
class RecurrenceRule extends Equatable {
  final String id;
  final String taskId;
  final RecurrenceFrequency frequency;
  final int interval; // Every N days/weeks/months
  final DateTime? endDate; // When recurrence should stop
  final int? maxOccurrences; // Max number of occurrences
  final List<int> daysOfWeek; // 0-6 (Mon-Sun) for weekly recurrence
  final DateTime createdAt;
  final DateTime updatedAt;

  const RecurrenceRule({
    required this.id,
    required this.taskId,
    required this.frequency,
    this.interval = 1,
    this.endDate,
    this.maxOccurrences,
    this.daysOfWeek = const [],
    required this.createdAt,
    required this.updatedAt,
  });

  RecurrenceRule copyWith({
    String? id,
    String? taskId,
    RecurrenceFrequency? frequency,
    int? interval,
    DateTime? endDate,
    int? maxOccurrences,
    List<int>? daysOfWeek,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return RecurrenceRule(
      id: id ?? this.id,
      taskId: taskId ?? this.taskId,
      frequency: frequency ?? this.frequency,
      interval: interval ?? this.interval,
      endDate: endDate ?? this.endDate,
      maxOccurrences: maxOccurrences ?? this.maxOccurrences,
      daysOfWeek: daysOfWeek ?? this.daysOfWeek,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
    id,
    taskId,
    frequency,
    interval,
    endDate,
    maxOccurrences,
    daysOfWeek,
    createdAt,
    updatedAt,
  ];
}
