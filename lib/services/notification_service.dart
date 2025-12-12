import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:intl/intl.dart';
import 'package:list_todo/task.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  NotificationService._internal();
  static final NotificationService instance = NotificationService._internal();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;

    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const settings = InitializationSettings(android: androidInit);

    await _configureLocalTimeZone();
    await _plugin.initialize(settings);

    _initialized = true;
  }

  Future<void> scheduleTaskReminder(Task task) async {
    if (!_initialized || task.id == null) return;

    await cancelTaskReminder(task.id!);

    final triggerDate = _computeReminderDate(task);
    if (triggerDate == null) {
      debugPrint('Notification ignorée (date invalide ou passée) pour ${task.title}');
      return;
    }

    final androidDetails = AndroidNotificationDetails(
      'task_reminder_channel',
      'Rappels de tâches',
      channelDescription: 'Notifications pour rappeler les tâches à venir',
      importance: Importance.high,
      priority: Priority.high,
      visibility: NotificationVisibility.public,
    );

    final details = NotificationDetails(android: androidDetails);
    final matchComponents = _matchComponents(task.repeat);

    final scheduled = matchComponents == null
        ? triggerDate
        : _adjustForPast(triggerDate, task.repeat);

    if (scheduled == null) {
      debugPrint('Impossible de planifier la notification pour ${task.title}');
      return;
    }

    await _plugin.zonedSchedule(
      task.id!,
      task.title,
      task.note?.isNotEmpty == true
          ? task.note
          : 'Votre tâche commence bientôt',
      scheduled,
      details,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: matchComponents,
    );
  }

  Future<void> cancelTaskReminder(int taskId) async {
    if (!_initialized) return;
    await _plugin.cancel(taskId);
  }

  Future<void> cancelAll() async {
    if (!_initialized) return;
    await _plugin.cancelAll();
  }

  Future<void> _configureLocalTimeZone() async {
    // Initialisation basique : on utilise la configuration par défaut.
    // Cela évite le plugin `flutter_native_timezone` qui pose des problèmes de build.
    tz.initializeTimeZones();
    // Si besoin, tu pourras plus tard ajuster ici avec un nom de fuseau spécifique.
  }

  tz.TZDateTime? _computeReminderDate(Task task) {
    final startDate = _parseTaskStart(task.dateD);
    if (startDate == null) {
      return null;
    }

    final reminder = startDate.subtract(Duration(minutes: task.remind));
    final tzReminder = tz.TZDateTime.from(reminder, tz.local);
    if (_matchComponents(task.repeat) == null &&
        !tzReminder.isAfter(tz.TZDateTime.now(tz.local))) {
      return null;
    }
    return tzReminder;
  }

  tz.TZDateTime? _adjustForPast(
    tz.TZDateTime? scheduled,
    String repeat,
  ) {
    if (scheduled == null) return null;
    final now = tz.TZDateTime.now(tz.local);
    if (scheduled.isAfter(now)) return scheduled;

    tz.TZDateTime cursor = scheduled;
    final normalized = repeat.toLowerCase();

    Duration Function()? repeatStep;
    if (normalized == 'daily') {
      repeatStep = () => const Duration(days: 1);
    } else if (normalized == 'weekly') {
      repeatStep = () => const Duration(days: 7);
    } else if (normalized == 'monthly') {
      repeatStep = null;
    }

    if (normalized == 'monthly') {
      cursor = _addMonthsUntilFuture(cursor, now);
      return cursor;
    }

    if (repeatStep != null) {
      while (!cursor.isAfter(now)) {
        cursor = cursor.add(repeatStep());
      }
      return cursor;
    }

    return null;
  }

  tz.TZDateTime _addMonthsUntilFuture(tz.TZDateTime date, tz.TZDateTime now) {
    tz.TZDateTime cursor = date;
    while (!cursor.isAfter(now)) {
      final nextMonth =
          DateTime(cursor.year, cursor.month + 1, cursor.day, cursor.hour, cursor.minute);
      cursor = tz.TZDateTime.from(nextMonth, tz.local);
    }
    return cursor;
  }

  DateTime? _parseTaskStart(String rawDate) {
    final trimmed = rawDate.trim();
    if (trimmed.isEmpty) return null;

    final parts = trimmed.split('à');
    final datePart = parts[0].trim();
    DateTime? date;
    try {
      date = DateFormat('dd/MM/yyyy').parseStrict(datePart);
    } catch (_) {
      return null;
    }

    int hour = 9;
    int minute = 0;

    if (parts.length > 1) {
      final timePart = parts[1].trim();
      final formats = [
        DateFormat('HH:mm'),
        DateFormat('H:mm'),
        DateFormat('hh:mm a'),
        DateFormat('h:mm a'),
      ];

      for (final format in formats) {
        try {
          final parsed = format.parseStrict(timePart);
          hour = parsed.hour;
          minute = parsed.minute;
          break;
        } catch (_) {
          continue;
        }
      }
    }

    return DateTime(date.year, date.month, date.day, hour, minute);
  }

  DateTimeComponents? _matchComponents(String repeat) {
    switch (repeat.toLowerCase()) {
      case 'daily':
        return DateTimeComponents.time;
      case 'weekly':
        return DateTimeComponents.dayOfWeekAndTime;
      case 'monthly':
        return DateTimeComponents.dayOfMonthAndTime;
      default:
        return null;
    }
  }
}

