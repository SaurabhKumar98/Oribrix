import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

class FirebaseMessagingService {
  FirebaseMessagingService._();

  static final instance = FirebaseMessagingService._();

  final FirebaseMessaging _messaging = FirebaseMessaging.instance;

  Future<void> initialize() async {
    try {
      await _messaging.setAutoInitEnabled(true);

      debugPrint("Firebase Messaging Initialized");
    } catch (e, stack) {
      debugPrint("Firebase Messaging Error : $e");

      debugPrintStack(stackTrace: stack);
    }
  }

  Future<NotificationSettings> requestPermission() {
    return _messaging.requestPermission(alert: true, badge: true, sound: true);
  }

  Future<String?> getToken() async {
    try {
      final token = await _messaging.getToken();

      debugPrint("FCM TOKEN : $token");

      return token;
    } catch (e) {
      debugPrint("FCM Token Error : $e");

      return null;
    }
  }

  Stream<String> get onTokenRefresh => _messaging.onTokenRefresh;

  Stream<RemoteMessage> get onMessage => FirebaseMessaging.onMessage;

  Stream<RemoteMessage> get onMessageOpenedApp =>
      FirebaseMessaging.onMessageOpenedApp;

  Future<RemoteMessage?> getInitialMessage() => _messaging.getInitialMessage();

  @pragma('vm:entry-point')
  static Future<void> backgroundHandler(RemoteMessage message) async {
    debugPrint("Background Message : ${message.data}");
  }
}
