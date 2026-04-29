import 'package:equatable/equatable.dart';

class Task extends Equatable {
  final String id;
  final String title;
  final String? description;
  final int priority; // 1=Low, 2=Medium, 3=High
  final int urgency; // 0=Not Urgent, 1=Urgent
  final int importance; // 0=Not Important, 1=Important
  final String status; // todo, in_progress, done
  final DateTime? dueDate;
  final String? categoryId;
  final String? parentId;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Task({
    required this.id,
    required this.title,
    this.description,
    required this.priority,
    required this.urgency,
    required this.importance,
    required this.status,
    this.dueDate,
    this.categoryId,
    this.parentId,
    required this.createdAt,
    required this.updatedAt,
  });

  Task copyWith({
    String? id,
    String? title,
    String? description,
    int? priority,
    int? urgency,
    int? importance,
    String? status,
    DateTime? dueDate,
    String? categoryId,
    String? parentId,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      priority: priority ?? this.priority,
      urgency: urgency ?? this.urgency,
      importance: importance ?? this.importance,
      status: status ?? this.status,
      dueDate: dueDate ?? this.dueDate,
      categoryId: categoryId ?? this.categoryId,
      parentId: parentId ?? this.parentId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
    id,
    title,
    description,
    priority,
    urgency,
    importance,
    status,
    dueDate,
    categoryId,
    parentId,
    createdAt,
    updatedAt,
  ];
}
