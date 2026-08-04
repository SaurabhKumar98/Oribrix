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

  Future<void> initialize() async {
    await FirebaseMessagingService.instance.requestPermission();

    await _initLocal();

    _listen();

    final token = await FirebaseMessagingService.instance.getToken();

    if (token != null) {
      AppPreferences.saveFCMToken(token);
      AppLogger.debug("FCM Token :$token");
    }
  }

  Future<void> _initLocal() async {
    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );
    const iosSettings = DarwinInitializationSettings();

    const settings = InitializationSettings(
      android: androidSettings,

      iOS: iosSettings,
    );

    await _local.initialize(
      settings: settings,

      onDidReceiveNotificationResponse: (response) async {
        final payload = response.payload;

        if (payload != null) {
          await NotificationHandler.handle(
            NotificationPayload.fromJson(payload),
          );
        }
      },
    );

    await _createChannel();
  }

  Future<void> _createChannel() async {
    const channel = AndroidNotificationChannel(
      NotificationConstants.channelId,

      NotificationConstants.channelName,

      importance: Importance.max,
    );

    await _local
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(channel);
  }

  void _listen() {
    FirebaseMessagingService.instance.onMessageOpenedApp.listen((message) {
      NotificationHandler.handle(NotificationPayload.fromMap(message.data));
    });

    FirebaseMessagingService.instance.onMessage.listen((message) {
      _show(message);
    });

    _handleTerminated();
  }

  Future<void> _handleTerminated() async {
    final initial = await FirebaseMessagingService.instance.getInitialMessage();

    if (initial != null) {
      await NotificationHandler.handle(
        NotificationPayload.fromMap(initial.data),
      );
    }
  }

  Future<void> _show(RemoteMessage message) async {
    final notification = message.notification;

    await _local.show(
      id: message.hashCode,

      title: notification?.title ?? message.data['title'] ?? "Notification",

      body: notification?.body ?? message.data['body'] ?? "",

      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          NotificationConstants.channelId,

          NotificationConstants.channelName,

          importance: Importance.max,

          priority: Priority.high,

          playSound: true,
        ),

        iOS: DarwinNotificationDetails(
          presentAlert: true,

          presentBadge: true,

          presentSound: true,
        ),
      ),

      payload: jsonEncode(message.data),
    );
  }
}
