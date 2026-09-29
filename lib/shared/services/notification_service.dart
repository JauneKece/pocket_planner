import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:permission_handler/permission_handler.dart';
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

    // 1. Initialize timezone with normalized location & Indonesian defaults
    await _configureTimeZone();

    // 2. Android Notification Details
    _androidNotificationDetails = const AndroidNotificationDetails(
      'pocket_planner_channel',
      'Pocket Planner Notifications',
      channelDescription:
          'Notifications for tasks, time blocks, and pomodoro sessions',
      importance: Importance.max,
      priority: Priority.high,
      enableVibration: true,
      playSound: true,
      showWhen: true,
    );

    // 3. iOS configuration
    _iosNotificationDetails = const DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    // 4. Initialize plugin
    const AndroidInitializationSettings androidInitializationSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const DarwinInitializationSettings darwinInitializationSettings =
        DarwinInitializationSettings(
          requestAlertPermission: true,
          requestBadgePermission: true,
          requestSoundPermission: true,
        );

    const InitializationSettings initializationSettings =
        InitializationSettings(
          android: androidInitializationSettings,
          iOS: darwinInitializationSettings,
        );

    await _flutterLocalNotificationsPlugin.initialize(
      settings: initializationSettings,
      onDidReceiveNotificationResponse: (_) {},
    );

    // 5. Explicitly create Notification Channel on Android
    final androidPlugin = _flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
    if (androidPlugin != null) {
      const channel = AndroidNotificationChannel(
        'pocket_planner_channel',
        'Pocket Planner Notifications',
        description:
            'Notifications for tasks, time blocks, and pomodoro sessions',
        importance: Importance.max,
        playSound: true,
        enableVibration: true,
      );
      await androidPlugin.createNotificationChannel(channel);
    }
  }

  /// Configure local timezone by cross-verifying device OS timeZoneOffset with location database
  Future<void> _configureTimeZone() async {
    tzdata.initializeTimeZones();
    
    // Direct OS clock offset (100% accurate to the device's clock setting)
    // DateTime.timeZoneOffset returns a Duration
    final deviceOffset = DateTime.now().timeZoneOffset;

    try {
      String timeZoneName = await FlutterTimezone.getLocalTimezone();
      timeZoneName = _normalizeTimeZoneName(timeZoneName);

      final location = tz.getLocation(timeZoneName);
      // Verify that detected location offset matches device OS clock offset
      // Both currentTimeZone.offset and deviceOffset are Duration — compare directly
      if (location.currentTimeZone.offset == deviceOffset) {
        tz.setLocalLocation(location);
        debugPrint('[NotificationService] Timezone set to: $timeZoneName');
        return;
      }
    } catch (e) {
      debugPrint('[NotificationService] Primary timezone detection error: $e');
    }

    // Fallback: Find location in database matching exact device OS offset
    // Prefer well-known timezone names over generic Etc/GMT-X entries
    try {
      final preferredZones = [
        'Asia/Jakarta', 'Asia/Makassar', 'Asia/Jayapura',
        'Asia/Singapore', 'Asia/Bangkok', 'Asia/Tokyo',
      ];
      tz.Location? matchingLocation;
      // Check preferred zones first (deterministic)
      for (final name in preferredZones) {
        try {
          final loc = tz.getLocation(name);
          // Both offsets are Duration — compare directly
          if (loc.currentTimeZone.offset == deviceOffset) {
            matchingLocation = loc;
            break;
          }
        } catch (_) {}
      }
      // Fallback to any location in database
      matchingLocation ??= tz.timeZoneDatabase.locations.values.firstWhere(
        (loc) =>
            loc.currentTimeZone.offset == deviceOffset &&
            !loc.name.startsWith('Etc/'),
        orElse: () => tz.getLocation('Asia/Jakarta'),
      );
      tz.setLocalLocation(matchingLocation);
      debugPrint('[NotificationService] Timezone fallback set to: ${matchingLocation.name}');
    } catch (e) {
      debugPrint('[NotificationService] Timezone fallback error: $e — using Asia/Jakarta');
      try {
        tz.setLocalLocation(tz.getLocation('Asia/Jakarta'));
      } catch (_) {
        tz.setLocalLocation(tz.getLocation('UTC'));
      }
    }
  }

  String _normalizeTimeZoneName(String rawName) {
    final cleaned = rawName.trim();
    if (cleaned == 'WIB' ||
        cleaned.contains('GMT+7') ||
        cleaned.contains('GMT+07') ||
        cleaned == 'Etc/GMT-7') {
      return 'Asia/Jakarta';
    }
    if (cleaned == 'WITA' ||
        cleaned.contains('GMT+8') ||
        cleaned.contains('GMT+08') ||
        cleaned == 'Etc/GMT-8') {
      return 'Asia/Makassar';
    }
    if (cleaned == 'WIT' ||
        cleaned.contains('GMT+9') ||
        cleaned.contains('GMT+09') ||
        cleaned == 'Etc/GMT-9') {
      return 'Asia/Jayapura';
    }
    return cleaned;
  }

  /// Request all required runtime permissions (Location, Notification, Exact Alarms)
  Future<bool> requestPermissions() async {
    // 1. Request location permission for fine-grained timezone verification
    try {
      await Permission.locationWhenInUse.request();
    } catch (_) {}

    // 2. Request notification permission (Android 13+ & iOS)
    try {
      await Permission.notification.request();
    } catch (_) {}

    // 3. Request exact alarm permission (Android 12+)
    final androidImplementation =
        _flutterLocalNotificationsPlugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
    if (androidImplementation != null) {
      final granted =
          await androidImplementation.requestNotificationsPermission();
      try {
        await androidImplementation.requestExactAlarmsPermission();
      } catch (_) {}
      return granted ?? false;
    }
    return true;
  }

  /// Safe schedule helper with multiple fallbacks for Xiaomi/MIUI & Android restricted alarms
  Future<void> _safeZonedSchedule({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledDateTime,
    required NotificationDetails notificationDetails,
  }) async {
    final now = DateTime.now();

    // If scheduled for current moment or within 5 seconds, show immediately!
    if (scheduledDateTime.isBefore(now.add(const Duration(seconds: 5)))) {
      await _flutterLocalNotificationsPlugin.show(
        id: id,
        title: title,
        body: body,
        notificationDetails: notificationDetails,
      );
      return;
    }

    // Construct TZDateTime using explicit components for exact local time matching
    final tzDateTime = tz.TZDateTime(
      tz.local,
      scheduledDateTime.year,
      scheduledDateTime.month,
      scheduledDateTime.day,
      scheduledDateTime.hour,
      scheduledDateTime.minute,
      scheduledDateTime.second,
    );

    try {
      // 1. Try exact alarm
      await _flutterLocalNotificationsPlugin.zonedSchedule(
        id: id,
        title: title,
        body: body,
        scheduledDate: tzDateTime,
        notificationDetails: notificationDetails,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      );
      debugPrint('[NotificationService] Exact alarm scheduled id=$id at $tzDateTime ("$title")');
    } catch (e) {
      debugPrint('[NotificationService] Exact alarm failed id=$id: $e — trying inexact');
      try {
        // 2. Fallback to inexact alarm if OS restricts exact alarms
        await _flutterLocalNotificationsPlugin.zonedSchedule(
          id: id,
          title: title,
          body: body,
          scheduledDate: tzDateTime,
          notificationDetails: notificationDetails,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        );
        debugPrint('[NotificationService] Inexact alarm scheduled id=$id at $tzDateTime');
      } catch (e2) {
        debugPrint('[NotificationService] Inexact alarm failed id=$id: $e2 — showing immediately');
        // 3. Final fallback: immediate notification
        await _flutterLocalNotificationsPlugin.show(
          id: id,
          title: title,
          body: body,
          notificationDetails: notificationDetails,
        );
      }
    }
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
      id: taskId.hashCode.abs(),
      title: 'Task: $taskTitle',
      body: message,
      notificationDetails: notificationDetails,
    );
  }

  /// Schedule notification for task deadline (Exact deadline + Advance reminder)
  Future<void> scheduleTaskDeadlineNotification({
    required String taskId,
    required String taskTitle,
    required DateTime deadline,
    bool isOneDayBefore = true,
  }) async {
    final now = DateTime.now();
    // Allow 60 seconds tolerance for current minute
    if (deadline.isBefore(now.subtract(const Duration(minutes: 1)))) {
      return;
    }

    final notificationDetails = NotificationDetails(
      android: _androidNotificationDetails,
      iOS: _iosNotificationDetails,
    );

    // 1. Schedule exact deadline notification
    await _safeZonedSchedule(
      id: taskId.hashCode.abs(),
      title: 'Task Due: $taskTitle',
      body: 'Your task "$taskTitle" is due now!',
      scheduledDateTime: deadline,
      notificationDetails: notificationDetails,
    );

    // 2. Schedule advance notification if valid
    final advanceTime = isOneDayBefore
        ? deadline.subtract(const Duration(days: 1))
        : deadline.subtract(const Duration(hours: 1));

    if (advanceTime.isAfter(now)) {
      final advanceId = '${taskId}_advance'.hashCode.abs();
      await _safeZonedSchedule(
        id: advanceId,
        title: 'Task Reminder: $taskTitle',
        body: isOneDayBefore
            ? 'Your task "$taskTitle" is due tomorrow!'
            : 'Your task "$taskTitle" is due in 1 hour!',
        scheduledDateTime: advanceTime,
        notificationDetails: notificationDetails,
      );
    }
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

    // FIX: Use millisecondsSinceEpoch (not .millisecond) to avoid 0-999 ID collision
    final notifId = completionTime.millisecondsSinceEpoch.abs() % 2147483647;

    await _safeZonedSchedule(
      id: notifId,
      title: phase == 'Work'
          ? '🎉 Focus Session Complete!'
          : '✨ Break Time Over!',
      body: 'Time for $nextPhase',
      scheduledDateTime: completionTime,
      notificationDetails: notificationDetails,
    );
  }

  /// Schedule time block / daily schedule reminder notification.
  /// Renamed from showTimeBlockReminder to accurately reflect scheduling behavior.
  Future<void> scheduleTimeBlockReminder({
    required String blockTitle,
    required DateTime startTime,
    String? id,
  }) async {
    final now = DateTime.now();

    // Skip if event already started more than 1 minute ago
    if (startTime.isBefore(now.subtract(const Duration(minutes: 1)))) {
      debugPrint('[NotificationService] Skipping past event: "$blockTitle" at $startTime');
      return;
    }

    final notificationDetails = NotificationDetails(
      android: _androidNotificationDetails,
      iOS: _iosNotificationDetails,
    );

    final uniqueId = (id != null && id.isNotEmpty)
        ? id.hashCode.abs()
        : blockTitle.hashCode.abs();

    final fiveMinsBefore = startTime.subtract(const Duration(minutes: 5));
    final scheduledTime =
        fiveMinsBefore.isAfter(now) ? fiveMinsBefore : startTime;
    final isStartExact = !fiveMinsBefore.isAfter(now);

    await _safeZonedSchedule(
      id: uniqueId,
      title: isStartExact
          ? 'Time Block Starting Now'
          : 'Time Block Starting Soon',
      body: isStartExact
          ? '"$blockTitle" is starting now'
          : '"$blockTitle" starts in 5 minutes',
      scheduledDateTime: scheduledTime,
      notificationDetails: notificationDetails,
    );
  }

  /// @deprecated Use scheduleTimeBlockReminder instead
  Future<void> showTimeBlockReminder({
    required String blockTitle,
    required DateTime startTime,
    String? id,
  }) => scheduleTimeBlockReminder(
        blockTitle: blockTitle,
        startTime: startTime,
        id: id,
      );

  /// Schedule a daily habit reminder at a given time-of-day.
  /// [habitId] is used as the stable notification ID.
  /// [reminderHour] and [reminderMinute] define the daily reminder time.
  Future<void> scheduleHabitReminder({
    required String habitId,
    required String habitName,
    required int reminderHour,
    required int reminderMinute,
  }) async {
    final notificationDetails = NotificationDetails(
      android: _androidNotificationDetails,
      iOS: _iosNotificationDetails,
    );

    final now = DateTime.now();
    // Schedule for today if time hasn't passed, else for tomorrow
    var scheduled = DateTime(
      now.year,
      now.month,
      now.day,
      reminderHour,
      reminderMinute,
    );
    if (scheduled.isBefore(now.add(const Duration(seconds: 30)))) {
      scheduled = scheduled.add(const Duration(days: 1));
    }

    await _safeZonedSchedule(
      id: habitId.hashCode.abs(),
      title: '🎯 Habit Reminder',
      body: 'Time for your habit: $habitName',
      scheduledDateTime: scheduled,
      notificationDetails: notificationDetails,
    );
  }

  /// Cancel habit reminder notification
  Future<void> cancelHabitReminder(String habitId) async {
    await _flutterLocalNotificationsPlugin.cancel(
      id: habitId.hashCode.abs(),
    );
    debugPrint('[NotificationService] Cancelled habit reminder for $habitId');
  }

  /// Cancel notification by string ID
  Future<void> cancelNotificationById(String id) async {
    await _flutterLocalNotificationsPlugin.cancel(id: id.hashCode.abs());
    await _flutterLocalNotificationsPlugin.cancel(
      id: '${id}_advance'.hashCode.abs(),
    );
  }

  /// Cancel specific notification by numeric ID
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

