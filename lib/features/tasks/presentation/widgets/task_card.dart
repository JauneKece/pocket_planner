import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../domain/entities/task.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/constants.dart';
import '../../../categories/domain/entities/category.dart';
import '../../../categories/presentation/bloc/category_bloc.dart';
import 'badges.dart';

class TaskCard extends StatelessWidget {
  final Task task;
  final VoidCallback onTap;
  final VoidCallback? onDelete;
  final VoidCallback? onComplete;
  final Category? category;

  const TaskCard({
    Key? key,
    required this.task,
    required this.onTap,
    this.onDelete,
    this.onComplete,
    this.category,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header: Title and Priority
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      task.title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  PriorityBadge(priority: task.priority),
                ],
              ),
              const SizedBox(height: 8),

              // Category badge (if available)
              if (task.categoryId != null)
                BlocBuilder<CategoryBloc, CategoryState>(
                  builder: (context, state) {
                    Category? displayCategory = category;

                    if (displayCategory == null &&
                        state is CategoryLoadedState) {
                      displayCategory = state.categories.firstWhere(
                        (cat) => cat.id == task.categoryId,
                        orElse: () => Category(
                          id: '',
                          name: 'Unknown',
                          color: Colors.grey.value,
                          createdAt: DateTime.now(),
                        ),
                      );
                    }

                    if (displayCategory != null &&
                        displayCategory.id.isNotEmpty) {
                      return Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Color(
                            displayCategory.color,
                          ).withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (displayCategory.icon != null) ...[
                              Text(
                                displayCategory.icon!,
                                style: const TextStyle(fontSize: 14),
                              ),
                              const SizedBox(width: 4),
                            ],
                            Text(
                              displayCategory.name,
                              style: TextStyle(
                                fontSize: 11,
                                color: Color(displayCategory.color),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      );
                    }
                    return const SizedBox();
                  },
                )
              else
                const SizedBox(height: 0),
              const SizedBox(height: 8),

              // Description (if available)
              if (task.description != null && task.description!.isNotEmpty)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.description!,
                      style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                  ],
                ),

              // Bottom row: Due date, Status, and Actions
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Due Date
                  if (task.dueDate != null)
                    Flexible(
                      child: Row(
                        children: [
                          const Icon(
                            Icons.calendar_today,
                            size: 14,
                            color: AppColors.grey500,
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              DateFormat('dd MMM yyyy').format(task.dueDate!),
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.grey500,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(width: 8),

                  // Status Badge
                  StatusBadge(status: task.status),

                  const SizedBox(width: 8),

                  // Actions
                  PopupMenuButton<String>(
                    onSelected: (value) {
                      if (value == 'complete' && onComplete != null) {
                        onComplete!();
                      } else if (value == 'delete' && onDelete != null) {
                        onDelete!();
                      }
                    },
                    itemBuilder: (BuildContext context) => [
                      if (task.status != AppConstants.taskStatusDone)
                        const PopupMenuItem(
                          value: 'complete',
                          child: Text('Complete'),
                        ),
                      const PopupMenuItem(
                        value: 'delete',
                        child: Text('Delete'),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
