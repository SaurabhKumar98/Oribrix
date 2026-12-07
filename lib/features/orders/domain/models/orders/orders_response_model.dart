const Map<String, String> _orderStatusLabels = {
  'PAYMENT_PENDING': 'PAYMENT PENDING',
  'PLACED': 'PLACED',
  'CONFIRMED': 'CONFIRMED',
  'ACCEPTED': 'ACCEPTED',
  'PICKING': 'PICKING',
  'PACKED': 'PACKED',
  'SHIPPED': 'SHIPPED',
  'OUT_FOR_DELIVERY': 'OUT FOR DELIVERY',
  'DELIVERED': 'DELIVERED',
  'CANCELLED': 'CANCELLED',
  'RETURNED': 'RETURNED',
  'RETURN_REQUESTED': 'RETURN REQUESTED',
  'RETURN_APPROVED': 'RETURN APPROVED',
  'RETURN_REJECTED': 'RETURN REJECTED',
  'PICKUP_SCHEDULED': 'PICKUP SCHEDULED',
  'PICKED_UP': 'PICKED UP',
  'RETURN_RECEIVED': 'RETURN RECEIVED',
  'RETURN_ESCALATED': 'RETURN ESCALATED',
  'RETURN_RESOLVED': 'RETURN RESOLVED',
};

String orderStatusLabel(String orderStatus, {String fallback = ''}) {
  final key = orderStatus.trim().toUpperCase();
  if (key.isEmpty) return fallback;

  final mapped = _orderStatusLabels[key];
  if (mapped != null) return mapped;

  return key.split('_').where((w) => w.isNotEmpty).join(' ');
}

class OrdersResponseModel {
  final bool success;
  final String message;
  final OrdersDataModel data;

  OrdersResponseModel({
    required this.success,
    required this.message,
    required this.data,
  });

  factory OrdersResponseModel.fromJson(Map<String, dynamic> json) {
    return OrdersResponseModel(
      success: json["success"] ?? false,
      message: json["message"] ?? "",
      data: OrdersDataModel.fromJson(json["data"] ?? {}),
    );
  }
}

class OrdersDataModel {
  final List<OrderModel> orders;
  final PaginationModel pagination;

  OrdersDataModel({required this.orders, required this.pagination});

  factory OrdersDataModel.fromJson(Map<String, dynamic> json) {
    return OrdersDataModel(
      orders: (json["orders"] as List? ?? [])
          .map((e) => OrderModel.fromJson(e))
          .toList(),
      pagination: PaginationModel.fromJson(json["pagination"] ?? {}),
    );
  }
}

class PaginationModel {
  final int page;
  final int limit;
  final int totalItems;
  final int totalPages;

  PaginationModel({
    required this.page,
    required this.limit,
    required this.totalItems,
    required this.totalPages,
  });

  bool get hasMore => page < totalPages;

  factory PaginationModel.fromJson(Map<String, dynamic> json) {
    return PaginationModel(
      page: (json["page"] as num?)?.toInt() ?? 1,
      limit: (json["limit"] as num?)?.toInt() ?? 10,
      totalItems: (json["totalItems"] as num?)?.toInt() ?? 0,
      totalPages: (json["totalPages"] as num?)?.toInt() ?? 0,
    );
  }
}

class OrderModel {
  final String id;
  final String userId;
  final String orderId;

  final String addressId;
  final String siteId;
  final String siteName;

  final String orderStatus;
  final String displayStatus;
  final String apiDisplayStatus;

  final DateTime? createdAt;
  final DateTime? updatedAt;
  final DateTime? preferredDeliveryDate;
  final DateTime? cancelledAt;
  final DateTime? deliveredAt;

  final String paymentMethod;
  final String paymentStatus;
  final String transactionId;

  final double subTotal;
  final double tax;
  final double deliveryCharge;
  final double discount;
  final double totalAmount;
  final double payableAmount;

  final String couponCode;
  final String? couponId;
  final double couponDiscount;

  final bool isReferralApplied;
  final double referralDiscount;

  final bool isExpressOpted;
  final double expressCharge;

  final String cancelReason;
  final String notes;

  final List<OrderItemModel> items;
  final List<DeliveryBreakdownModel> deliveryBreakdown;

  final DeliveryAddressModel? deliveryAddress;

  OrderModel({
    required this.id,
    required this.userId,
    required this.orderId,
    required this.addressId,
    required this.siteId,
    required this.siteName,
    required this.orderStatus,
    required this.displayStatus,
    this.apiDisplayStatus = '',
    required this.createdAt,
    required this.updatedAt,
    required this.preferredDeliveryDate,
    required this.cancelledAt,
    required this.deliveredAt,
    required this.paymentMethod,
    required this.paymentStatus,
    required this.transactionId,
    required this.subTotal,
    required this.tax,
    required this.deliveryCharge,
    required this.discount,
    required this.totalAmount,
    required this.payableAmount,
    required this.couponCode,
    required this.couponId,
    required this.couponDiscount,
    required this.isReferralApplied,
    required this.referralDiscount,
    required this.isExpressOpted,
    required this.expressCharge,
    required this.cancelReason,
    required this.notes,
    required this.items,
    required this.deliveryBreakdown,
    this.deliveryAddress,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    final String orderStatus = (json["orderStatus"] ?? "").toString();
    final String apiDisplayStatus = (json["displayStatus"] ?? "").toString();

    return OrderModel(
      id: json["_id"] ?? "",
      userId: json["userId"] ?? "",
      orderId: json["orderId"] ?? "",

      addressId: json["addressId"] ?? "",
      siteId: json["siteId"] ?? "",
      siteName: json["siteName"] ?? "",

      orderStatus: orderStatus,
      displayStatus: apiDisplayStatus.trim().isNotEmpty
          ? apiDisplayStatus.trim()
          : orderStatusLabel(orderStatus),
      apiDisplayStatus: apiDisplayStatus,

      createdAt: DateTime.tryParse(json["createdAt"] ?? ""),
      updatedAt: DateTime.tryParse(json["updatedAt"] ?? ""),
      preferredDeliveryDate: DateTime.tryParse(
        json["preferredDeliveryDate"] ?? "",
      ),
      cancelledAt: DateTime.tryParse(json["cancelledAt"] ?? ""),
      deliveredAt: DateTime.tryParse(json["deliveredAt"] ?? ""),

      paymentMethod: json["paymentMethod"] ?? "",
      paymentStatus: json["paymentStatus"] ?? "",
      transactionId: json["transactionId"] ?? "",

      subTotal: (json["subTotal"] ?? 0).toDouble(),
      tax: (json["tax"] ?? 0).toDouble(),
      deliveryCharge: (json["deliveryCharge"] ?? 0).toDouble(),
      discount: (json["discount"] ?? 0).toDouble(),
      totalAmount: (json["totalAmount"] ?? 0).toDouble(),
      payableAmount: (json["payableAmount"] ?? 0).toDouble(),

      couponId: json["couponId"]?.toString(),
      couponCode: json["couponCode"] ?? "",
      couponDiscount: (json["couponDiscount"] ?? 0).toDouble(),

      isReferralApplied: json["isReferralApplied"] ?? false,
      referralDiscount: (json["referralDiscount"] ?? 0).toDouble(),

      isExpressOpted: json["isExpressOpted"] ?? false,
      expressCharge: (json["expressCharge"] ?? 0).toDouble(),

      cancelReason: json["cancelReason"] ?? "",
      notes: json["notes"] ?? "",

      items: (json["items"] as List? ?? [])
          .map((e) => OrderItemModel.fromJson(e))
          .toList(),

      deliveryBreakdown: (json["deliveryBreakdown"] as List? ?? [])
          .map((e) => DeliveryBreakdownModel.fromJson(e))
          .toList(),

      deliveryAddress: json["deliveryAddress"] != null
          ? DeliveryAddressModel.fromJson(json["deliveryAddress"])
          : null,
    );
  }
}

class OrderItemModel {
  final String id;
  final String vendorProductId;
  final String vendorId;
  final String warehouseId;

  final ProductModel? product;

  final String productName;
  final String productImage;
  final String priceType;
  final String itemStatus;

  final int quantity;

  final double price;
  final double gstPercentage;
  final double itemTax;
  final double itemSubTotal;
  final double totalAmount;
  final double refundAmount;

  OrderItemModel({
    this.id = '',
    required this.vendorProductId,
    required this.vendorId,
    required this.warehouseId,
    this.product,
    required this.productName,
    required this.productImage,
    required this.priceType,
    this.itemStatus = '',
    required this.quantity,
    required this.price,
    required this.gstPercentage,
    required this.itemTax,
    required this.itemSubTotal,
    required this.totalAmount,
    this.refundAmount = 0,
  });

  factory OrderItemModel.fromJson(Map<String, dynamic> json) {
    return OrderItemModel(
      id: (json["_id"] ?? "").toString(),
      vendorProductId: json["vendorProductId"] ?? "",
      vendorId: json["vendorId"] ?? "",
      warehouseId: json["warehouseId"] ?? "",

      product: json["productId"] is Map<String, dynamic>
          ? ProductModel.fromJson(json["productId"])
          : null,

      productName: json["productName"] ?? "",
      productImage: json["productImage"] ?? "",
      priceType: json["priceType"] ?? "",
      itemStatus: (json["itemStatus"] ?? json["status"] ?? json["currentStatus"] ?? "")
          .toString(),

      quantity: (json["quantity"] as num?)?.toInt() ?? 0,

      price: (json["price"] ?? 0).toDouble(),
      gstPercentage: (json["gstPercentage"] ?? 0).toDouble(),
      itemTax: (json["itemTax"] ?? 0).toDouble(),
      itemSubTotal: (json["itemSubTotal"] ?? 0).toDouble(),
      totalAmount: (json["totalAmount"] ?? 0).toDouble(),
      refundAmount: (json["refundAmount"] ?? 0).toDouble(),
    );
  }
}

class ProductModel {
  final String id;
  final String name;
  final String thumbnail;

  ProductModel({required this.id, required this.name, required this.thumbnail});

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json["_id"] ?? "",
      name: json["name"] ?? "",
      thumbnail: json["thumbnail"] ?? "",
    );
  }
}

class DeliveryBreakdownModel {
  final String warehouseId;
  final String warehouseName;
  final double distanceKm;
  final bool expressEligible;
  final String deliveryType;
  final double charge;

  DeliveryBreakdownModel({
    required this.warehouseId,
    required this.warehouseName,
    required this.distanceKm,
    required this.expressEligible,
    required this.deliveryType,
    required this.charge,
  });

  factory DeliveryBreakdownModel.fromJson(Map<String, dynamic> json) {
    return DeliveryBreakdownModel(
      warehouseId: json["warehouseId"] ?? "",
      warehouseName: json["warehouseName"] ?? "",
      distanceKm: (json["distanceKm"] ?? 0).toDouble(),
      expressEligible: json["expressEligible"] ?? false,
      deliveryType: json["deliveryType"] ?? "",
      charge: (json["charge"] ?? 0).toDouble(),
    );
  }
}

class DeliveryAddressModel {
  final String fullName;
  final String mobileNo;
  final String address;
  final String landmark;
  final String city;
  final String state;
  final int pinCode;
  final double? latitude;
  final double? longitude;
  final String addressType;

  DeliveryAddressModel({
    required this.fullName,
    required this.mobileNo,
    required this.address,
    required this.landmark,
    required this.city,
    required this.state,
    required this.pinCode,
    this.latitude,
    this.longitude,
    required this.addressType,
  });

  factory DeliveryAddressModel.fromJson(Map<String, dynamic> json) {
    return DeliveryAddressModel(
      fullName: json["fullName"] ?? "",
      mobileNo: json["mobileNo"] ?? "",
      address: json["address"] ?? "",
      landmark: json["landmark"] ?? "",
      city: json["city"] ?? "",
      state: json["state"] ?? "",
      pinCode: (json["pinCode"] as num?)?.toInt() ?? 0,
      latitude: (json["latitude"] as num?)?.toDouble(),
      longitude: (json["longitude"] as num?)?.toDouble(),
      addressType: json["addressType"] ?? "",
    );
  }
}