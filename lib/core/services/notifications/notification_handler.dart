import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

import 'notification_models.dart';
import 'notification_navigation.dart';

class NotificationHandler {
  NotificationHandler._();

  static final NotificationHandler instance = NotificationHandler._();

  void handleForegroundMessage(RemoteMessage message) {
    debugPrint('[NotificationHandler] Foreground notification received');

    _logMessage(message);
  }

  void handleMessageOpenedApp(RemoteMessage message) {
    debugPrint('[NotificationHandler] Background notification tapped');

    _logMessage(message);

    final notification = AppNotificationModel.fromRemoteMessage(message);

    if (notification.type.isEmpty) {
      debugPrint(
        '[NotificationHandler] '
        'Notification type is missing',
      );
    }

    NotificationNavigation.instance.handleNotificationTap(notification);
  }

  void handleInitialMessage(RemoteMessage message) {
    debugPrint('[NotificationHandler] Terminated notification tapped');

    _logMessage(message);

    final notification = AppNotificationModel.fromRemoteMessage(message);

    if (notification.type.isEmpty) {
      debugPrint(
        '[NotificationHandler] '
        'Notification type is missing',
      );
    }

    NotificationNavigation.instance.handleNotificationTap(notification);
  }

  void _logMessage(RemoteMessage message) {
    debugPrint('[NotificationHandler] Message ID: ${message.messageId}');

    debugPrint(
      '[NotificationHandler] '
      'Title: ${message.notification?.title}',
    );

    debugPrint(
      '[NotificationHandler] '
      'Body: ${message.notification?.body}',
    );

    debugPrint(
      '[NotificationHandler] '
      'Data: ${message.data}',
    );

    debugPrint(
      '[NotificationHandler] '
      'From: ${message.from}',
    );

    debugPrint(
      '[NotificationHandler] '
      'Category: ${message.category}',
    );
  }
}
