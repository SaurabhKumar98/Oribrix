import 'dart:async';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'notification_handler.dart';
import 'notification_models.dart';
import 'notification_service.dart';

class FirebaseMessagingService {
  FirebaseMessagingService._();

  static final FirebaseMessagingService instance = FirebaseMessagingService._();

  final FirebaseMessaging _messaging = FirebaseMessaging.instance;

  StreamSubscription<RemoteMessage>? _foregroundSubscription;

  StreamSubscription<RemoteMessage>? _openedAppSubscription;

  StreamSubscription<String>? _tokenRefreshSubscription;

  bool _initialized = false;

  @pragma('vm:entry-point')
  static Future<void> backgroundHandler(RemoteMessage message) async {
    debugPrint(
      '[FirebaseMessagingService] '
      'Background message received: ${message.messageId}',
    );

    debugPrint(
      '[FirebaseMessagingService] '
      'Background data: ${message.data}',
    );
  }

  Future<void> initialize() async {
    if (_initialized) {
      return;
    }

    await _requestPermission();

    await _configureForegroundPresentation();

    await _listenToMessages();

    await _listenToTokenRefresh();

    await _handleInitialMessage();

    _initialized = true;

    debugPrint('[FirebaseMessagingService] Initialized');
  }

  Future<void> _requestPermission() async {
    final settings = await _messaging.requestPermission(
      alert: true,
      announcement: false,
      badge: true,
      carPlay: false,
      criticalAlert: false,
      provisional: false,
      sound: true,
    );

    debugPrint(
      '[FirebaseMessagingService] '
      'Authorization: ${settings.authorizationStatus}',
    );
  }

  Future<void> _configureForegroundPresentation() async {
    await _messaging.setForegroundNotificationPresentationOptions(
      alert: false,
      badge: false,
      sound: false,
    );
  }

  Future<void> _listenToMessages() async {
    _foregroundSubscription = FirebaseMessaging.onMessage.listen(
      _handleForegroundMessage,
    );

    _openedAppSubscription = FirebaseMessaging.onMessageOpenedApp.listen(
      _handleOpenedAppMessage,
    );
  }

  Future<void> _handleForegroundMessage(RemoteMessage message) async {
    debugPrint(
      '[FirebaseMessagingService] '
      'Foreground message: ${message.messageId}',
    );

    print("FCM MESSAGE RECEIVED");
    print("Title: ${message.notification?.title}");
    print("Body: ${message.notification?.body}");
    print("Data: ${message.data}");

    debugPrint(
      '[FirebaseMessagingService] '
      'Data: ${message.data}',
    );

    final notification = AppNotificationModel.fromRemoteMessage(message);

    if (notification.type.isEmpty) {
      debugPrint(
        '[FirebaseMessagingService] '
        'Notification type is missing',
      );
    }

    await NotificationService.instance.showForegroundNotification(notification);

    NotificationHandler.instance.handleForegroundMessage(message);
  }

  void _handleOpenedAppMessage(RemoteMessage message) {
    debugPrint(
      '[FirebaseMessagingService] '
      'Notification tapped from background',
    );

    NotificationHandler.instance.handleMessageOpenedApp(message);
  }

  Future<void> _handleInitialMessage() async {
    final message = await _messaging.getInitialMessage();

    if (message == null) {
      debugPrint(
        '[FirebaseMessagingService] '
        'Normal app launch - no notification tap',
      );

      return;
    }

    debugPrint(
      '[FirebaseMessagingService] '
      'App opened from terminated notification',
    );

    NotificationHandler.instance.handleInitialMessage(message);
  }

  Future<void> _listenToTokenRefresh() async {
    _tokenRefreshSubscription = _messaging.onTokenRefresh.listen((token) {
      debugPrint(
        '[FirebaseMessagingService] '
        'FCM token refreshed: $token',
      );
    });
  }

  Future<String?> getToken() async {
    try {
      final token = await _messaging.getToken();

      debugPrint(
        '[FirebaseMessagingService] '
        'FCM token: $token',
      );

      return token;
    } catch (e) {
      debugPrint(
        '[FirebaseMessagingService] '
        'Token error: $e',
      );

      return null;
    }
  }

  Future<void> dispose() async {
    await _foregroundSubscription?.cancel();
    await _openedAppSubscription?.cancel();
    await _tokenRefreshSubscription?.cancel();

    _foregroundSubscription = null;
    _openedAppSubscription = null;
    _tokenRefreshSubscription = null;

    _initialized = false;
  }
}
