import 'dart:convert';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:housizy/core/services/notifications/firebase_messaging_service.dart';
import 'package:housizy/core/services/notifications/notification_constants.dart';
import 'package:housizy/core/services/notifications/notification_handler.dart';
import 'package:housizy/core/services/notifications/notification_models.dart';
import 'package:housizy/core/storage/app_preferences.dart';
import 'package:housizy/core/utils/logger.dart';

class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _local =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;

  Future<void> initialize() async {
    if (_initialized) return;

    await FirebaseMessagingService.instance.requestPermission();

    await _initLocal();

    _listen();

    await _saveFCMToken();

    _listenForTokenRefresh();

    _initialized = true;
  }

  Future<void> _initLocal() async {
    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );

    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );

    const settings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _local.initialize(
      settings: settings,
      onDidReceiveNotificationResponse: (response) async {
        final payload = response.payload;

        if (payload == null || payload.isEmpty) return;

        try {
          final data = jsonDecode(payload);

          if (data is Map<String, dynamic>) {
            await NotificationHandler.handle(NotificationPayload.fromMap(data));
          }
        } catch (e) {
          AppLogger.debug('Notification payload parsing failed: $e');
        }
      },
    );

    await _createChannel();

    await _requestAndroidNotificationPermission();
  }

  Future<void> _requestAndroidNotificationPermission() async {
    final androidPlugin = _local
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();

    await androidPlugin?.requestNotificationsPermission();
  }

  Future<void> _createChannel() async {
    const channel = AndroidNotificationChannel(
      NotificationConstants.channelId,
      NotificationConstants.channelName,
      description: 'Housizy notifications',
      importance: Importance.max,
      playSound: true,
    );

    final androidPlugin = _local
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();

    await androidPlugin?.createNotificationChannel(channel);
  }

  void _listen() {
    FirebaseMessagingService.instance.onMessage.listen((message) async {
      await _show(message);
    });

    FirebaseMessagingService.instance.onMessageOpenedApp.listen((
      message,
    ) async {
      await NotificationHandler.handle(
        NotificationPayload.fromMap(message.data),
      );
    });

    _handleTerminated();
  }

  Future<void> _handleTerminated() async {
    final initial = await FirebaseMessagingService.instance.getInitialMessage();

    if (initial == null) return;

    await NotificationHandler.handle(NotificationPayload.fromMap(initial.data));
  }

  Future<void> _show(RemoteMessage message) async {
    final notification = message.notification;

    final title =
        notification?.title ?? message.data['title'] ?? 'Notification';

    final body = notification?.body ?? message.data['body'] ?? '';

    final payload = jsonEncode(message.data);

    await _local.show(
      id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title: title,
      body: body,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          NotificationConstants.channelId,
          NotificationConstants.channelName,
          channelDescription: 'Housizy notifications',
          importance: Importance.max,
          priority: Priority.high,
          playSound: true,
          enableVibration: true,
          icon: '@mipmap/ic_launcher',
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
      payload: payload,
    );
  }

  Future<void> _saveFCMToken() async {
    try {
      final token = await FirebaseMessagingService.instance.getToken();

      if (token == null || token.isEmpty) return;

      await AppPreferences.saveFCMToken(token);

      AppLogger.debug('FCM Token: $token');
    } catch (e) {
      AppLogger.debug('FCM token error: $e');
    }
  }

  void _listenForTokenRefresh() {
    FirebaseMessaging.instance.onTokenRefresh.listen((token) async {
      if (token.isEmpty) return;

      await AppPreferences.saveFCMToken(token);

      AppLogger.debug('FCM Token refreshed: $token');
    });
  }
}
