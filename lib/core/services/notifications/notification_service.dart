import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'notification_constants.dart';
import 'notification_models.dart';
import 'notification_navigation.dart';

@pragma('vm:entry-point')
void notificationTapBackground(NotificationResponse response) {
  // Required entry-point for background/terminated local notification taps.
  // Foreground/cold-start payload handling is done in NotificationService.
  debugPrint(
    '[NotificationService] Background tap payload: ${response.payload}',
  );
}

class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;
  bool _launchDetailsHandled = false;

  Future<void> initialize() async {
    if (_initialized) {
      return;
    }

    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );

    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );

    const initializationSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _localNotifications.initialize(
      settings: initializationSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
      onDidReceiveBackgroundNotificationResponse: notificationTapBackground,
    );

    await _createAndroidChannel();

    await _requestPermissions();

    _initialized = true;

    debugPrint('[NotificationService] Initialized');
  }

  /// Handles the case where the app was launched by tapping a local notification
  /// while the process was killed. `onDidReceiveNotificationResponse` is NOT
  /// called for that launch — we must read launch details explicitly.
  Future<void> handleAppLaunchDetails() async {
    if (_launchDetailsHandled) {
      return;
    }

    _launchDetailsHandled = true;

    try {
      if (!_initialized) {
        await initialize();
      }

      final details =
          await _localNotifications.getNotificationAppLaunchDetails();

      if (details == null || !details.didNotificationLaunchApp) {
        debugPrint(
          '[NotificationService] App was not launched from a local notification',
        );
        return;
      }

      final response = details.notificationResponse;
      final payload = response?.payload;

      debugPrint(
        '[NotificationService] App launched from local notification',
      );

      if (payload == null || payload.isEmpty) {
        return;
      }

      _handlePayload(payload);
    } catch (e) {
      debugPrint(
        '[NotificationService] Launch details error: $e',
      );
    }
  }

  Future<void> _createAndroidChannel() async {
    final androidPlugin = _localNotifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();

    if (androidPlugin == null) {
      return;
    }

    const channel = AndroidNotificationChannel(
      NotificationConstants.channelId,
      NotificationConstants.channelName,
      description: NotificationConstants.channelDescription,
      importance: Importance.max,
      playSound: true,
      enableVibration: true,
    );

    await androidPlugin.createNotificationChannel(channel);
  }

  Future<void> _requestPermissions() async {
    final iosPlugin = _localNotifications
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >();

    await iosPlugin?.requestPermissions(alert: true, badge: true, sound: true);

    final androidPlugin = _localNotifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();

    await androidPlugin?.requestNotificationsPermission();
  }

  Future<void> showForegroundNotification(
    AppNotificationModel notification,
  ) async {
    if (!_initialized) {
      await initialize();
    }

    if (notification.title.trim().isEmpty && notification.body.trim().isEmpty) {
      return;
    }

    final id = _notificationId(notification);

    const androidDetails = AndroidNotificationDetails(
      NotificationConstants.channelId,
      NotificationConstants.channelName,
      channelDescription: NotificationConstants.channelDescription,
      importance: Importance.max,
      priority: Priority.high,
      playSound: true,
      enableVibration: true,
      autoCancel: true,
      category: AndroidNotificationCategory.message,
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
      presentBanner: true,
      presentList: true,
      threadIdentifier: 'oribrix_notifications',
    );

    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _localNotifications.show(
      id: id,
      title: notification.title,
      body: notification.body,
      notificationDetails: details,
      payload: jsonEncode(notification.toPayload()),
    );
  }

  void _onNotificationTapped(NotificationResponse response) {
    final payload = response.payload;

    if (payload == null || payload.isEmpty) {
      return;
    }

    _handlePayload(payload);
  }

  void _handlePayload(String payload) {
    try {
      final decoded = jsonDecode(payload);

      if (decoded is! Map) {
        return;
      }

      final data = Map<String, dynamic>.from(decoded);

      final notification = AppNotificationModel.fromPayload(data);

      NotificationNavigation.instance.handleNotificationTap(notification);
    } catch (e) {
      debugPrint(
        '[NotificationService] '
        'Notification payload error: $e',
      );
    }
  }

  int _notificationId(AppNotificationModel notification) {
    final source =
        notification.notificationId ??
        '${notification.type}_${notification.orderId ?? ''}_${DateTime.now().millisecondsSinceEpoch}';

    return source.hashCode & 0x7fffffff;
  }

  Future<void> cancelAll() async {
    await _localNotifications.cancelAll();
  }
}
