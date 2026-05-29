import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz_data;

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    tz_data.initializeTimeZones();

    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const InitializationSettings settings =
        InitializationSettings(android: androidSettings);

    await _notifications.initialize(settings);
    await _requestPermissions();
  }

  Future<void> _requestPermissions() async {
    await _notifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
  }

  // Schedule daily reminder at specified time
  Future<void> scheduleDailyReminder({int hour = 20, int minute = 0}) async {
    await _notifications.zonedSchedule(
      0,
      'Daily Task Check! 📋',
      'Don\'t forget to finish your tasks for today!',
      _nextInstanceOfTime(hour, minute),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'daily_reminder_channel',
          'Daily Reminders',
          channelDescription: 'Daily task reminders',
          importance: Importance.max,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  // Habit reminder
  Future<void> scheduleHabitReminder(String habitName, {int hour = 19, int minute = 0}) async {
    await _notifications.zonedSchedule(
      200, // Habit reminder ID
      'Habit Time! 🎯',
      'Don\'t forget to complete your habit: $habitName',
      _nextInstanceOfTime(hour, minute),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'habit_reminder_channel',
          'Habit Reminders',
          channelDescription: 'Daily habit reminders',
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  // Mood check reminder
  Future<void> scheduleMoodReminder({int hour = 21, int minute = 0}) async {
    await _notifications.zonedSchedule(
      300, // Mood reminder ID
      'How are you feeling? 😊',
      'Take a moment to log your mood for today',
      _nextInstanceOfTime(hour, minute),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'mood_reminder_channel',
          'Mood Reminders',
          channelDescription: 'Daily mood check reminders',
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  // Achievement notification
  Future<void> showAchievementNotification(String title, String description) async {
    await _notifications.show(
      400, // Achievement notification ID
      'Achievement Unlocked! 🏆',
      '$title: $description',
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'achievement_channel',
          'Achievements',
          channelDescription: 'Achievement notifications',
          importance: Importance.max,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
        ),
      ),
    );
  }

  // Streak milestone notification
  Future<void> showStreakNotification(String habitName, int streakDays) async {
    String message;
    if (streakDays == 7) {
      message = 'Amazing! You\'ve maintained $habitName for a whole week! 🔥';
    } else if (streakDays == 30) {
      message = 'Incredible! $habitName streak: 30 days strong! 🌟';
    } else if (streakDays % 10 == 0) {
      message = 'Keep it up! $habitName streak: $streakDays days! 💪';
    } else {
      return; // Don't send notification for other days
    }

    await _notifications.show(
      500, // Streak notification ID
      'Streak Milestone! 🔥',
      message,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'streak_channel',
          'Streak Milestones',
          channelDescription: 'Habit streak milestone notifications',
          importance: Importance.max,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
        ),
      ),
    );
  }

  // Cancel all notifications
  Future<void> cancelAllNotifications() async {
    await _notifications.cancelAll();
  }

  // Cancel specific notification
  Future<void> cancelNotification(int id) async {
    await _notifications.cancel(id);
  }

  tz.TZDateTime _nextInstanceOfTime(int hour, int minute) {
    final tz.TZDateTime now = tz.TZDateTime.now(tz.local);
    tz.TZDateTime scheduledDate =
        tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);

    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }
    return scheduledDate;
  }

  tz.TZDateTime _nextInstanceOfEightPM() {
    return _nextInstanceOfTime(20, 0);
  }
}
