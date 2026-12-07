class NotificationsResponseModel {
  final bool success;
  final String message;
  final NotificationsData data;

  const NotificationsResponseModel({
    required this.success,
    required this.message,
    required this.data,
  });

  factory NotificationsResponseModel.fromJson(Map<String, dynamic> json) {
    return NotificationsResponseModel(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: NotificationsData.fromJson(json['data'] ?? {}),
    );
  }

  Map<String, dynamic> toJson() {
    return {'success': success, 'message': message, 'data': data.toJson()};
  }
}

class NotificationsData {
  final List<NotificationItem> notifications;
  final int unreadCount;
  final NotificationPagination pagination;

  const NotificationsData({
    required this.notifications,
    required this.unreadCount,
    required this.pagination,
  });

  factory NotificationsData.fromJson(Map<String, dynamic> json) {
    return NotificationsData(
      notifications: (json['notifications'] as List<dynamic>? ?? [])
          .map((e) => NotificationItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      unreadCount: json['unreadCount'] ?? 0,
      pagination: NotificationPagination.fromJson(json['pagination'] ?? {}),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'notifications': notifications.map((e) => e.toJson()).toList(),
      'unreadCount': unreadCount,
      'pagination': pagination.toJson(),
    };
  }
}

class NotificationItem {
  final String id;
  final String title;
  final String body;
  final String notificationType;
  final String orderId;
  final String rfqId;
  final String redirectTo;
  final String createdAt;
  final String updatedAt;
  final int version;

  const NotificationItem({
    required this.id,
    required this.title,
    required this.body,
    required this.notificationType,
    required this.orderId,
    this.rfqId = '',
    this.redirectTo = '',
    required this.createdAt,
    required this.updatedAt,
    required this.version,
  });

  factory NotificationItem.fromJson(Map<String, dynamic> json) {
    return NotificationItem(
      id: json['_id'] ?? '',
      title: json['title'] ?? '',
      body: json['body'] ?? '',
      notificationType: json['notificationType'] ?? '',
      orderId: json['orderId']?.toString() ?? '',
      rfqId: _readRfqId(json),
      redirectTo: _readRedirect(json),
      createdAt: json['createdAt'] ?? '',
      updatedAt: json['updatedAt'] ?? '',
      version: json['__v'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'title': title,
      'body': body,
      'notificationType': notificationType,
      'orderId': orderId,
      'rfqId': rfqId,
      'redirectTo': redirectTo,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
      '__v': version,
    };
  }
}

String _readRfqId(Map<String, dynamic> json) {
  final direct = json['rfqId']?.toString().trim() ?? '';
  if (direct.isNotEmpty && direct.toLowerCase() != 'null') return direct;

  final data = json['data'];
  if (data is Map) {
    final nested = data['rfqId']?.toString().trim() ?? '';
    if (nested.isNotEmpty && nested.toLowerCase() != 'null') return nested;
  }

  return '';
}

String _readRedirect(Map<String, dynamic> json) {
  final direct = json['redirectTo']?.toString().trim() ?? '';
  if (direct.isNotEmpty && direct.toLowerCase() != 'null') return direct;

  final data = json['data'];
  if (data is Map) {
    final nested = data['redirectTo']?.toString().trim() ?? '';
    if (nested.isNotEmpty && nested.toLowerCase() != 'null') return nested;
  }

  return '';
}

class NotificationPagination {
  final int page;
  final int limit;
  final int total;
  final int totalPages;

  const NotificationPagination({
    required this.page,
    required this.limit,
    required this.total,
    required this.totalPages,
  });

  factory NotificationPagination.fromJson(Map<String, dynamic> json) {
    return NotificationPagination(
      page: json['page'] ?? 1,
      limit: json['limit'] ?? 10,
      total: json['total'] ?? 0,
      totalPages: json['totalPages'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'page': page,
      'limit': limit,
      'total': total,
      'totalPages': totalPages,
    };
  }
}
