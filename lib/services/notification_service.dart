import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    tz.initializeTimeZones();

    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );

    const settings = InitializationSettings(
      android: androidSettings,
    );

    await _plugin.initialize(settings);

    await _createChannel();
    await requestPermissions();
  }

  Future<void> _createChannel() async {
    const channel = AndroidNotificationChannel(
      'expense_alerts',
      'Expense Alerts',
      description: 'Budget va eslatma bildirishnomalari',
      importance: Importance.max,
    );

    await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);
  }

  Future<void> requestPermissions() async {
    await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
  }

  NotificationDetails get _notificationDetails {
    return const NotificationDetails(
      android: AndroidNotificationDetails(
        'expense_alerts',
        'Expense Alerts',
        channelDescription: 'Budget va eslatma bildirishnomalari',
        importance: Importance.max,
        priority: Priority.high,
      ),
    );
  }

  Future<void> showBudgetExceededNotification({
    required double total,
    required double budget,
  }) async {
    await _plugin.show(
      1,
      'Budgetdan oshib ketdingiz!',
      'Joriy oy xarajati ${total.toStringAsFixed(0)} so‘m, budjet esa ${budget.toStringAsFixed(0)} so‘m.',
      _notificationDetails,
    );
  }

  Future<void> scheduleDailyReminder({
    int hour = 20,
    int minute = 0,
  }) async {
    await _plugin.zonedSchedule(
      2,
      'Xarajatni kiritishni unutmang',
      'Bugungi xarajatingizni ilovaga yozib qo‘ying.',
      _nextInstanceOfTime(hour, minute),
      _notificationDetails,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  Future<void> cancelDailyReminder() async {
    await _plugin.cancel(2);
  }

  tz.TZDateTime _nextInstanceOfTime(int hour, int minute) {
    final now = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );

    if (scheduled.isBefore(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }

    return scheduled;
  }
}