import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:housizy/core/router/app_routes.dart';
import 'package:housizy/core/services/notifications/notification_constants.dart';
import 'notification_models.dart';

class NotificationNavigation {
  NotificationNavigation._();

  static final NotificationNavigation instance = NotificationNavigation._();

  GoRouter? _router;

  AppNotificationModel? _pendingNotification;

  bool _isHomeReady = false;
  bool _isNavigating = false;

  final Set<String> _handledNotificationIds = {};

  void initialize({required GoRouter router}) {
    _router = router;

    debugPrint('[NotificationNavigation] Router initialized');

    // Initial FCM/local taps may arrive before the router is wired.
    _tryNavigatePendingNotification();
  }

  void markHomeReady() {
    _isHomeReady = true;

    debugPrint('[NotificationNavigation] Home is ready');

    _tryNavigatePendingNotification();
  }

  void markHomeNotReady() {
    _isHomeReady = false;

    debugPrint('[NotificationNavigation] Home is not ready');
  }

  void handleNotificationTap(AppNotificationModel notification) {
    debugPrint(
      '[NotificationNavigation] '
      'Notification tapped: ${notification.type}',
    );

    debugPrint(
      '[NotificationNavigation] '
      'Order ID: ${notification.orderId}',
    );

    if (_alreadyHandled(notification)) {
      debugPrint(
        '[NotificationNavigation] '
        'Notification already handled',
      );

      return;
    }

    _pendingNotification = notification;

    _tryNavigatePendingNotification();
  }

  Future<void> _tryNavigatePendingNotification() async {
    if (_isNavigating) {
      return;
    }

    final notification = _pendingNotification;

    if (notification == null) {
      return;
    }

    final router = _router;

    if (router == null) {
      debugPrint(
        '[NotificationNavigation] '
        'Router not initialized',
      );

      return;
    }

    if (!_isHomeReady) {
      debugPrint(
        '[NotificationNavigation] '
        'Home is not ready. Waiting...',
      );

      return;
    }

    final target = _getTarget(notification);

    _isNavigating = true;

    try {
      // Small delay so the first dashboard frame is fully mounted after cold start.
      await Future<void>.delayed(const Duration(milliseconds: 350));

      if (target.location == AppRoutes.dashboard) {
        if (target.extra != null) {
          router.go(target.location, extra: target.extra);
        } else {
          router.go(target.location);
        }
      } else {
        router.go(AppRoutes.dashboard, extra: 0);
        await Future<void>.delayed(const Duration(milliseconds: 150));
        router.push(target.location, extra: target.extra);
      }

      _markHandled(notification);

      _pendingNotification = null;

      debugPrint(
        '[NotificationNavigation] '
        'Navigated to: ${target.location}',
      );
    } catch (e) {
      debugPrint(
        '[NotificationNavigation] '
        'Navigation failed: $e',
      );
    } finally {
      _isNavigating = false;
    }
  }

  NotificationTarget _getTarget(AppNotificationModel notification) {
    if (NotificationConstants.opensRmcRequests(
      type: notification.type,
      screen: notification.screen,
      redirectTo: notification.redirectTo,
    )) {
      return NotificationTarget(
        location: AppRoutes.rmcRequests,
        extra: notification.leadId,
      );
    }

    if (_opensRfqHistory(notification)) {
      return const NotificationTarget(location: AppRoutes.rfqHistory);
    }

    switch (notification.type) {
      case NotificationConstants.orderPlaced:
      case NotificationConstants.orderAccepted:
      case NotificationConstants.orderPacked:
      case NotificationConstants.orderShipped:
      case NotificationConstants.outForDelivery:
        if (!notification.hasValidOrderId) {
          return const NotificationTarget(
            location: AppRoutes.dashboard,
            extra: 0,
          );
        }

        return NotificationTarget(
          location: AppRoutes.orderTracking,
          extra: notification.orderId,
        );

      case NotificationConstants.orderDelivered:
        if (!notification.hasValidOrderId) {
          return const NotificationTarget(location: AppRoutes.dashboard);
        }

        return NotificationTarget(
          location: AppRoutes.deliveredOrder,
          extra: notification.orderId,
        );

      case NotificationConstants.orderCancelled:
        if (!notification.hasValidOrderId) {
          return const NotificationTarget(location: AppRoutes.dashboard);
        }

        return NotificationTarget(
          location: AppRoutes.orderDetails,
          extra: notification.orderId,
        );

      case NotificationConstants.referralUsed:
        return const NotificationTarget(location: AppRoutes.referEarn);

      case NotificationConstants.couponApproved:
      case NotificationConstants.couponRejected:
        return const NotificationTarget(location: AppRoutes.claimVoucher);

      case NotificationConstants.offer:
      case NotificationConstants.info:
      case NotificationConstants.system:
      case NotificationConstants.broadcast:
        return const NotificationTarget(
          location: AppRoutes.dashboard,
          extra: 0,
        );

      default:
        return const NotificationTarget(
          location: AppRoutes.dashboard,
          extra: 0,
        );
    }
  }

  bool _opensRfqHistory(AppNotificationModel notification) {
    final redirect = notification.data['redirectTo']
        ?.toString()
        .trim()
        .toUpperCase();
    if (redirect == 'RFQ_HISTORY') return true;

    if (notification.type == NotificationConstants.rfqApproved ||
        notification.type == NotificationConstants.rfqRejected) {
      return true;
    }

    final rfqId = notification.rfqId?.trim() ?? '';
    return notification.type == NotificationConstants.orderPlaced &&
        rfqId.isNotEmpty;
  }

  bool _alreadyHandled(AppNotificationModel notification) {
    final id = notification.notificationId;

    if (id == null || id.isEmpty) {
      return false;
    }

    return _handledNotificationIds.contains(id);
  }

  void _markHandled(AppNotificationModel notification) {
    final id = notification.notificationId;

    if (id == null || id.isEmpty) {
      return;
    }

    _handledNotificationIds.add(id);

    if (_handledNotificationIds.length > 100) {
      _handledNotificationIds.remove(_handledNotificationIds.first);
    }
  }

  void clearPendingNotification() {
    _pendingNotification = null;
  }

  void dispose() {
    _router = null;
    _pendingNotification = null;
    _isHomeReady = false;
    _isNavigating = false;
  }
}

class NotificationTarget {
  final String location;
  final Object? extra;

  const NotificationTarget({required this.location, this.extra});
}
