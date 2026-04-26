import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:my_app/features/matches/domain/entities/match_entity.dart';
import 'package:my_app/features/notifications/domain/repositories/notification_repository.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class LocalNotificationRepository implements NotificationRepository {
  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;

  @override
  Future<void> init() async {
    if (_initialized) {
      return;
    }

    tz.initializeTimeZones();
    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );
    const iosSettings = DarwinInitializationSettings();

    await _plugin.initialize(
      const InitializationSettings(android: androidSettings, iOS: iosSettings),
    );

    final androidPlugin = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    await androidPlugin?.requestNotificationsPermission();

    final iosPlugin = _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >();
    await iosPlugin?.requestPermissions(alert: true, badge: true, sound: true);

    _initialized = true;
  }

  @override
  Future<bool> scheduleMatchReminder(MatchEntity match) async {
    await init();
    final now = DateTime.now();
    final reminderTime = match.dateTime.subtract(const Duration(minutes: 30));
    if (reminderTime.isBefore(now)) {
      return false;
    }

    final date = tz.TZDateTime.from(reminderTime, tz.local);
    final notificationId = match.id.hashCode & 0x7FFFFFFF;

    await _plugin.zonedSchedule(
      notificationId,
      'Match reminder',
      '${match.matchName} starts at ${match.dateTime.hour.toString().padLeft(2, '0')}:${match.dateTime.minute.toString().padLeft(2, '0')}',
      date,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'match_reminders',
          'Match Reminders',
          channelDescription: 'Reminders before match start',
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );

    return true;
  }
}
