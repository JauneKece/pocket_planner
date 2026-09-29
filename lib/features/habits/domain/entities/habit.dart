import 'package:equatable/equatable.dart';

class Habit extends Equatable {
  final String id;
  final String name;
  final String? description;
  final String frequency; // daily, weekly
  final int target; // target count untuk mencapai hari ini
  final int color; // ARGB color value
  final String? icon; // emoji atau icon name
  final bool active;
  final DateTime createdAt;
  /// Daily reminder time in "HH:mm" format (e.g., "08:00"). Null = no reminder.
  final String? reminderTime;

  const Habit({
    required this.id,
    required this.name,
    this.description,
    required this.frequency,
    required this.target,
    required this.color,
    this.icon,
    required this.active,
    required this.createdAt,
    this.reminderTime,
  });

  Habit copyWith({
    String? id,
    String? name,
    String? description,
    String? frequency,
    int? target,
    int? color,
    String? icon,
    bool? active,
    DateTime? createdAt,
    Object? reminderTime = _sentinel,
  }) {
    return Habit(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      frequency: frequency ?? this.frequency,
      target: target ?? this.target,
      color: color ?? this.color,
      icon: icon ?? this.icon,
      active: active ?? this.active,
      createdAt: createdAt ?? this.createdAt,
      reminderTime: reminderTime == _sentinel
          ? this.reminderTime
          : reminderTime as String?,
    );
  }

  @override
  List<Object?> get props => [
    id,
    name,
    description,
    frequency,
    target,
    color,
    icon,
    active,
    createdAt,
    reminderTime,
  ];
}

/// Sentinel object untuk copyWith nullable field
const _sentinel = Object();
