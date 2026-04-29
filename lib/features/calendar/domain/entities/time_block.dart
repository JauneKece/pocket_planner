import 'package:equatable/equatable.dart';

class TimeBlock extends Equatable {
  final String id;
  final String title;
  final DateTime startTime;
  final DateTime endTime;
  final int? color; // ARGB color value
  final String? taskId;
  final String? note;

  const TimeBlock({
    required this.id,
    required this.title,
    required this.startTime,
    required this.endTime,
    this.color,
    this.taskId,
    this.note,
  });

  TimeBlock copyWith({
    String? id,
    String? title,
    DateTime? startTime,
    DateTime? endTime,
    int? color,
    String? taskId,
    String? note,
  }) {
    return TimeBlock(
      id: id ?? this.id,
      title: title ?? this.title,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      color: color ?? this.color,
      taskId: taskId ?? this.taskId,
      note: note ?? this.note,
    );
  }

  Duration get duration => endTime.difference(startTime);

  bool overlaps(TimeBlock other) {
    return startTime.isBefore(other.endTime) &&
        endTime.isAfter(other.startTime);
  }

  @override
  List<Object?> get props => [
    id,
    title,
    startTime,
    endTime,
    color,
    taskId,
    note,
  ];
}
