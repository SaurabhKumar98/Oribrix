import 'package:equatable/equatable.dart';

class RfqHistoryResponseModel extends Equatable {
  final bool success;
  final List<RfqHistory> rfqs;
  final RfqPagination pagination;

  const RfqHistoryResponseModel({
    required this.success,
    required this.rfqs,
    required this.pagination,
  });

  factory RfqHistoryResponseModel.fromJson(Map<String, dynamic> json) {
    return RfqHistoryResponseModel(
      success: json['success'] ?? false,
      rfqs: _rfqList(json)
          .map((e) => RfqHistory.fromJson(e))
          .toList(),
      pagination: RfqPagination.fromJson(
        json['pagination'] as Map<String, dynamic>? ?? {},
      ),
    );
  }

  @override
  List<Object?> get props => [success, rfqs, pagination];
}

class RfqHistory extends Equatable {
  final String id;
  final String rfqId;
  final RfqAddress? address;
  final List<RfqHistoryProduct> products;
  final String status;
  final String notes;
  final DateTime? needBy;
  final String adminRemarks;
  final double adminQuotedAmount;
  final int quotedAmount;
  final String orderId;
  final String orderStatus;
  final bool canDelete;
  final String document;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final String? expiresAt;
  final int? expiresInDays;
  final bool isExpired;
  final String? expiryText;

  const RfqHistory({
    required this.id,
    required this.rfqId,
    this.address,
    required this.products,
    required this.status,
    required this.notes,
    this.quotedAmount = 0,
    this.orderId = '',
    this.orderStatus = '',
    this.canDelete = false,
    this.needBy,
    this.adminRemarks = '',
    this.adminQuotedAmount = 0,
    this.document = '',
    this.createdAt,
    this.updatedAt,
    this.expiresAt,
    this.expiresInDays,
    this.isExpired = false,
    this.expiryText,
  });

  factory RfqHistory.fromJson(Map<String, dynamic> json) {
    return RfqHistory(
      id: json['_id']?.toString() ?? '',
      rfqId: json['rfqId']?.toString() ?? '',
      address: json['addressId'] is Map
          ? RfqAddress.fromJson(
              Map<String, dynamic>.from(json['addressId'] as Map),
            )
          : null,
      products: (json['productIds'] as List<dynamic>? ?? [])
          .whereType<Map>()
          .map(
            (e) => RfqHistoryProduct.fromJson(Map<String, dynamic>.from(e)),
          )
          .toList(),
      status: json['status']?.toString() ?? '',
      notes: json['notes']?.toString() ?? '',
      needBy: DateTime.tryParse(json['needBy']?.toString() ?? ''),
      adminRemarks: json['adminRemarks']?.toString() ?? '',
      adminQuotedAmount: _asDouble(json['adminQuotedAmount']),
      quotedAmount: _asInt(json['quotedAmount']),
      orderId: _idOf(json['orderId']),
      orderStatus: json['orderStatus']?.toString().trim() ?? '',
      canDelete: json['canDelete'] == true,
      document: json['document']?.toString() ?? '',
      createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? ''),
      updatedAt: DateTime.tryParse(json['updatedAt']?.toString() ?? ''),
      expiresAt: _asText(json['expiresAt']),
      expiresInDays: _asIntOrNull(json['expiresInDays']),
      isExpired: json['isExpired'] == true,
      expiryText: _asText(json['expiryText']),
    );
  }

  bool get blocksNewRequest {
    final value = status.toUpperCase();
    return value == 'PENDING' || value == 'QUOTED';
  }

  String get cartRfqId => id.isNotEmpty ? id : rfqId;

  String? get expiryLabel {
    final text = expiryText?.trim() ?? '';
    if (text.isNotEmpty) return text;
    final days = expiresInDays;
    if (days == null) return null;
    if (isExpired) return 'Expired';
    if (days <= 0) return 'Expires today';
    if (days == 1) return 'Expires in 1 day';
    return 'Expires in $days days';
  }

  @override
  List<Object?> get props => [
    id,
    rfqId,
    address,
    products,
    status,
    notes,
    needBy,
    adminRemarks,
    adminQuotedAmount,
    quotedAmount,
    orderId,
    orderStatus,
    canDelete,
    document,
    createdAt,
    updatedAt,
    expiresAt,
    expiresInDays,
    isExpired,
    expiryText,
  ];

  double get adminQuoteTotal {
    if (adminQuotedAmount > 0) return adminQuotedAmount;
    final lineTotal = products.fold<double>(
      0,
      (sum, product) => sum + product.adminQuotedAmount,
    );
    return lineTotal;
  }
}

class RfqAddress extends Equatable {
  final String id;
  final String address;
  final String addressType;

  const RfqAddress({
    required this.id,
    required this.address,
    required this.addressType,
  });

  factory RfqAddress.fromJson(Map<String, dynamic> json) {
    return RfqAddress(
      id: json['_id']?.toString() ?? '',
      address: json['address']?.toString() ?? '',
      addressType: json['addressType']?.toString() ?? '',
    );
  }

  @override
  List<Object?> get props => [id, address, addressType];
}

class RfqHistoryProduct extends Equatable {
  final String id;
  final String name;
  final String unit;
  final String thumbnail;
  final int quantity;
  final double realPrice;
  final double sellingPrice;
  final double mrp;
  final double userQuotedAmount;
  final double adminQuotedAmount;
  final int? availableStock;

  const RfqHistoryProduct({
    required this.id,
    required this.name,
    required this.unit,
    this.thumbnail = '',
    required this.quantity,
    this.realPrice = 0,
    this.sellingPrice = 0,
    this.mrp = 0,
    this.userQuotedAmount = 0,
    this.adminQuotedAmount = 0,
    this.availableStock,
  });

  String? get availabilityLabel {
    final available = availableStock;
    if (available == null) return null;
    if (available <= 0) return 'Out of stock';
    final label = unit.trim();
    return label.isEmpty
        ? 'Available: $available'
        : 'Available: $available $label';
  }

  factory RfqHistoryProduct.fromJson(Map<String, dynamic> json) {
    final product = json['productId'] ?? json['product'];
    final productMap = product is Map
        ? Map<String, dynamic>.from(product)
        : <String, dynamic>{};
    final source = <String, dynamic>{...productMap, ...json};

    final real = _asDouble(source['realPrice']);
    final selling = _asDouble(source['sellingPrice']);
    final base = _asDouble(source['basePrice']);

    return RfqHistoryProduct(
      id: productMap['_id']?.toString() ??
          productMap['id']?.toString() ??
          (product is Map ? '' : product?.toString() ?? ''),
      name: source['name']?.toString() ??
          source['productName']?.toString() ??
          '',
      unit: source['unit']?.toString() ?? '',
      thumbnail: source['thumbnail']?.toString() ??
          source['image']?.toString() ??
          '',
      quantity: _asInt(json['quantity'] ?? source['quantity']),
      realPrice: real > 0 ? real : (selling > 0 ? selling : base),
      sellingPrice: selling,
      mrp: _asDouble(source['mrp']),
      userQuotedAmount: _asDouble(
        json['userQuotedAmount'] ?? source['userQuotedAmount'],
      ),
      adminQuotedAmount: _asDouble(
        json['adminQuotedAmount'] ?? source['adminQuotedAmount'],
      ),
      availableStock: _asIntOrNull(
        json['availableQuantity'] ??
            source['availableQuantity'] ??
            json['availableStock'] ??
            source['availableStock'] ??
            json['stockQuantity'] ??
            source['stockQuantity'],
      ),
    );
  }

  @override
  List<Object?> get props => [
    id,
    name,
    unit,
    thumbnail,
    quantity,
    realPrice,
    sellingPrice,
    mrp,
    userQuotedAmount,
    adminQuotedAmount,
    availableStock,
  ];
}

List<Map<String, dynamic>> _rfqList(Map<String, dynamic> json) {
  final data = json['data'];
  final raw = json['rfqs'] ??
      json['results'] ??
      (data is List ? data : (data is Map ? data['rfqs'] ?? data['results'] : null));

  if (raw is! List) return const [];

  return raw
      .whereType<Map>()
      .map((item) => Map<String, dynamic>.from(item))
      .toList();
}

int _asInt(dynamic value) {
  return _asIntOrNull(value) ?? 0;
}

int? _asIntOrNull(dynamic value) {
  if (value == null) return null;
  if (value is int) return value;
  if (value is num) return value.round();
  final parsed = int.tryParse(value.toString());
  return parsed;
}

String _idOf(dynamic value) {
  if (value is Map) {
    final id = value['_id'] ?? value['id'] ?? value['orderId'];
    return id?.toString().trim() ?? '';
  }
  final text = value?.toString().trim() ?? '';
  return text.toLowerCase() == 'null' ? '' : text;
}

String? _asText(dynamic value) {
  final text = value?.toString().trim() ?? '';
  return text.isEmpty ? null : text;
}

double _asDouble(dynamic value) {
  if (value is num) return value.toDouble();
  return double.tryParse(value?.toString() ?? '') ?? 0;
}

RfqHistory parseRfqDetail(Map<String, dynamic> json) {
  final candidates = <dynamic>[json['rfq'], json['data'], json];

  for (final candidate in candidates) {
    if (candidate is! Map) continue;
    final map = Map<String, dynamic>.from(candidate);
    final looksLikeRfq =
        map.containsKey('productIds') ||
        map.containsKey('rfqId') ||
        map.containsKey('status');
    if (looksLikeRfq) return RfqHistory.fromJson(map);
  }

  return RfqHistory.fromJson(json);
}

class RfqPagination extends Equatable {
  final int page;
  final int limit;
  final int total;
  final int totalPages;

  const RfqPagination({
    this.page = 1,
    this.limit = 10,
    this.total = 0,
    this.totalPages = 1,
  });

  factory RfqPagination.fromJson(Map<String, dynamic> json) {
    return RfqPagination(
      page: json['page'] ?? 1,
      limit: json['limit'] ?? 10,
      total: json['total'] ?? 0,
      totalPages: json['totalPages'] ?? 0,
    );
  }

  @override
  List<Object?> get props => [page, limit, total, totalPages];
}
