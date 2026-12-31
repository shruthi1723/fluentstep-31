import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// Local notification service for daily practice reminders and encouraging
/// session completion alerts. Gracefully no-ops on unsupported platforms.
class NotificationService {
  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;

  Future<bool> initialize() async {
    if (_initialized) return true;
    try {
      const android = AndroidInitializationSettings('@mipmap/ic_launcher');
      const settings = InitializationSettings(android: android);
      await _plugin.initialize(settings);
      _initialized = true;
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> requestPermission() async {
    try {
      await initialize();
      final androidImpl = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      final granted = await androidImpl?.requestNotificationsPermission();
      return granted ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<void> showCompletionNotification({
    required String title,
    required String body,
  }) async {
    try {
      if (!_initialized) await initialize();
      const details = NotificationDetails(
        android: AndroidNotificationDetails(
          'fluent_steps_progress',
          'Practice Progress',
          channelDescription: 'Encouraging FluentSteps completion alerts',
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
        ),
      );
      await _plugin.show(1001, title, body, details);
    } catch (_) {}
  }

  Future<void> cancelAll() async {
    try {
      await _plugin.cancelAll();
    } catch (_) {}
  }
}
