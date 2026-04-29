import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/constants.dart';

class PriorityBadge extends StatelessWidget {
  final int priority;
  final double? fontSize;

  const PriorityBadge({Key? key, required this.priority, this.fontSize = 12})
    : super(key: key);

  @override
  Widget build(BuildContext context) {
    late Color backgroundColor;
    late Color textColor;
    late String label;

    switch (priority) {
      case AppConstants.priorityLow:
        backgroundColor = AppColors.priorityLow.withOpacity(0.2);
        textColor = AppColors.priorityLow;
        label = 'Low';
        break;
      case AppConstants.priorityMedium:
        backgroundColor = AppColors.priorityMedium.withOpacity(0.2);
        textColor = AppColors.priorityMedium;
        label = 'Medium';
        break;
      case AppConstants.priorityHigh:
        backgroundColor = AppColors.priorityHigh.withOpacity(0.2);
        textColor = AppColors.priorityHigh;
        label = 'High';
        break;
      default:
        backgroundColor = AppColors.grey200;
        textColor = AppColors.grey700;
        label = 'Unknown';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(AppDimensions.borderRadiusSmall),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: fontSize,
          fontWeight: FontWeight.w600,
          color: textColor,
        ),
      ),
    );
  }
}

class StatusBadge extends StatelessWidget {
  final String status;
  final double? fontSize;

  const StatusBadge({Key? key, required this.status, this.fontSize = 12})
    : super(key: key);

  @override
  Widget build(BuildContext context) {
    late Color backgroundColor;
    late Color textColor;
    late String label;

    switch (status) {
      case AppConstants.taskStatusTodo:
        backgroundColor = AppColors.info.withOpacity(0.2);
        textColor = AppColors.info;
        label = 'To Do';
        break;
      case AppConstants.taskStatusInProgress:
        backgroundColor = AppColors.warning.withOpacity(0.2);
        textColor = AppColors.warning;
        label = 'In Progress';
        break;
      case AppConstants.taskStatusDone:
        backgroundColor = AppColors.success.withOpacity(0.2);
        textColor = AppColors.success;
        label = 'Done';
        break;
      default:
        backgroundColor = AppColors.grey200;
        textColor = AppColors.grey700;
        label = 'Unknown';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(AppDimensions.borderRadiusSmall),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: fontSize,
          fontWeight: FontWeight.w600,
          color: textColor,
        ),
      ),
    );
  }
}
