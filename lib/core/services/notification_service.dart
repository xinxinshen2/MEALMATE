import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:permission_handler/permission_handler.dart';

/// Notification Service Provider
final notificationServiceProvider = Provider((ref) => NotificationService());

/// Notification Service for meal and water reminders
class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;

  /// Initialize the notification service
  Future<void> initialize() async {
    if (_initialized) return;

    // Initialize timezone
    tz_data.initializeTimeZones();

    // Android settings
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');

    // iOS settings
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    // Initialize
    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _notifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );

    _initialized = true;
  }

  /// Handle notification tap
  void _onNotificationTapped(NotificationResponse response) {
    // Handle notification tap - can navigate to specific screen
    debugPrint('Notification tapped: ${response.payload}');
  }

  /// Request notification permissions
  Future<bool> requestPermissions() async {
    if (Platform.isAndroid) {
      final status = await Permission.notification.request();
      return status.isGranted;
    } else if (Platform.isIOS) {
      final result = await _notifications
          .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin>()
          ?.requestPermissions(
            alert: true,
            badge: true,
            sound: true,
          );
      return result ?? false;
    }
    return false;
  }

  /// Show an immediate notification
  Future<void> showNotification({
    required int id,
    required String title,
    required String body,
    String? payload,
  }) async {
    const androidDetails = AndroidNotificationDetails(
      'mealmate_general',
      'MealMate Notifications',
      channelDescription: 'General notifications for MealMate',
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _notifications.show(id, title, body, details, payload: payload);
  }

  /// Schedule a water reminder
  Future<void> scheduleWaterReminder({
    required int intervalHours,
    required int startHour,
    required int endHour,
  }) async {
    // Cancel existing water reminders
    await cancelWaterReminders();

    final now = DateTime.now();
    var nextReminder = DateTime(now.year, now.month, now.day, startHour);

    // If current time is past start hour, start from next interval
    if (now.hour >= startHour) {
      nextReminder = now.add(Duration(hours: intervalHours));
    }

    // Schedule reminders for the day
    int notificationId = 100;
    while (nextReminder.hour < endHour) {
      if (nextReminder.isAfter(now)) {
        await _scheduleNotification(
          id: notificationId,
          title: '💧 Time to Hydrate!',
          body: 'Stay healthy! Drink some water now.',
          scheduledTime: nextReminder,
          payload: 'water_reminder',
        );
        notificationId++;
      }
      nextReminder = nextReminder.add(Duration(hours: intervalHours));
    }
  }

  /// Schedule meal reminders
  Future<void> scheduleMealReminders({
    bool breakfast = true,
    bool lunch = true,
    bool dinner = true,
    bool snacks = false,
    TimeOfDay? breakfastTime,
    TimeOfDay? lunchTime,
    TimeOfDay? dinnerTime,
  }) async {
    // Cancel existing meal reminders
    await cancelMealReminders();

    final now = DateTime.now();
    
    // Use provided times or defaults
    final breakfastTimeOfDay = breakfastTime ?? const TimeOfDay(hour: 8, minute: 0);
    final lunchTimeOfDay = lunchTime ?? const TimeOfDay(hour: 12, minute: 30);
    final dinnerTimeOfDay = dinnerTime ?? const TimeOfDay(hour: 19, minute: 0);

    if (breakfast) {
      final breakfastDateTime = DateTime(
        now.year, 
        now.month, 
        now.day, 
        breakfastTimeOfDay.hour, 
        breakfastTimeOfDay.minute,
      );
      // Schedule for today if time hasn't passed, otherwise schedule for tomorrow
      final scheduledTime = breakfastDateTime.isAfter(now) 
          ? breakfastDateTime 
          : breakfastDateTime.add(const Duration(days: 1));
      
      await _scheduleRepeatingNotification(
        id: 200,
        title: '🍳 Breakfast Time!',
        body: 'Start your day right. Log your breakfast!',
        scheduledTime: scheduledTime,
        repeatTime: breakfastTimeOfDay,
        payload: 'meal_breakfast',
      );
    }

    if (lunch) {
      final lunchDateTime = DateTime(
        now.year, 
        now.month, 
        now.day, 
        lunchTimeOfDay.hour, 
        lunchTimeOfDay.minute,
      );
      final scheduledTime = lunchDateTime.isAfter(now) 
          ? lunchDateTime 
          : lunchDateTime.add(const Duration(days: 1));
      
      await _scheduleRepeatingNotification(
        id: 201,
        title: '🥗 Lunch Time!',
        body: 'Ready for lunch? Don\'t forget to log it!',
        scheduledTime: scheduledTime,
        repeatTime: lunchTimeOfDay,
        payload: 'meal_lunch',
      );
    }

    if (dinner) {
      final dinnerDateTime = DateTime(
        now.year, 
        now.month, 
        now.day, 
        dinnerTimeOfDay.hour, 
        dinnerTimeOfDay.minute,
      );
      final scheduledTime = dinnerDateTime.isAfter(now) 
          ? dinnerDateTime 
          : dinnerDateTime.add(const Duration(days: 1));
      
      await _scheduleRepeatingNotification(
        id: 202,
        title: '🍽️ Dinner Time!',
        body: 'Enjoy your dinner and remember to log it!',
        scheduledTime: scheduledTime,
        repeatTime: dinnerTimeOfDay,
        payload: 'meal_dinner',
      );
    }

    if (snacks) {
      final snackTime = DateTime(now.year, now.month, now.day, 15, 30);
      if (snackTime.isAfter(now)) {
        await _scheduleNotification(
          id: 203,
          title: '🍎 Snack Time!',
          body: 'Having a snack? Log it to keep track!',
          scheduledTime: snackTime,
          payload: 'meal_snack',
        );
      }
    }
  }
  
  /// Schedule a repeating daily notification
  Future<void> _scheduleRepeatingNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledTime,
    required TimeOfDay repeatTime,
    String? payload,
  }) async {
    // For now, we'll schedule it daily using the platform's notification scheduling
    // Note: This is a simplified version. For true daily repeats, you'd need to
    // schedule multiple notifications or use a background task
    await _scheduleNotification(
      id: id,
      title: title,
      body: body,
      scheduledTime: scheduledTime,
      payload: payload,
    );
  }

  /// Schedule a single notification
  Future<void> _scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledTime,
    String? payload,
  }) async {
    const androidDetails = AndroidNotificationDetails(
      'mealmate_reminders',
      'MealMate Reminders',
      channelDescription: 'Meal and water reminders',
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _notifications.zonedSchedule(
      id,
      title,
      body,
      tz.TZDateTime.from(scheduledTime, tz.local),
      details,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      payload: payload,
    );
  }

  /// Cancel all water reminders
  Future<void> cancelWaterReminders() async {
    for (int i = 100; i < 200; i++) {
      await _notifications.cancel(i);
    }
  }

  /// Cancel all meal reminders
  Future<void> cancelMealReminders() async {
    for (int i = 200; i < 300; i++) {
      await _notifications.cancel(i);
    }
  }

  /// Cancel all notifications
  Future<void> cancelAllNotifications() async {
    await _notifications.cancelAll();
  }

  /// Get pending notifications
  Future<List<PendingNotificationRequest>> getPendingNotifications() async {
    return await _notifications.pendingNotificationRequests();
  }
}

