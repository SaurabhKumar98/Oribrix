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
      rfqs: (json['rfqs'] as List<dynamic>? ?? [])
          .map((e) => RfqHistory.fromJson(e as Map<String, dynamic>))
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
  final int quotedAmount;
  final String orderId;
  final String document;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const RfqHistory({
    required this.id,
    required this.rfqId,
    this.address,
    required this.products,
    required this.status,
    required this.notes,
    this.quotedAmount = 0,
    this.orderId = '',
    this.needBy,
    this.adminRemarks = '',
    this.document = '',
    this.createdAt,
    this.updatedAt,
  });

  factory RfqHistory.fromJson(Map<String, dynamic> json) {
    return RfqHistory(
      id: json['_id']?.toString() ?? '',
      rfqId: json['rfqId']?.toString() ?? '',
      address: json['addressId'] != null
          ? RfqAddress.fromJson(json['addressId'] as Map<String, dynamic>)
          : null,
      products: (json['productIds'] as List<dynamic>? ?? [])
          .map((e) => RfqHistoryProduct.fromJson(e as Map<String, dynamic>))
          .toList(),
      status: json['status']?.toString() ?? '',
      notes: json['notes']?.toString() ?? '',
      needBy: DateTime.tryParse(json['needBy']?.toString() ?? ''),
      adminRemarks: json['adminRemarks']?.toString() ?? '',
      quotedAmount: json['quotedAmount'] ?? 0,
      orderId: json['orderId'] ?? null,
      document: json['document']?.toString() ?? '',
      createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? ''),
      updatedAt: DateTime.tryParse(json['updatedAt']?.toString() ?? ''),
    );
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
    quotedAmount,
    orderId,
    document,
    createdAt,
    updatedAt,
  ];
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
  final int quantity;

  const RfqHistoryProduct({
    required this.id,
    required this.name,
    required this.unit,
    required this.quantity,
  });

  factory RfqHistoryProduct.fromJson(Map<String, dynamic> json) {
    return RfqHistoryProduct(
      id: json['_id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      unit: json['unit']?.toString() ?? '',
      quantity: json['quantity'] ?? 0,
    );
  }

  @override
  List<Object?> get props => [id, name, unit, quantity];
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
