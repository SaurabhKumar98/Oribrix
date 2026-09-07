import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:housizy/core/router/app_routes.dart';
import 'notification_constants.dart';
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
      debugPrint('[NotificationNavigation] Router not initialized');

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
      router.go(AppRoutes.dashboard, extra: 0);

      await Future<void>.delayed(Duration.zero);

      if (target.extra != null) {
        router.push(target.location, extra: target.extra);
      } else {
        router.push(target.location);
      }

      _markHandled(notification);

      _pendingNotification = null;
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
    switch (notification.type) {
      // -------------------------------------------------------------------------
      // ORDER TRACKING
      // -------------------------------------------------------------------------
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

      // -------------------------------------------------------------------------
      // ORDER DELIVERED
      // -------------------------------------------------------------------------

      case NotificationConstants.orderDelivered:
        if (!notification.hasValidOrderId) {
          return const NotificationTarget(location: AppRoutes.dashboard);
        }

        return NotificationTarget(
          location: AppRoutes.deliveredOrder,
          extra: notification.orderId,
        );

      // -------------------------------------------------------------------------
      // ORDER CANCELLED
      // -------------------------------------------------------------------------

      case NotificationConstants.orderCancelled:
        if (!notification.hasValidOrderId) {
          return const NotificationTarget(location: AppRoutes.dashboard);
        }

        return NotificationTarget(
          location: AppRoutes.orderDetails,
          extra: notification.orderId,
        );

      // -------------------------------------------------------------------------
      // REFERRAL
      // -------------------------------------------------------------------------

      case NotificationConstants.referralUsed:
        return const NotificationTarget(location: AppRoutes.referEarn);

      // -------------------------------------------------------------------------
      // COUPON
      // -------------------------------------------------------------------------

      case NotificationConstants.couponApproved:
      case NotificationConstants.couponRejected:
        return const NotificationTarget(location: AppRoutes.claimVoucher);

      // -------------------------------------------------------------------------
      // RFQ
      // -------------------------------------------------------------------------

      case NotificationConstants.rfqApproved:
      case NotificationConstants.rfqRejected:
        return const NotificationTarget(location: AppRoutes.rfqHistory);

      // -------------------------------------------------------------------------
      // ALL OTHER NOTIFICATIONS
      // -------------------------------------------------------------------------

      case NotificationConstants.offer:
      case NotificationConstants.info:
      case NotificationConstants.system:
      case NotificationConstants.broadcast:
        return const NotificationTarget(
          location: AppRoutes.dashboard,
          extra: 0,
        );

      // -------------------------------------------------------------------------
      // UNKNOWN NOTIFICATION TYPE
      // -------------------------------------------------------------------------

      default:
        return const NotificationTarget(
          location: AppRoutes.dashboard,
          extra: 0,
        );
    }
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
