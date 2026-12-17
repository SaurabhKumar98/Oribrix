class NotificationConstants {
  NotificationConstants._();

  static const String offer = 'OFFER';
  static const String info = 'INFO';
  static const String system = 'SYSTEM';
  static const String broadcast = 'BROADCAST';

  static const String orderPlaced = 'ORDER_PLACED';
  static const String orderAccepted = 'ORDER_ACCEPTED';
  static const String orderPacked = 'ORDER_PACKED';
  static const String orderShipped = 'ORDER_SHIPPED';
  static const String outForDelivery = 'OUT_FOR_DELIVERY';
  static const String orderDelivered = 'ORDER_DELIVERED';
  static const String orderCancelled = 'ORDER_CANCELLED';

  static const String referralUsed = 'REFERRAL_USED';
  static const String couponApproved = 'COUPON_APPROVED';
  static const String couponRejected = 'COUPON_REJECTED';

  static const String rfqApproved = 'RFQ_APPROVED';
  static const String rfqRejected = 'RFQ_REJECTED';

  static const String rmcLeadSuccess = 'RMC_LEAD_SUCCESS';
  static const String rmcRequests = 'RMC_REQUESTS';

  static bool opensRmcRequests({
    required String type,
    String? screen,
    String? redirectTo,
  }) {
    if (type.trim().toUpperCase() == rmcLeadSuccess) return true;
    if (screen?.trim().toUpperCase() == rmcRequests) return true;
    if (redirectTo?.trim().toUpperCase() == rmcRequests) return true;
    return false;
  }

  static const String typeKey = 'type';
  static const String notificationTypeKey = 'notificationType';

  static const String orderIdKey = 'orderId';
  static const String productIdKey = 'productId';
  static const String categoryIdKey = 'categoryId';

  static const String notificationIdKey = 'notificationId';
  static const String idKey = 'id';

  static const String channelId = 'oribrix_notifications';
  static const String channelName = 'oribrix Notifications';

  static const String channelDescription =
      'Notifications from oribrix for orders, offers and updates';

  static const String payloadKey = 'notification_payload';
}
