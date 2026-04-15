import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'dart:typed_data';

class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();
  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  Future<void> Function(String? payload)? _onTap;
  String? _launchPayload;

  Future<void> initialize({Future<void> Function(String? payload)? onTap}) async {
    _onTap = onTap;
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const settings = InitializationSettings(android: android);
    await _plugin.initialize(
      settings,
      onDidReceiveNotificationResponse: (resp) async {
        final payload = resp.payload;
        final handler = _onTap;
        if (handler != null) {
          await handler(payload);
        } else {
          _launchPayload = payload;
        }
      },
    );

    final launchDetails = await _plugin.getNotificationAppLaunchDetails();
    if (launchDetails?.didNotificationLaunchApp ?? false) {
      _launchPayload = launchDetails?.notificationResponse?.payload;
      final handler = _onTap;
      if (handler != null) {
        await handler(_launchPayload);
        _launchPayload = null;
      }
    }
    await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
  }

  Future<void> showReminderNotification({
    required String title,
    required String body,
    String? payload,
  }) async {
    final android = AndroidNotificationDetails(
      'georeminder_alerts',
      'GeoReminder Alerts',
      channelDescription: 'Location based reminder alerts',
      importance: Importance.max,
      priority: Priority.high,
      fullScreenIntent: true,
      category: AndroidNotificationCategory.alarm,
      ticker: 'GeoReminder alert',
      enableVibration: true,
      vibrationPattern: Int64List.fromList([0, 500, 250, 500, 250, 700]),
      playSound: true,
    );
    final details = NotificationDetails(android: android);
    await _plugin.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title,
      body,
      details,
      payload: payload,
    );
  }
}
