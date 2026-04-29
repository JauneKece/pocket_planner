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
  ];
}
