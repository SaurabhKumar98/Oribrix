import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

class FirebaseMessagingService {
  FirebaseMessagingService._();

  static final instance = FirebaseMessagingService._();

  final FirebaseMessaging _messaging = FirebaseMessaging.instance;

  Future<void> initialize() async {
    try {
      await _messaging.setAutoInitEnabled(true);

      await _messaging.setForegroundNotificationPresentationOptions(
        alert: true,
        badge: true,
        sound: true,
      );

      debugPrint('Firebase Messaging Initialized');
    } catch (e, stack) {
      debugPrint('Firebase Messaging Error: $e');
      debugPrintStack(stackTrace: stack);
    }
  }

  Future<NotificationSettings> requestPermission() async {
    try {
      final settings = await _messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
        provisional: false,
      );

      debugPrint('Notification Permission: ${settings.authorizationStatus}');

      return settings;
    } catch (e, stack) {
      debugPrint('Notification Permission Error: $e');
      debugPrintStack(stackTrace: stack);

      rethrow;
    }
  }

  Future<String?> getToken() async {
    try {
      final token = await _messaging.getToken();

      debugPrint('FCM TOKEN: $token');

      return token;
    } catch (e, stack) {
      debugPrint('FCM Token Error: $e');
      debugPrintStack(stackTrace: stack);

      return null;
    }
  }

  Stream<String> get onTokenRefresh => _messaging.onTokenRefresh;

  Stream<RemoteMessage> get onMessage => FirebaseMessaging.onMessage;

  Stream<RemoteMessage> get onMessageOpenedApp =>
      FirebaseMessaging.onMessageOpenedApp;

  Future<RemoteMessage?> getInitialMessage() {
    return _messaging.getInitialMessage();
  }

  @pragma('vm:entry-point')
  static Future<void> backgroundHandler(RemoteMessage message) async {
    try {
      await Firebase.initializeApp();

      debugPrint('Background Message ID: ${message.messageId}');

      debugPrint('Background Message Data: ${message.data}');
    } catch (e, stack) {
      debugPrint('Background Message Error: $e');
      debugPrintStack(stackTrace: stack);
    }
  }
}
