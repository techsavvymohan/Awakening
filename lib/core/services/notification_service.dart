import 'dart:io';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter/material.dart';

import 'ai_coach_service.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static Future<void> initialize() async {
    // Android settings
    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    // iOS settings
    final DarwinInitializationSettings iosSettings =
        DarwinInitializationSettings(
      requestAlertPermission: false, // request manually
      requestBadgePermission: false,
      requestSoundPermission: false,
      onDidReceiveLocalNotification: _onDidReceiveLocalNotification,
    );

    final InitializationSettings settings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _plugin.initialize(
      settings,
      onDidReceiveNotificationResponse: _onNotificationTap,
    );
  }

  // Must call this on first launch or from settings screen
  static Future<bool> requestPermissions() async {
    if (Platform.isIOS) {
      final bool? granted = await _plugin
          .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin>()
          ?.requestPermissions(
            alert: true,
            badge: true,
            sound: true,
          );
      return granted ?? false;
    }
    return true;
  }

  static Future<void> scheduleDailyQuestNotification(TimeOfDay time) async {
    final message = AiCoachService.getDailyQuestMessage();

    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
      'daily_quests',
      'Daily Quests',
      channelDescription: 'Daily quest reminder notifications',
      importance: Importance.high,
      priority: Priority.high,
      color: Color(0xFF00D4FF),
    );

    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
      sound: 'default',
    );

    const NotificationDetails details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _plugin.periodicallyShow(
      0,
      '⚡ Daily Quests Available',
      message,
      RepeatInterval.daily,
      details,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
    );
  }

  static Future<void> scheduleStreakWarning() async {
    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
      'streak_warning',
      'Streak Warning',
      channelDescription: 'Streak protection reminders',
      importance: Importance.max,
      priority: Priority.max,
      color: Color(0xFFFFD700),
    );

    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const NotificationDetails details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _plugin.show(
      1,
      '🔥 Streak at Risk',
      "Don't break your streak! Complete today's quests.",
      details,
    );
  }

  static Future<void> showImmediateNotification(
      String title, String body) async {
    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
      'system_alerts',
      'System Alerts',
      channelDescription: 'AWAKENING system alerts',
      importance: Importance.high,
      priority: Priority.high,
      color: Color(0xFF7B2FFF),
    );

    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentSound: true,
    );

    await _plugin.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title,
      body,
      const NotificationDetails(android: androidDetails, iOS: iosDetails),
    );
  }

  static void _onDidReceiveLocalNotification(
      int id, String? title, String? body, String? payload) {}

  static void _onNotificationTap(NotificationResponse response) {}
}
