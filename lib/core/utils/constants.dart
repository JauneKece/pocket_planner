class AppConstants {
  // Task Status
  static const String taskStatusTodo = 'todo';
  static const String taskStatusInProgress = 'in_progress';
  static const String taskStatusDone = 'done';

  static const List<String> taskStatuses = [
    taskStatusTodo,
    taskStatusInProgress,
    taskStatusDone,
  ];

  // Priority Levels
  static const int priorityLow = 1;
  static const int priorityMedium = 2;
  static const int priorityHigh = 3;

  static const Map<int, String> priorityLabels = {
    priorityLow: 'Low',
    priorityMedium: 'Medium',
    priorityHigh: 'High',
  };

  // Eisenhower Matrix
  static const int importanceNotImportant = 0;
  static const int importanceImportant = 1;

  static const int urgencyNotUrgent = 0;
  static const int urgencyUrgent = 1;

  // Habit Frequency
  static const String frequencyDaily = 'daily';
  static const String frequencyWeekly = 'weekly';

  // Pomodoro Durations (in seconds)
  static const int pomodoroDurationFocus = 1500; // 25 minutes
  static const int pomodoroDurationShortBreak = 300; // 5 minutes
  static const int pomodoroDurationLongBreak = 900; // 15 minutes

  // Error Messages
  static const String errorLoadingData = 'Error loading data';
  static const String errorSavingData = 'Error saving data';
  static const String errorDeletingData = 'Error deleting data';
  static const String errorInvalidInput = 'Invalid input';
}

class AppDimensions {
  // Padding
  static const double paddingXSmall = 4.0;
  static const double paddingSmall = 8.0;
  static const double paddingMedium = 16.0;
  static const double paddingLarge = 24.0;
  static const double paddingXLarge = 32.0;

  // Border Radius
  static const double borderRadiusSmall = 4.0;
  static const double borderRadiusMedium = 8.0;
  static const double borderRadiusLarge = 12.0;
  static const double borderRadiusXLarge = 16.0;

  // Icon Sizes
  static const double iconSizeSmall = 16.0;
  static const double iconSizeMedium = 24.0;
  static const double iconSizeLarge = 32.0;
  static const double iconSizeXLarge = 48.0;

  // Button Heights
  static const double buttonHeight = 48.0;
  static const double buttonHeightSmall = 36.0;
}
