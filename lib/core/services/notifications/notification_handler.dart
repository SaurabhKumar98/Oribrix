import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'notification_models.dart';
import 'notification_navigation.dart';

class NotificationHandler {
  NotificationHandler._();

  static final NotificationHandler instance = NotificationHandler._();

  void handleForegroundMessage(RemoteMessage message) {
    debugPrint('[NotificationHandler] Foreground notification received');

    debugPrint('[NotificationHandler] Data: ${message.data}');
  }

  void handleMessageOpenedApp(RemoteMessage message) {
    debugPrint('[NotificationHandler] Background notification tapped');

    final notification = AppNotificationModel.fromRemoteMessage(message);

    NotificationNavigation.instance.handleNotificationTap(notification);
  }

  void handleInitialMessage(RemoteMessage message) {
    debugPrint('[NotificationHandler] Terminated notification tapped');

    final notification = AppNotificationModel.fromRemoteMessage(message);

    NotificationNavigation.instance.handleNotificationTap(notification);
  }
}
