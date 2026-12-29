import 'dart:convert';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../models/farm_reminder.dart';
import 'device_location_service.dart';

class FarmReminderService {
  FarmReminderService._();

  static final FarmReminderService instance = FarmReminderService._();
  static const _storageKey = 'agriai_farm_reminders_v1';
  static const _channelId = 'agriai_farm_reminders_v1';
  final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  Future<void> initialize() async {
    if (_initialized) return;
    tz_data.initializeTimeZones();
    try {
      final timezone = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(timezone.identifier));
    } catch (_) {
      tz.setLocalLocation(tz.getLocation('Asia/Kolkata'));
    }

    const android = AndroidInitializationSettings('ic_notification');
    await _notifications.initialize(
      const InitializationSettings(android: android),
    );
    _initialized = true;
  }

  Future<bool> notificationsAllowed() async {
    // Read Android's current app-level notification setting directly so
    // returning from Settings immediately updates the reminder UI.
    try {
      return await DeviceLocationService().areNotificationsEnabled();
    } catch (_) {
      // Keep the notifications plugin check as a fallback.
    }
    await initialize();
    final android = _notifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    return await android?.areNotificationsEnabled() ?? false;
  }

  Future<bool> requestPermission() async {
    await initialize();
    final android = _notifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    return await android?.requestNotificationsPermission() ?? false;
  }

  Future<List<FarmReminder>> loadReminders() async {
    final preferences = await SharedPreferences.getInstance();
    final raw = preferences.getString(_storageKey);
    if (raw == null || raw.isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .whereType<Map>()
          .map((item) => FarmReminder.fromJson(Map<String, dynamic>.from(item)))
          .where((item) => item.id.isNotEmpty && item.title.trim().isNotEmpty)
          .toList()
        ..sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));
    } catch (_) {
      return const [];
    }
  }

  Future<void> saveReminders(List<FarmReminder> reminders) async {
    final preferences = await SharedPreferences.getInstance();
    final sorted = [...reminders]
      ..sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));
    await preferences.setString(
      _storageKey,
      jsonEncode(sorted.map((item) => item.toJson()).toList()),
    );
  }

  Future<void> schedule({
    required FarmReminder reminder,
    required String notificationTitle,
    required String notificationBody,
    required String dayBeforeBody,
  }) async {
    await initialize();
    if (reminder.completed ||
        !reminder.notificationsEnabled ||
        !reminder.scheduledAt.isAfter(DateTime.now())) {
      await cancel(reminder.id);
      return;
    }
    await _notifications.zonedSchedule(
      _notificationId(reminder.id, 'due'),
      notificationTitle,
      notificationBody,
      tz.TZDateTime.from(reminder.scheduledAt, tz.local),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          'Farm reminders',
          channelDescription: 'Crop tasks and field reminders you schedule.',
          importance: Importance.high,
          priority: Priority.high,
          playSound: true,
          enableVibration: true,
          visibility: NotificationVisibility.private,
          category: AndroidNotificationCategory.reminder,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      payload: reminder.id,
    );
    final dayBefore = reminder.scheduledAt.subtract(const Duration(days: 1));
    if (reminder.remindOneDayBefore && dayBefore.isAfter(DateTime.now())) {
      await _notifications.zonedSchedule(
        _notificationId(reminder.id, 'day-before'),
        notificationTitle,
        dayBeforeBody,
        tz.TZDateTime.from(dayBefore, tz.local),
        const NotificationDetails(
          android: AndroidNotificationDetails(
            _channelId,
            'Farm reminders',
            channelDescription: 'Crop tasks and field reminders you schedule.',
            importance: Importance.high,
            priority: Priority.high,
            playSound: true,
            enableVibration: true,
            visibility: NotificationVisibility.private,
            category: AndroidNotificationCategory.reminder,
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        payload: '${reminder.id}:day-before',
      );
    } else {
      await _notifications.cancel(_notificationId(reminder.id, 'day-before'));
    }
  }

  Future<void> cancel(String reminderId) async {
    await initialize();
    await _notifications.cancel(_notificationId(reminderId, 'due'));
    await _notifications.cancel(_notificationId(reminderId, 'day-before'));
  }

  int _notificationId(String reminderId, String kind) {
    var hash = 0x811c9dc5;
    for (final byte in utf8.encode('$reminderId:$kind')) {
      hash ^= byte;
      hash = (hash * 0x01000193) & 0x7fffffff;
    }
    return hash == 0 ? 1 : hash;
  }
}
