import 'package:firebase_messaging/firebase_messaging.dart';
import 'notification_constants.dart';

class AppNotificationModel {
  final String? notificationId;
  final String type;
  final String title;
  final String body;

  final String? orderId;
  final String? orderNumber;
  final String? productId;
  final String? categoryId;
  final String? rfqId;
  final String? rfqNumber;
  final String? adminRemarks;
  final String? adminQuotedAmount;

  final Map<String, dynamic> data;

  const AppNotificationModel({
    this.notificationId,
    required this.type,
    required this.title,
    required this.body,
    this.orderId,
    this.orderNumber,
    this.productId,
    this.categoryId,
    this.rfqId,
    this.rfqNumber,
    this.adminRemarks,
    this.adminQuotedAmount,
    this.data = const {},
  });

  factory AppNotificationModel.fromRemoteMessage(RemoteMessage message) {
    final data = Map<String, dynamic>.from(message.data);

    final String type =
        _readString(data[NotificationConstants.typeKey]) ??
        _readString(data[NotificationConstants.notificationTypeKey]) ??
        '';

    return AppNotificationModel(
      notificationId: _readString(
        data[NotificationConstants.notificationIdKey],
      ),
      type: type.toUpperCase(),
      title:
          message.notification?.title ??
          _readString(data['title']) ??
          'Oribrix',
      body: message.notification?.body ?? _readString(data['body']) ?? '',
      orderId: _readString(data[NotificationConstants.orderIdKey]),
      orderNumber: _readString(data['orderNumber']),
      productId: _readString(data[NotificationConstants.productIdKey]),
      categoryId: _readString(data[NotificationConstants.categoryIdKey]),
      rfqId: _readString(data['rfqId']),
      rfqNumber: _readString(data['rfqNumber']),
      adminRemarks: _readString(data['adminRemarks']),
      adminQuotedAmount: _readString(data['adminQuotedAmount']),
      data: data,
    );
  }

  factory AppNotificationModel.fromPayload(Map<String, dynamic> data) {
    final String type =
        _readString(data[NotificationConstants.typeKey]) ??
        _readString(data[NotificationConstants.notificationTypeKey]) ??
        '';

    return AppNotificationModel(
      notificationId: _readString(
        data[NotificationConstants.notificationIdKey],
      ),
      type: type.toUpperCase(),
      title: _readString(data['title']) ?? 'Oribrix',
      body: _readString(data['body']) ?? '',
      orderId: _readString(data[NotificationConstants.orderIdKey]),
      orderNumber: _readString(data['orderNumber']),
      productId: _readString(data[NotificationConstants.productIdKey]),
      categoryId: _readString(data[NotificationConstants.categoryIdKey]),
      rfqId: _readString(data['rfqId']),
      rfqNumber: _readString(data['rfqNumber']),
      adminRemarks: _readString(data['adminRemarks']),
      adminQuotedAmount: _readString(data['adminQuotedAmount']),
      data: Map<String, dynamic>.from(data),
    );
  }

  Map<String, dynamic> toPayload() {
    return {
      NotificationConstants.notificationIdKey: notificationId,
      NotificationConstants.typeKey: type,
      'title': title,
      'body': body,
      NotificationConstants.orderIdKey: orderId,
      'orderNumber': orderNumber,
      NotificationConstants.productIdKey: productId,
      NotificationConstants.categoryIdKey: categoryId,
      'rfqId': rfqId,
      'rfqNumber': rfqNumber,
      'adminRemarks': adminRemarks,
      'adminQuotedAmount': adminQuotedAmount,
      ...data,
    };
  }

  bool get isOrderNotification {
    return {
      NotificationConstants.orderPlaced,
      NotificationConstants.orderAccepted,
      NotificationConstants.orderPacked,
      NotificationConstants.orderShipped,
      NotificationConstants.outForDelivery,
      NotificationConstants.orderDelivered,
      NotificationConstants.orderCancelled,
    }.contains(type);
  }

  bool get requiresOrderId => isOrderNotification;

  bool get hasValidOrderId {
    return orderId != null && orderId!.trim().isNotEmpty;
  }

  String? get leadId => _readString(data['leadId']);

  String? get screen => _readString(data['screen']);

  String? get redirectTo => _readString(data['redirectTo']);

  static String? _readString(dynamic value) {
    if (value == null) {
      return null;
    }

    final result = value.toString().trim();

    if (result.isEmpty || result.toLowerCase() == 'null') {
      return null;
    }

    return result;
  }
}
