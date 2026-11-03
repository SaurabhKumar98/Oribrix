import 'dart:async';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:housizy/core/storage/app_preferences.dart';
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
  bool _initialMessageHandled = false;

  @pragma('vm:entry-point')
  static Future<void> backgroundHandler(RemoteMessage message) async {
    try {
      await Firebase.initializeApp();
    } catch (e) {
      debugPrint(
        '[FirebaseMessagingService] '
        'Background Firebase initialization error: $e',
      );
    }

    debugPrint(
      '[FirebaseMessagingService] '
      'Background message received: ${message.messageId}',
    );

    debugPrint(
      '[FirebaseMessagingService] '
      'Background notification: ${message.notification}',
    );

    debugPrint(
      '[FirebaseMessagingService] '
      'Background title: ${message.notification?.title}',
    );

    debugPrint(
      '[FirebaseMessagingService] '
      'Background body: ${message.notification?.body}',
    );

    debugPrint(
      '[FirebaseMessagingService] '
      'Background data: ${message.data}',
    );
  }

  Future<void> _fetchAndSaveToken() async {
    await getToken();
  }

  Future<void> initialize() async {
    if (_initialized) return;

    await _requestPermission();
    await _configureForegroundPresentation();
    await _listenToMessages();
    await _listenToTokenRefresh();
    await _fetchAndSaveToken();

    _initialized = true;
    debugPrint('[FirebaseMessagingService] Initialized');
  }

  /// Call AFTER router + NotificationNavigation are ready.
  /// Handles app opened from a terminated state by tapping an FCM notification.
  Future<void> handleInitialMessage() async {
    if (_initialMessageHandled) {
      return;
    }

    _initialMessageHandled = true;

    try {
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

      debugPrint(
        '[FirebaseMessagingService] '
        'Initial message ID: ${message.messageId}',
      );

      debugPrint(
        '[FirebaseMessagingService] '
        'Initial message data: ${message.data}',
      );

      NotificationHandler.instance.handleInitialMessage(message);
    } catch (e) {
      debugPrint(
        '[FirebaseMessagingService] '
        'Initial message error: $e',
      );
    }
  }

  Future<void> _requestPermission() async {
    try {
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

      debugPrint(
        '[FirebaseMessagingService] '
        'Alert: ${settings.alert}',
      );

      debugPrint(
        '[FirebaseMessagingService] '
        'Badge: ${settings.badge}',
      );

      debugPrint(
        '[FirebaseMessagingService] '
        'Sound: ${settings.sound}',
      );
    } catch (e) {
      debugPrint(
        '[FirebaseMessagingService] '
        'Permission error: $e',
      );
    }
  }

  Future<void> _configureForegroundPresentation() async {
    try {
      await _messaging.setForegroundNotificationPresentationOptions(
        alert: true,
        badge: true,
        sound: true,
      );

      debugPrint(
        '[FirebaseMessagingService] '
        'Foreground notification presentation configured',
      );
    } catch (e) {
      debugPrint(
        '[FirebaseMessagingService] '
        'Foreground presentation error: $e',
      );
    }
  }

  Future<void> _listenToMessages() async {
    _foregroundSubscription = FirebaseMessaging.onMessage.listen(
      _handleForegroundMessage,
      onError: (Object error) {
        debugPrint(
          '[FirebaseMessagingService] '
          'Foreground stream error: $error',
        );
      },
    );

    _openedAppSubscription = FirebaseMessaging.onMessageOpenedApp.listen(
      _handleOpenedAppMessage,
      onError: (Object error) {
        debugPrint(
          '[FirebaseMessagingService] '
          'Opened app stream error: $error',
        );
      },
    );
  }

  Future<void> _handleForegroundMessage(RemoteMessage message) async {
    debugPrint(
      '[FirebaseMessagingService] '
      'Foreground message received: ${message.messageId}',
    );

    debugPrint(
      '[FirebaseMessagingService] '
      'Foreground notification: ${message.notification}',
    );

    debugPrint(
      '[FirebaseMessagingService] '
      'Title: ${message.notification?.title}',
    );

    debugPrint(
      '[FirebaseMessagingService] '
      'Body: ${message.notification?.body}',
    );

    debugPrint(
      '[FirebaseMessagingService] '
      'Data: ${message.data}',
    );

    debugPrint(
      '[FirebaseMessagingService] '
      'Category: ${message.category}',
    );

    debugPrint(
      '[FirebaseMessagingService] '
      'From: ${message.from}',
    );

    final notification = AppNotificationModel.fromRemoteMessage(message);

    if (notification.type.isEmpty) {
      debugPrint(
        '[FirebaseMessagingService] '
        'Notification type is missing',
      );
    }

    try {
      await NotificationService.instance.showForegroundNotification(
        notification,
      );
    } catch (e) {
      debugPrint(
        '[FirebaseMessagingService] '
        'Foreground notification display error: $e',
      );
    }

    NotificationHandler.instance.handleForegroundMessage(message);
  }

  void _handleOpenedAppMessage(RemoteMessage message) {
    debugPrint(
      '[FirebaseMessagingService] '
      'Notification tapped from background',
    );

    debugPrint(
      '[FirebaseMessagingService] '
      'Opened message ID: ${message.messageId}',
    );

    debugPrint(
      '[FirebaseMessagingService] '
      'Opened message data: ${message.data}',
    );

    NotificationHandler.instance.handleMessageOpenedApp(message);
  }

  Future<void> _listenToTokenRefresh() async {
    _tokenRefreshSubscription = _messaging.onTokenRefresh.listen(
      (token) async {
        debugPrint('[FirebaseMessagingService] FCM token refreshed: $token');
        await AppPreferences.saveFCMToken(token);
      },
      onError: (Object error) {
        debugPrint('[FirebaseMessagingService] Token refresh error: $error');
      },
    );
  }

  Future<String?> getToken() async {
    try {
      final token = await _messaging.getToken();
      debugPrint('[FirebaseMessagingService] FCM token: $token');

      if (token != null && token.isNotEmpty) {
        await AppPreferences.saveFCMToken(token);
      }
      return token;
    } catch (e) {
      debugPrint('[FirebaseMessagingService] Token error: $e');
      return null;
    }
  }

  Future<NotificationSettings> getNotificationSettings() async {
    final settings = await _messaging.getNotificationSettings();

    debugPrint(
      '[FirebaseMessagingService] '
      'Current authorization: ${settings.authorizationStatus}',
    );

    debugPrint(
      '[FirebaseMessagingService] '
      'Current alert: ${settings.alert}',
    );

    debugPrint(
      '[FirebaseMessagingService] '
      'Current badge: ${settings.badge}',
    );

    debugPrint(
      '[FirebaseMessagingService] '
      'Current sound: ${settings.sound}',
    );

    return settings;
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
