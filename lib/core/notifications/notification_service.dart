import 'dart:developer' as developer;

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../../features/medicines/medicine.dart';
import '../../features/settings/app_settings.dart';
import 'notification_payload.dart';

typedef NotificationResponseHandler = void Function(
  NotificationResponse response,
);

/// Локальные напоминания о давлении и приёме лекарств.
class NotificationService {
  NotificationService({
    FlutterLocalNotificationsPlugin? plugin,
    this.enabled = true,
  }) : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;

  /// В тестах выключаем обращения к платформе.
  final bool enabled;

  bool _ready = false;

  static const _channelId = 'moya_apteka_reminders';
  static const _pressureId = 1001;

  Future<void> prepare({
    NotificationResponseHandler? onResponse,
    DidReceiveBackgroundNotificationResponseCallback? onBackgroundResponse,
  }) async {
    if (!enabled) {
      return;
    }
    tz_data.initializeTimeZones();
    await _refreshTimezone();
    const settings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      linux: LinuxInitializationSettings(defaultActionName: 'Открыть'),
    );
    try {
      final initialized = await _plugin.initialize(
        settings: settings,
        onDidReceiveNotificationResponse: onResponse,
        onDidReceiveBackgroundNotificationResponse: onBackgroundResponse,
      );
      _ready = initialized != false;
    } on Object catch (error, stack) {
      _ready = false;
      developer.log(
        'Уведомления не инициализировались',
        name: 'my_pharmacy.notifications',
        error: error,
        stackTrace: stack,
      );
    }
  }

  Future<NotificationResponse?> launchResponse() async {
    if (!enabled) {
      return null;
    }
    try {
      final details = await _plugin.getNotificationAppLaunchDetails();
      if (details?.didNotificationLaunchApp != true) {
        return null;
      }
      return details?.notificationResponse;
    } on Object {
      return null;
    }
  }

  Future<bool> requestPermission() async {
    if (!enabled || !_ready) {
      return false;
    }
    try {
      final android = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      if (android != null) {
        final already = await android.areNotificationsEnabled();
        if (already == true) {
          return true;
        }
        final granted = await android.requestNotificationsPermission();
        return granted != false;
      }
      return true;
    } on Object {
      return false;
    }
  }

  /// Полностью пересобирает расписание: так проще не оставить старые слоты.
  Future<void> sync({
    required AppSettings settings,
    required List<Medicine> medicines,
  }) async {
    if (!enabled || !_ready) {
      return;
    }
    try {
      await _refreshTimezone();
      await _plugin.cancelAll();
      if (settings.pressureReminderEnabled) {
        await _scheduleDaily(
          id: _pressureId,
          title: 'Пора измерить давление',
          body: 'Откройте «Моя аптека» и запишите результат.',
          hour: settings.pressureReminderHour,
          minute: settings.pressureReminderMinute,
        );
      }
      var nextId = 2000;
      for (final medicine in medicines) {
        if (!medicine.remindersEnabled) {
          continue;
        }
        for (final time in medicine.times) {
          final payload = MedicineNotificationPayload(
            medicineId: medicine.id,
            hour: time.hour,
            minute: time.minute,
          ).encode();
          if (medicine.everyDay) {
            await _scheduleDaily(
              id: nextId++,
              title: 'Пора принять лекарство',
              body: '${medicine.name}, ${medicine.dosage}',
              hour: time.hour,
              minute: time.minute,
              payload: payload,
              medicineAction: true,
            );
          } else {
            for (final weekday in medicine.weekdays) {
              await _scheduleWeekly(
                id: nextId++,
                title: 'Пора принять лекарство',
                body: '${medicine.name}, ${medicine.dosage}',
                weekday: weekday,
                hour: time.hour,
                minute: time.minute,
                payload: payload,
                medicineAction: true,
              );
            }
          }
        }
      }
    } on Object catch (error, stack) {
      developer.log(
        'Не удалось обновить напоминания',
        name: 'my_pharmacy.notifications',
        error: error,
        stackTrace: stack,
      );
    }
  }

  Future<void> cancelAll() async {
    if (!enabled || !_ready) {
      return;
    }
    try {
      await _plugin.cancelAll();
    } on Object {
      // Если плагин недоступен, старые сигналы просто не обновятся.
    }
  }

  Future<void> _refreshTimezone() async {
    try {
      final info = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(info.identifier));
    } on Object {
      // Остаёмся в зоне по умолчанию: напоминание всё равно придёт.
    }
  }

  Future<void> _scheduleDaily({
    required int id,
    required String title,
    required String body,
    required int hour,
    required int minute,
    String? payload,
    bool medicineAction = false,
  }) {
    final now = tz.TZDateTime.now(tz.local);
    var when = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );
    if (!when.isAfter(now)) {
      when = when.add(const Duration(days: 1));
    }
    return _zoned(
      id: id,
      title: title,
      body: body,
      when: when,
      match: DateTimeComponents.time,
      payload: payload,
      medicineAction: medicineAction,
    );
  }

  Future<void> _scheduleWeekly({
    required int id,
    required String title,
    required String body,
    required int weekday,
    required int hour,
    required int minute,
    String? payload,
    bool medicineAction = false,
  }) {
    final now = tz.TZDateTime.now(tz.local);
    var when = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );
    while (when.weekday != weekday || !when.isAfter(now)) {
      when = when.add(const Duration(days: 1));
    }
    return _zoned(
      id: id,
      title: title,
      body: body,
      when: when,
      match: DateTimeComponents.dayOfWeekAndTime,
      payload: payload,
      medicineAction: medicineAction,
    );
  }

  Future<void> _zoned({
    required int id,
    required String title,
    required String body,
    required tz.TZDateTime when,
    required DateTimeComponents match,
    String? payload,
    bool medicineAction = false,
  }) async {
    final details = NotificationDetails(
      android: AndroidNotificationDetails(
        _channelId,
        'Напоминания',
        channelDescription: 'Давление и приём лекарств',
        importance: Importance.high,
        priority: Priority.high,
        actions: medicineAction
            ? const [
                AndroidNotificationAction(
                  medicineTakenActionId,
                  'Принял',
                  showsUserInterface: true,
                  cancelNotification: true,
                ),
              ]
            : null,
      ),
    );
    final mode = await _scheduleMode();
    await _plugin.zonedSchedule(
      id: id,
      title: title,
      body: body,
      scheduledDate: when,
      notificationDetails: details,
      androidScheduleMode: mode,
      matchDateTimeComponents: match,
      payload: payload,
    );
  }

  Future<AndroidScheduleMode> _scheduleMode() async {
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (android == null) {
      return AndroidScheduleMode.inexactAllowWhileIdle;
    }
    try {
      final exact = await android.canScheduleExactNotifications();
      if (exact == true) {
        return AndroidScheduleMode.exactAllowWhileIdle;
      }
    } on Object {
      // Без точного права ставим неточное ожидание, приложение не падает.
    }
    return AndroidScheduleMode.inexactAllowWhileIdle;
  }
}
