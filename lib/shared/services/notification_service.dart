import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tzdata;

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();

  late FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin;
  late AndroidNotificationDetails _androidNotificationDetails;
  late DarwinNotificationDetails _iosNotificationDetails;

  factory NotificationService() {
    return _instance;
  }

  NotificationService._internal();

  Future<void> initializeNotifications() async {
    _flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();

    // Initialize timezone
    tzdata.initializeTimeZones();

    // Android configuration
    _androidNotificationDetails = const AndroidNotificationDetails(
      'pocket_planner_channel',
      'Pocket Planner Notifications',
      channelDescription:
          'Notifications for tasks, time blocks, and pomodoro sessions',
      importance: Importance.max,
      priority: Priority.high,
      enableVibration: true,
      playSound: true,
    );

    // iOS configuration
    _iosNotificationDetails = const DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    // Initialize plugin
    const AndroidInitializationSettings androidInitializationSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const DarwinInitializationSettings darwinInitializationSettings =
        DarwinInitializationSettings();

    const InitializationSettings initializationSettings =
        InitializationSettings(
          android: androidInitializationSettings,
          iOS: darwinInitializationSettings,
        );

    await _flutterLocalNotificationsPlugin.initialize(
      settings: initializationSettings,
      onDidReceiveNotificationResponse: (_) {},
    );
  }

  /// Request notification permissions (Android 13+ & iOS)
  Future<bool> requestPermissions() async {
    final androidImplementation =
        _flutterLocalNotificationsPlugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
    if (androidImplementation != null) {
      final granted = await androidImplementation.requestNotificationsPermission();
      return granted ?? false;
    }
    return true;
  }

  /// Show immediate notification for task deadline
  Future<void> showTaskDeadlineNotification({
    required String taskId,
    required String taskTitle,
    required String message,
  }) async {
    final notificationDetails = NotificationDetails(
      android: _androidNotificationDetails,
      iOS: _iosNotificationDetails,
    );

    await _flutterLocalNotificationsPlugin.show(
      id: taskId.hashCode,
      title: 'Task: $taskTitle',
      body: message,
      notificationDetails: notificationDetails,
    );
  }

  /// Schedule notification for task deadline (H-1 hari atau H-1 jam)
  Future<void> scheduleTaskDeadlineNotification({
    required String taskId,
    required String taskTitle,
    required DateTime deadline,
    required bool isOneDayBefore,
  }) async {
    final scheduledTime = isOneDayBefore
        ? deadline.subtract(const Duration(days: 1))
        : deadline.subtract(const Duration(hours: 1));

    if (scheduledTime.isBefore(DateTime.now())) {
      return; // Skip if time has already passed
    }

    final notificationDetails = NotificationDetails(
      android: _androidNotificationDetails,
      iOS: _iosNotificationDetails,
    );

    await _flutterLocalNotificationsPlugin.zonedSchedule(
      id: taskId.hashCode,
      title: 'Task Reminder: $taskTitle',
      body: isOneDayBefore
          ? 'Your task is due tomorrow!'
          : 'Your task is due in 1 hour!',
      scheduledDate: tz.TZDateTime.from(scheduledTime, tz.local),
      notificationDetails: notificationDetails,
      androidScheduleMode: AndroidScheduleMode.exact,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  /// Show Pomodoro completion notification
  Future<void> showPomodoroCompletionNotification({
    required String phase,
    String? nextPhase,
  }) async {
    final title = phase == 'Work'
        ? '🎉 Focus Session Complete!'
        : '✨ Break Time Over!';
    final body = nextPhase != null
        ? 'Time for $nextPhase'
        : 'Ready for another session?';

    final notificationDetails = NotificationDetails(
      android: _androidNotificationDetails,
      iOS: _iosNotificationDetails,
    );

    await _flutterLocalNotificationsPlugin.show(
      id: DateTime.now().millisecond,
      title: title,
      body: body,
      notificationDetails: notificationDetails,
    );
  }

  /// Schedule Pomodoro notifications
  Future<void> schedulePomodoroNotification({
    required DateTime completionTime,
    required String phase,
  }) async {
    if (completionTime.isBefore(DateTime.now())) {
      return;
    }

    final notificationDetails = NotificationDetails(
      android: _androidNotificationDetails,
      iOS: _iosNotificationDetails,
    );

    final nextPhase = phase == 'Work'
        ? 'Break'
        : phase == 'Short Break'
        ? 'Work'
        : 'Work';

    await _flutterLocalNotificationsPlugin.zonedSchedule(
      id: completionTime.millisecond,
      title: phase == 'Work'
          ? '🎉 Focus Session Complete!'
          : '✨ Break Time Over!',
      body: 'Time for $nextPhase',
      scheduledDate: tz.TZDateTime.from(completionTime, tz.local),
      notificationDetails: notificationDetails,
      androidScheduleMode: AndroidScheduleMode.exact,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  /// Show time block reminder notification (5 minutes before)
  Future<void> showTimeBlockReminder({
    required String blockTitle,
    required DateTime startTime,
  }) async {
    final reminderTime = startTime.subtract(const Duration(minutes: 5));

    if (reminderTime.isBefore(DateTime.now())) {
      return;
    }

    final notificationDetails = NotificationDetails(
      android: _androidNotificationDetails,
      iOS: _iosNotificationDetails,
    );

    await _flutterLocalNotificationsPlugin.zonedSchedule(
      id: blockTitle.hashCode,
      title: 'Time Block Starting Soon',
      body: '$blockTitle starts in 5 minutes',
      scheduledDate: tz.TZDateTime.from(reminderTime, tz.local),
      notificationDetails: notificationDetails,
      androidScheduleMode: AndroidScheduleMode.exact,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  /// Cancel specific notification
  Future<void> cancelNotification(int id) async {
    await _flutterLocalNotificationsPlugin.cancel(id: id);
  }

  /// Cancel all notifications
  Future<void> cancelAllNotifications() async {
    await _flutterLocalNotificationsPlugin.cancelAll();
  }

  /// Get pending notifications count
  Future<int> getPendingNotificationsCount() async {
    final pendingNotifications = await _flutterLocalNotificationsPlugin
        .pendingNotificationRequests();
    return pendingNotifications.length;
  }
}
