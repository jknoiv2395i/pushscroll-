import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../core/constants/app_constants.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  FlutterLocalNotificationsPlugin? _notifications;
  bool _isInitialized = false;

  bool get isInitialized => _isInitialized;

  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      _notifications = FlutterLocalNotificationsPlugin();

      // Android initialization
      const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
      
      // iOS initialization
      const iosSettings = DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
      );

      const initSettings = InitializationSettings(
        android: androidSettings,
        iOS: iosSettings,
      );

      await _notifications!.initialize(
        initSettings,
        onDidReceiveNotificationResponse: _onNotificationTapped,
      );

      // Request permissions
      await _requestPermissions();

      _isInitialized = true;
    } catch (e) {
      debugPrint('Error initializing notifications: $e');
    }
  }

  Future<void> _requestPermissions() async {
    // Request notification permission
    final status = await Permission.notification.request();
    if (!status.isGranted) {
      debugPrint('Notification permission denied');
    }
  }

  void _onNotificationTapped(NotificationResponse response) {
    // Handle notification tap
    debugPrint('Notification tapped: ${response.payload}');
  }

  Future<void> scheduleExerciseReminder({
    required DateTime scheduledTime,
    required String message,
  }) async {
    if (!_isInitialized) await initialize();

    try {
      await _notifications!.zonedSchedule(
        1, // ID for exercise reminders
        'Time to Exercise!',
        message,
        scheduledTime,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'exercise_reminders',
            'Exercise Reminders',
            channelDescription: 'Reminders to do exercises and earn screen time',
            importance: Importance.high,
            priority: Priority.high,
            icon: '@mipmap/ic_launcher',
          ),
          iOS: DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
            presentSound: true,
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
      );
    } catch (e) {
      debugPrint('Error scheduling exercise reminder: $e');
    }
  }

  Future<void> scheduleLowBalanceReminder({
    required int remainingMinutes,
  }) async {
    if (!_isInitialized) await initialize();

    try {
      await _notifications!.show(
        2, // ID for low balance reminders
        'Low Time Balance!',
        'You have $remainingMinutes minutes left. Time to exercise!',
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'low_balance',
            'Low Balance Alerts',
            channelDescription: 'Alerts when time balance is low',
            importance: Importance.high,
            priority: Priority.high,
            icon: '@mipmap/ic_launcher',
          ),
          iOS: DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
            presentSound: true,
          ),
        ),
      );
    } catch (e) {
      debugPrint('Error showing low balance reminder: $e');
    }
  }

  Future<void> showAchievementNotification({
    required String title,
    required String message,
  }) async {
    if (!_isInitialized) await initialize();

    try {
      await _notifications!.show(
        3, // ID for achievements
        title,
        message,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'achievements',
            'Achievements',
            channelDescription: 'Achievement notifications',
            importance: Importance.high,
            priority: Priority.high,
            icon: '@mipmap/ic_launcher',
          ),
          iOS: DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
            presentSound: true,
          ),
        ),
      );
    } catch (e) {
      debugPrint('Error showing achievement notification: $e');
    }
  }

  Future<void> showExerciseCompletedNotification({
    required int repsCompleted,
    required int minutesEarned,
  }) async {
    if (!_isInitialized) await initialize();

    try {
      await _notifications!.show(
        4, // ID for exercise completion
        'Exercise Complete!',
        'Great job! You completed $repsCompleted reps and earned $minutesEarned minutes!',
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'exercise_completion',
            'Exercise Completion',
            channelDescription: 'Notifications when exercises are completed',
            importance: Importance.high,
            priority: Priority.high,
            icon: '@mipmap/ic_launcher',
          ),
          iOS: DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
            presentSound: true,
          ),
        ),
      );
    } catch (e) {
      debugPrint('Error showing exercise completion notification: $e');
    }
  }

  Future<void> scheduleDailyReminders({
    required List<DateTime> reminderTimes,
  }) async {
    if (!_isInitialized) await initialize();

    try {
      for (int i = 0; i < reminderTimes.length; i++) {
        final time = reminderTimes[i];
        await _notifications!.zonedSchedule(
          10 + i, // IDs for daily reminders
          'Daily Exercise Reminder',
          'Time to earn some screen time with exercise!',
          time,
          const NotificationDetails(
            android: AndroidNotificationDetails(
              'daily_reminders',
              'Daily Reminders',
              channelDescription: 'Daily exercise reminders',
              importance: Importance.high,
              priority: Priority.high,
              icon: '@mipmap/ic_launcher',
            ),
            iOS: DarwinNotificationDetails(
              presentAlert: true,
              presentBadge: true,
              presentSound: true,
            ),
          ),
          androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
          uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
        );
      }
    } catch (e) {
      debugPrint('Error scheduling daily reminders: $e');
    }
  }

  Future<void> cancelAllNotifications() async {
    if (!_isInitialized) return;

    try {
      await _notifications!.cancelAll();
    } catch (e) {
      debugPrint('Error canceling notifications: $e');
    }
  }

  Future<void> cancelNotification(int id) async {
    if (!_isInitialized) return;

    try {
      await _notifications!.cancel(id);
    } catch (e) {
      debugPrint('Error canceling notification: $e');
    }
  }

  Future<List<PendingNotificationRequest>> getPendingNotifications() async {
    if (!_isInitialized) return [];

    try {
      return await _notifications!.pendingNotificationRequests();
    } catch (e) {
      debugPrint('Error getting pending notifications: $e');
      return [];
    }
  }
}
