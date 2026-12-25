import 'package:timezone/timezone.dart' as tz;
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  static final _ready = _initialize();

  static Future<void> _initialize() async {
    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings settings = InitializationSettings(
      android: androidSettings,
    );

    await _notificationsPlugin.initialize(settings);
  }

  static Future<void> showWeatherAlert(
      AppLocalizations loc, String title, String body) async {
    await _ready;
    final AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
      'weather_channel_id',
      loc.weatherAlerts,
      channelDescription: loc.weatherChannel,
      importance: Importance.max,
      priority: Priority.high,
    );

    final NotificationDetails platformDetails = NotificationDetails(
      android: androidDetails,
    );

    await _notificationsPlugin.show(
      0,
      title,
      body,
      platformDetails,
    );
  }

  static int taskId(String id) {
    int hash = 0;
    for (final c in id.codeUnits) {
      hash = (hash * 31 + c) & 0x7fffffff;
    }
    return hash == 0 ? 1 : hash;
  }

  static Future<bool> schedule(
      String id, String title, DateTime due, AppLocalizations l,
      {Future<bool> Function()? offerExact}) async {
    await _ready;
    final android = _notificationsPlugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (android == null ||
        await android.requestNotificationsPermission() != true)
      throw StateError('permission');
    var exact = await android.canScheduleExactNotifications() ?? false;
    if (!exact && offerExact != null && await offerExact()) {
      try {
        exact = await android.requestExactAlarmsPermission() ?? false;
      } catch (_) {
        exact = false;
      }
    }
    if (!due.isAfter(DateTime.now())) throw StateError('past');
    await _notificationsPlugin.zonedSchedule(
        taskId(id),
        l.todoTitle,
        title,
        tz.TZDateTime.from(due.toUtc(), tz.UTC),
        NotificationDetails(
            android: AndroidNotificationDetails('farm_tasks', l.todoTitle,
                importance: Importance.high, priority: Priority.high)),
        androidScheduleMode: exact
            ? AndroidScheduleMode.exactAllowWhileIdle
            : AndroidScheduleMode.inexactAllowWhileIdle,
        payload: 'farmTask');
    return exact;
  }

  static Future<void> cancelTask(String id) async {
    await _ready;
    await _notificationsPlugin.cancel(taskId(id));
  }

  static Future<void> clearTasks() async {
    await _ready;
    for (final request
        in await _notificationsPlugin.pendingNotificationRequests()) {
      if (request.payload == 'farmTask')
        await _notificationsPlugin.cancel(request.id);
    }
  }
}
