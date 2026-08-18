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
      message: json['message'] ?? '',
      data: ReturnHistoryDataModel.fromJson(json['data'] ?? {}),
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
          .map(
            (item) => ReturnHistoryModel.fromJson(item as Map<String, dynamic>),
          )
          .toList(),
      totalItems: json['totalItems'] ?? 0,
      totalPages: json['totalPages'] ?? 0,
      from: json['from']?.toString(),
      to: json['to']?.toString(),
    );
  }
}

class ReturnHistoryModel {
  final String id;

  final OrderDetailsModel orderId;

  final String userId;

  final String itemId;

  final VendorProductModel vendorProductId;

  final ProductDetailsModel productId;

  final int returnQuantity;

  final String reason;

  final String comments;

  final List<String> images;

  final String status;

  final String adminComments;

  final DateTime? createdAt;

  final DateTime? updatedAt;

  final int version;

  final String returnId;

  const ReturnHistoryModel({
    required this.id,
    required this.orderId,
    required this.userId,
    required this.itemId,
    required this.vendorProductId,
    required this.productId,
    required this.returnQuantity,
    required this.reason,
    required this.comments,
    required this.images,
    required this.status,
    required this.adminComments,
    required this.createdAt,
    required this.updatedAt,
    required this.version,
    required this.returnId,
  });

  factory ReturnHistoryModel.fromJson(Map<String, dynamic> json) {
    return ReturnHistoryModel(
      id: json['_id']?.toString() ?? '',

      orderId: OrderDetailsModel.fromJson(json['orderId'] ?? {}),

      userId: json['userId']?.toString() ?? '',

      itemId: json['itemId']?.toString() ?? '',

      vendorProductId: VendorProductModel.fromJson(
        json['vendorProductId'] ?? {},
      ),

      productId: ProductDetailsModel.fromJson(json['productId'] ?? {}),

      returnQuantity: json['returnQuantity'] ?? 0,

      reason: json['reason']?.toString() ?? '',

      comments: json['comments']?.toString() ?? '',

      images: (json['images'] as List<dynamic>? ?? [])
          .map((image) => image.toString())
          .toList(),

      status: json['status']?.toString() ?? '',

      adminComments: json['adminComments']?.toString() ?? '',

      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())
          : null,

      updatedAt: json['updatedAt'] != null
          ? DateTime.tryParse(json['updatedAt'].toString())
          : null,

      version: json['__v'] ?? 0,

      returnId: json['returnId']?.toString() ?? '',
    );
  }
}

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
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())
          : null,
    );
  }
}

class VendorProductModel {
  final String id;

  const VendorProductModel({required this.id});

  factory VendorProductModel.fromJson(Map<String, dynamic> json) {
    return VendorProductModel(id: json['_id']?.toString() ?? '');
  }
}

class ProductDetailsModel {
  final String id;
  final String name;
  final String thumbnail;

  const ProductDetailsModel({
    required this.id,
    required this.name,
    required this.thumbnail,
  });

  factory ProductDetailsModel.fromJson(Map<String, dynamic> json) {
    return ProductDetailsModel(
      id: json['_id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      thumbnail: json['thumbnail']?.toString() ?? '',
    );
  }
}
