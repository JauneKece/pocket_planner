import 'package:equatable/equatable.dart';

class DailyScheduleItem extends Equatable {
  final String id;
  final String taskId;
  final String scheduledDate; // Format: YYYY-MM-DD
  final String startTime; // Format: HH:mm (e.g., "09:00")
  final String endTime; // Format: HH:mm (e.g., "11:00")
  final String? notes;
  final bool completed;
  final DateTime createdAt;
  final DateTime updatedAt;

  const DailyScheduleItem({
    required this.id,
    required this.taskId,
    required this.scheduledDate,
    required this.startTime,
    required this.endTime,
    this.notes,
    this.completed = false,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Get duration in minutes
  int getDurationMinutes() {
    final startParts = startTime.split(':');
    final endParts = endTime.split(':');
    
    final startHours = int.parse(startParts[0]);
    final startMinutes = int.parse(startParts[1]);
    final endHours = int.parse(endParts[0]);
    final endMinutes = int.parse(endParts[1]);
    
    final startTotalMinutes = startHours * 60 + startMinutes;
    final endTotalMinutes = endHours * 60 + endMinutes;
    
    return endTotalMinutes - startTotalMinutes;
  }

  DailyScheduleItem copyWith({
    String? id,
    String? taskId,
    String? scheduledDate,
    String? startTime,
    String? endTime,
    String? notes,
    bool? completed,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return DailyScheduleItem(
      id: id ?? this.id,
      taskId: taskId ?? this.taskId,
      scheduledDate: scheduledDate ?? this.scheduledDate,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      notes: notes ?? this.notes,
      completed: completed ?? this.completed,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
    id,
    taskId,
    scheduledDate,
    startTime,
    endTime,
    notes,
    completed,
    createdAt,
    updatedAt,
  ];
}

class ScheduleConflict extends Equatable {
  final String id;
  final String scheduleItemId;
  final String timeBlockId;
  final String conflictType; // 'overlap', 'adjacent', 'warning'
  final bool resolved;
  final String? resolutionAction;
  final DateTime createdAt;

  const ScheduleConflict({
    required this.id,
    required this.scheduleItemId,
    required this.timeBlockId,
    required this.conflictType,
    this.resolved = false,
    this.resolutionAction,
    required this.createdAt,
  });

  ScheduleConflict copyWith({
    String? id,
    String? scheduleItemId,
    String? timeBlockId,
    String? conflictType,
    bool? resolved,
    String? resolutionAction,
    DateTime? createdAt,
  }) {
    return ScheduleConflict(
      id: id ?? this.id,
      scheduleItemId: scheduleItemId ?? this.scheduleItemId,
      timeBlockId: timeBlockId ?? this.timeBlockId,
      conflictType: conflictType ?? this.conflictType,
      resolved: resolved ?? this.resolved,
      resolutionAction: resolutionAction ?? this.resolutionAction,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [
    id,
    scheduleItemId,
    timeBlockId,
    conflictType,
    resolved,
    resolutionAction,
    createdAt,
  ];
}
