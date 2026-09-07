class DeliveredOrderResponseModel {
  final bool success;
  final String message;
  final DeliveredOrderData? data;

  const DeliveredOrderResponseModel({
    required this.success,
    required this.message,
    this.data,
  });

  factory DeliveredOrderResponseModel.fromJson(Map<String, dynamic> json) {
    return DeliveredOrderResponseModel(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: json['data'] == null
          ? null
          : DeliveredOrderData.fromJson(json['data']),
    );
  }
}

class DeliveredOrderData {
  final String orderId;
  final String orderDisplayId;
  final String deliveredDate;
  final String deliveredTime;
  final List<DeliveredOrderItemData> items;
  final String invoiceLink;

  const DeliveredOrderData({
    required this.orderId,
    required this.orderDisplayId,
    required this.deliveredDate,
    required this.deliveredTime,
    required this.items,
    required this.invoiceLink,
  });

  factory DeliveredOrderData.fromJson(Map<String, dynamic> json) {
    return DeliveredOrderData(
      orderId: json['orderId'] ?? '',
      orderDisplayId: json['orderDisplayId'] ?? '',
      deliveredDate: json['deliveredDate'] ?? '',
      deliveredTime: json['deliveredTime'] ?? '',
      items: (json['items'] as List<dynamic>? ?? [])
          .map(
            (e) => DeliveredOrderItemData.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
      invoiceLink: json['invoiceLink'] ?? '',
    );
  }
}

class DeliveredOrderItemData {
  final String vendorProductId;
  final String productName;
  final String image;
  final int rating;
  final String comment;

  const DeliveredOrderItemData({
    required this.vendorProductId,
    required this.productName,
    required this.image,
    required this.rating,
    required this.comment,
  });

  factory DeliveredOrderItemData.fromJson(Map<String, dynamic> json) {
    return DeliveredOrderItemData(
      vendorProductId: json['vendorProductId'] ?? '',
      productName: json['productName'] ?? '',
      image: json['image'] ?? '',
      rating: (json['rating'] as num?)?.toInt() ?? 0,
      comment: json['comment'] ?? '',
    );
  }
}
