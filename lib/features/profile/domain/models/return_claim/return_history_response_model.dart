class ReturnHistoryResponseModel {
  final bool success;
  final String message;
  final ReturnHistoryDataModel data;

  const ReturnHistoryResponseModel({
    required this.success,
    required this.message,
    required this.data,
  });

  factory ReturnHistoryResponseModel.fromJson(Map<String, dynamic> json) {
    return ReturnHistoryResponseModel(
      success: json['success'] ?? false,
      message: json['message']?.toString() ?? '',
      data: ReturnHistoryDataModel.fromJson(
        json['data'] is Map<String, dynamic>
            ? json['data'] as Map<String, dynamic>
            : const {},
      ),
    );
  }
}

class ReturnHistoryDataModel {
  final List<ReturnHistoryModel> data;
  final int totalItems;
  final int totalPages;
  final String? from;
  final String? to;

  const ReturnHistoryDataModel({
    required this.data,
    required this.totalItems,
    required this.totalPages,
    this.from,
    this.to,
  });

  factory ReturnHistoryDataModel.fromJson(Map<String, dynamic> json) {
    return ReturnHistoryDataModel(
      data: (json['data'] as List<dynamic>? ?? [])
          .whereType<Map>()
          .map(
            (item) => ReturnHistoryModel.fromJson(
              Map<String, dynamic>.from(item),
            ),
          )
          .toList(),
      totalItems: _asInt(json['totalItems']),
      totalPages: _asInt(json['totalPages']),
      from: json['from']?.toString(),
      to: json['to']?.toString(),
    );
  }
}

class ReturnHistoryModel {
  final String id;
  final String returnId;
  final String orderId;
  final String userId;
  final String itemId;
  final int returnQuantity;
  final String reason;
  final String comments;
  final List<String> images;
  final String currentStatus;
  final String status;
  final bool isCompleted;
  final String? date;
  final String? time;
  final DateTime? completedAt;
  final int? timestamp;
  final ReturnStatusDateModel? statusDate;
  final ProductDetailsModel productId;
  final VendorProductModel vendorProductId;
  final List<ReturnTrackingStepModel> trackingTimeline;
  final ReturnLogisticsModel? logistics;
  final List<ReturnEventModel> timeline;
  final ReturnRefundModel? refund;
  final double itemRefundAmount;
  final ReturnAddressModel? destination;
  final ReturnAddressModel? pickupAddress;
  final ReturnWarehouseModel? warehouse;
  final String adminComments;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const ReturnHistoryModel({
    required this.id,
    required this.returnId,
    required this.orderId,
    required this.userId,
    required this.itemId,
    required this.returnQuantity,
    required this.reason,
    required this.comments,
    required this.images,
    required this.currentStatus,
    required this.status,
    required this.isCompleted,
    this.date,
    this.time,
    this.completedAt,
    this.timestamp,
    this.statusDate,
    required this.productId,
    required this.vendorProductId,
    required this.trackingTimeline,
    this.logistics,
    required this.timeline,
    this.refund,
    this.itemRefundAmount = 0,
    this.destination,
    this.pickupAddress,
    this.warehouse,
    required this.adminComments,
    this.createdAt,
    this.updatedAt,
  });

  String get displayStatus {
    final value = currentStatus.trim().isNotEmpty ? currentStatus : status;
    return value.trim();
  }

  double get displayRefund {
    final nested = refund?.refundAmount ?? 0;
    if (nested > 0) return nested;
    return itemRefundAmount;
  }

  String? get displayDateTime {
    final d = (date ?? statusDate?.date)?.trim() ?? '';
    final t = (time ?? statusDate?.time)?.trim() ?? '';
    if (d.isEmpty && t.isEmpty) return null;
    if (d.isEmpty) return t;
    if (t.isEmpty) return d;
    return '$d, $t';
  }

  factory ReturnHistoryModel.fromJson(Map<String, dynamic> json) {
    final rawOrderId = json['orderId'];
    String orderId = '';
    if (rawOrderId is Map) {
      orderId = rawOrderId['orderId']?.toString() ??
          rawOrderId['_id']?.toString() ??
          '';
    } else {
      orderId = rawOrderId?.toString() ?? '';
    }

    return ReturnHistoryModel(
      id: json['_id']?.toString() ?? '',
      returnId: json['returnId']?.toString() ?? '',
      orderId: orderId,
      userId: json['userId']?.toString() ?? '',
      itemId: json['itemId']?.toString() ?? '',
      returnQuantity: _asInt(json['returnQuantity']),
      reason: json['reason']?.toString() ?? '',
      comments: json['comments']?.toString() ?? '',
      images: (json['images'] as List<dynamic>? ?? [])
          .map((image) => image.toString())
          .where((e) => e.trim().isNotEmpty)
          .toList(),
      currentStatus: json['currentStatus']?.toString() ??
          json['status']?.toString() ??
          '',
      status: json['status']?.toString() ??
          json['currentStatus']?.toString() ??
          '',
      isCompleted: json['isCompleted'] == true,
      date: _nullableStr(json['date']),
      time: _nullableStr(json['time']),
      completedAt: _parseDate(json['completedAt']),
      timestamp: _asIntOrNull(json['timestamp']),
      statusDate: json['statusDate'] is Map
          ? ReturnStatusDateModel.fromJson(
              Map<String, dynamic>.from(json['statusDate'] as Map),
            )
          : null,
      productId: ProductDetailsModel.fromJson(
        json['productId'] is Map
            ? Map<String, dynamic>.from(json['productId'] as Map)
            : const {},
      ),
      vendorProductId: VendorProductModel.fromJson(
        json['vendorProductId'] is Map
            ? Map<String, dynamic>.from(json['vendorProductId'] as Map)
            : const {},
      ),
      trackingTimeline: (json['trackingTimeline'] as List<dynamic>? ?? [])
          .whereType<Map>()
          .map(
            (item) => ReturnTrackingStepModel.fromJson(
              Map<String, dynamic>.from(item),
            ),
          )
          .toList(),
      logistics: json['logistics'] is Map
          ? ReturnLogisticsModel.fromJson(
              Map<String, dynamic>.from(json['logistics'] as Map),
            )
          : null,
      timeline: (json['timeline'] as List<dynamic>? ?? [])
          .whereType<Map>()
          .map(
            (item) => ReturnEventModel.fromJson(
              Map<String, dynamic>.from(item),
            ),
          )
          .toList(),
      refund: json['refund'] is Map
          ? ReturnRefundModel.fromJson(
              Map<String, dynamic>.from(json['refund'] as Map),
            )
          : null,
      itemRefundAmount: _asDouble(json['refundAmount']),
      destination: json['destination'] is Map
          ? ReturnAddressModel.fromJson(
              Map<String, dynamic>.from(json['destination'] as Map),
            )
          : null,
      pickupAddress: json['pickupAddress'] is Map
          ? ReturnAddressModel.fromJson(
              Map<String, dynamic>.from(json['pickupAddress'] as Map),
            )
          : null,
      warehouse: json['warehouse'] is Map
          ? ReturnWarehouseModel.fromJson(
              Map<String, dynamic>.from(json['warehouse'] as Map),
            )
          : null,
      adminComments: json['adminComments']?.toString() ?? '',
      createdAt: _parseDate(json['createdAt']),
      updatedAt: _parseDate(json['updatedAt']),
    );
  }
}

class ReturnStatusDateModel {
  final DateTime? completedAt;
  final String? date;
  final String? time;
  final int? timestamp;

  const ReturnStatusDateModel({
    this.completedAt,
    this.date,
    this.time,
    this.timestamp,
  });

  factory ReturnStatusDateModel.fromJson(Map<String, dynamic> json) {
    return ReturnStatusDateModel(
      completedAt: _parseDate(json['completedAt']),
      date: _nullableStr(json['date']),
      time: _nullableStr(json['time']),
      timestamp: _asIntOrNull(json['timestamp']),
    );
  }

  String? get displayDateTime {
    final d = date?.trim() ?? '';
    final t = time?.trim() ?? '';
    if (d.isEmpty && t.isEmpty) return null;
    if (d.isEmpty) return t;
    if (t.isEmpty) return d;
    return '$d, $t';
  }
}

class ReturnTrackingStepModel {
  final String stage;
  final String title;
  final String description;
  final bool isCompleted;
  final DateTime? completedAt;
  final String? date;
  final String? time;
  final int? timestamp;

  const ReturnTrackingStepModel({
    required this.stage,
    required this.title,
    required this.description,
    required this.isCompleted,
    this.completedAt,
    this.date,
    this.time,
    this.timestamp,
  });

  String? get displayDateTime {
    if (!isCompleted) return null;
    final d = date?.trim() ?? '';
    final t = time?.trim() ?? '';
    if (d.isEmpty && t.isEmpty) return null;
    if (d.isEmpty) return t;
    if (t.isEmpty) return d;
    return '$d, $t';
  }

  factory ReturnTrackingStepModel.fromJson(Map<String, dynamic> json) {
    final completed = json['isCompleted'] == true;
    return ReturnTrackingStepModel(
      stage: json['stage']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      isCompleted: completed,
      completedAt: completed ? _parseDate(json['completedAt']) : null,
      date: completed ? _nullableStr(json['date']) : null,
      time: completed ? _nullableStr(json['time']) : null,
      timestamp: completed ? _asIntOrNull(json['timestamp']) : null,
    );
  }
}

class ReturnEventModel {
  final String status;
  final String externalStatus;
  final String message;
  final String location;
  final DateTime? occurredAt;
  final DateTime? completedAt;
  final String? date;
  final String? time;
  final int? timestamp;

  const ReturnEventModel({
    required this.status,
    required this.externalStatus,
    required this.message,
    required this.location,
    this.occurredAt,
    this.completedAt,
    this.date,
    this.time,
    this.timestamp,
  });

  String? get displayDateTime {
    final d = date?.trim() ?? '';
    final t = time?.trim() ?? '';
    if (d.isEmpty && t.isEmpty) return null;
    if (d.isEmpty) return t;
    if (t.isEmpty) return d;
    return '$d, $t';
  }

  factory ReturnEventModel.fromJson(Map<String, dynamic> json) {
    return ReturnEventModel(
      status: json['status']?.toString() ?? '',
      externalStatus: json['externalStatus']?.toString() ?? '',
      message: json['message']?.toString() ?? '',
      location: json['location']?.toString() ?? '',
      occurredAt: _parseDate(json['occurredAt']),
      completedAt: _parseDate(json['completedAt']),
      date: _nullableStr(json['date']),
      time: _nullableStr(json['time']),
      timestamp: _asIntOrNull(json['timestamp']),
    );
  }
}

class ReturnLogisticsModel {
  final String partnerName;
  final String courierName;
  final String courierCompanyId;
  final String awbNumber;
  final String trackingUrl;
  final String labelUrl;
  final String pickupStatus;
  final ReturnStatusDateModel? pickupScheduledAt;
  final ReturnStatusDateModel? returnedToWarehouseAt;

  const ReturnLogisticsModel({
    required this.partnerName,
    required this.courierName,
    required this.courierCompanyId,
    required this.awbNumber,
    required this.trackingUrl,
    required this.labelUrl,
    required this.pickupStatus,
    this.pickupScheduledAt,
    this.returnedToWarehouseAt,
  });

  factory ReturnLogisticsModel.fromJson(Map<String, dynamic> json) {
    return ReturnLogisticsModel(
      partnerName: json['partnerName']?.toString() ??
          json['courierName']?.toString() ??
          '',
      courierName: json['courierName']?.toString() ??
          json['partnerName']?.toString() ??
          '',
      courierCompanyId: json['courierCompanyId']?.toString() ?? '',
      awbNumber: json['awbNumber']?.toString() ?? '',
      trackingUrl: json['trackingUrl']?.toString() ?? '',
      labelUrl: json['labelUrl']?.toString() ?? '',
      pickupStatus: json['pickupStatus']?.toString() ?? '',
      pickupScheduledAt: json['pickupScheduledAt'] is Map
          ? ReturnStatusDateModel.fromJson(
              Map<String, dynamic>.from(json['pickupScheduledAt'] as Map),
            )
          : null,
      returnedToWarehouseAt: json['returnedToWarehouseAt'] is Map
          ? ReturnStatusDateModel.fromJson(
              Map<String, dynamic>.from(json['returnedToWarehouseAt'] as Map),
            )
          : null,
    );
  }
}

class ReturnRefundModel {
  final double amount;
  final double refundAmount;
  final String? refundId;
  final String refundStatus;
  final String? refundPaymentId;
  final String refundMethod;
  final ReturnStatusDateModel? refundedAt;
  final String notes;

  const ReturnRefundModel({
    required this.amount,
    required this.refundAmount,
    this.refundId,
    required this.refundStatus,
    this.refundPaymentId,
    required this.refundMethod,
    this.refundedAt,
    required this.notes,
  });

  factory ReturnRefundModel.fromJson(Map<String, dynamic> json) {
    final amount = _asDouble(json['amount']);
    final refundAmount = _asDouble(json['refundAmount']);
    return ReturnRefundModel(
      amount: amount,
      refundAmount: refundAmount > 0 ? refundAmount : amount,
      refundId: _nullableStr(json['refundId']),
      refundStatus: json['refundStatus']?.toString() ?? '',
      refundPaymentId: _nullableStr(json['refundPaymentId']),
      refundMethod: json['refundMethod']?.toString() ?? '',
      refundedAt: json['refundedAt'] is Map
          ? ReturnStatusDateModel.fromJson(
              Map<String, dynamic>.from(json['refundedAt'] as Map),
            )
          : null,
      notes: json['notes']?.toString() ?? '',
    );
  }
}

class ReturnAddressModel {
  final String fullName;
  final String mobileNo;
  final String address;
  final String city;
  final String state;
  final String pinCode;
  final String landmark;

  const ReturnAddressModel({
    required this.fullName,
    required this.mobileNo,
    required this.address,
    required this.city,
    required this.state,
    required this.pinCode,
    required this.landmark,
  });

  String get formattedAddress {
    final parts = <String>[
      if (address.trim().isNotEmpty) address.trim(),
      if (landmark.trim().isNotEmpty) landmark.trim(),
      if (city.trim().isNotEmpty) city.trim(),
      if (state.trim().isNotEmpty) state.trim(),
      if (pinCode.trim().isNotEmpty) pinCode.trim(),
    ];
    return parts.join(', ');
  }

  factory ReturnAddressModel.fromJson(Map<String, dynamic> json) {
    return ReturnAddressModel(
      fullName: json['fullName']?.toString() ?? '',
      mobileNo: json['mobileNo']?.toString() ?? '',
      address: json['address']?.toString() ?? '',
      city: json['city']?.toString() ?? '',
      state: json['state']?.toString() ?? '',
      pinCode: json['pinCode']?.toString() ??
          json['pincode']?.toString() ??
          '',
      landmark: json['landmark']?.toString() ?? '',
    );
  }
}

class ReturnWarehouseModel {
  final String id;
  final String name;
  final String address;
  final String city;
  final String state;
  final String pinCode;

  const ReturnWarehouseModel({
    required this.id,
    required this.name,
    required this.address,
    required this.city,
    required this.state,
    required this.pinCode,
  });

  String get formattedAddress {
    final parts = <String>[
      if (address.trim().isNotEmpty) address.trim(),
      if (city.trim().isNotEmpty) city.trim(),
      if (state.trim().isNotEmpty) state.trim(),
      if (pinCode.trim().isNotEmpty) pinCode.trim(),
    ];
    return parts.join(', ');
  }

  factory ReturnWarehouseModel.fromJson(Map<String, dynamic> json) {
    return ReturnWarehouseModel(
      id: json['id']?.toString() ?? json['_id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      address: json['address']?.toString() ?? '',
      city: json['city']?.toString() ?? '',
      state: json['state']?.toString() ?? '',
      pinCode: json['pinCode']?.toString() ??
          json['pincode']?.toString() ??
          '',
    );
  }
}

class VendorProductModel {
  final String id;
  final double? price;
  final String returnPolicy;

  const VendorProductModel({
    required this.id,
    this.price,
    required this.returnPolicy,
  });

  factory VendorProductModel.fromJson(Map<String, dynamic> json) {
    return VendorProductModel(
      id: json['_id']?.toString() ?? '',
      price: json['price'] == null ? null : _asDouble(json['price']),
      returnPolicy: json['returnPolicy']?.toString() ?? '',
    );
  }
}

class ProductDetailsModel {
  final String id;
  final String name;
  final String productName;
  final String thumbnail;
  final String sku;
  final String unit;

  const ProductDetailsModel({
    required this.id,
    required this.name,
    required this.productName,
    required this.thumbnail,
    required this.sku,
    required this.unit,
  });

  String get displayName {
    if (productName.trim().isNotEmpty) return productName.trim();
    return name.trim();
  }

  factory ProductDetailsModel.fromJson(Map<String, dynamic> json) {
    final name = json['name']?.toString() ?? '';
    final productName = json['productName']?.toString() ?? '';
    return ProductDetailsModel(
      id: json['_id']?.toString() ?? '',
      name: name.isNotEmpty ? name : productName,
      productName: productName.isNotEmpty ? productName : name,
      thumbnail: json['thumbnail']?.toString() ?? '',
      sku: json['sku']?.toString() ?? '',
      unit: json['unit']?.toString() ?? '',
    );
  }
}

/// Kept for older call sites that still reference nested order objects.
class OrderDetailsModel {
  final String id;
  final String orderId;
  final String orderStatus;
  final DateTime? createdAt;

  const OrderDetailsModel({
    required this.id,
    required this.orderId,
    required this.orderStatus,
    required this.createdAt,
  });

  factory OrderDetailsModel.fromJson(Map<String, dynamic> json) {
    return OrderDetailsModel(
      id: json['_id']?.toString() ?? '',
      orderId: json['orderId']?.toString() ?? '',
      orderStatus: json['orderStatus']?.toString() ?? '',
      createdAt: _parseDate(json['createdAt']),
    );
  }
}

int _asInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString() ?? '') ?? 0;
}

int? _asIntOrNull(dynamic value) {
  if (value == null) return null;
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value.toString());
}

double _asDouble(dynamic value) {
  if (value is double) return value;
  if (value is num) return value.toDouble();
  return double.tryParse(value?.toString() ?? '') ?? 0;
}

String? _nullableStr(dynamic value) {
  final text = value?.toString().trim();
  if (text == null || text.isEmpty || text.toLowerCase() == 'null') {
    return null;
  }
  return text;
}

DateTime? _parseDate(dynamic value) {
  if (value == null) return null;
  return DateTime.tryParse(value.toString());
}
