class OrderDetailsResponseModel {
  final bool success;
  final String message;
  final OrderDetailsModel data;

  const OrderDetailsResponseModel({
    required this.success,
    required this.message,
    required this.data,
  });

  factory OrderDetailsResponseModel.fromJson(Map<String, dynamic> json) {
    return OrderDetailsResponseModel(
      success: json["success"] ?? false,
      message: json["message"] ?? "",
      data: OrderDetailsModel.fromJson(json["data"] ?? {}),
    );
  }
}

class OrderDetailsModel {
  final String id;
  final String orderId;
  final String userId;

  final AddressModel? address;
  final DeliveryAddressModel? deliveryAddress;

  final List<OrderItemModel> items;
  final List<DeliveryBreakdownModel> deliveryBreakdown;

  final String siteId;
  final String siteName;

  final String? couponId;
  final String couponCode;

  final double couponDiscount;
  final double referralDiscount;
  final bool isReferralApplied;

  final bool isExpressOpted;
  final double expressCharge;

  final double subTotal;
  final double tax;
  final double deliveryCharge;
  final double discount;
  final double totalAmount;
  final double payableAmount;

  final String paymentMethod;
  final String paymentStatus;
  final String transactionId;

  final String orderStatus;

  final String cancelReason;
  final DateTime? cancelledAt;
  final DateTime? deliveredAt;

  final String notes;

  final DateTime? preferredDeliveryDate;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const OrderDetailsModel({
    required this.id,
    required this.orderId,
    required this.userId,
    this.address,
    this.deliveryAddress,
    required this.items,
    required this.deliveryBreakdown,
    required this.siteId,
    required this.siteName,
    this.couponId,
    required this.couponCode,
    required this.couponDiscount,
    required this.referralDiscount,
    required this.isReferralApplied,
    required this.isExpressOpted,
    required this.expressCharge,
    required this.subTotal,
    required this.tax,
    required this.deliveryCharge,
    required this.discount,
    required this.totalAmount,
    required this.payableAmount,
    required this.paymentMethod,
    required this.paymentStatus,
    required this.transactionId,
    required this.orderStatus,
    required this.cancelReason,
    this.cancelledAt,
    this.deliveredAt,
    required this.notes,
    this.preferredDeliveryDate,
    this.createdAt,
    this.updatedAt,
  });

  factory OrderDetailsModel.fromJson(Map<String, dynamic> json) {
    return OrderDetailsModel(
      id: json["_id"] ?? "",
      orderId: json["orderId"] ?? "",
      userId: json["userId"] ?? "",

      address: json["addressId"] != null
          ? AddressModel.fromJson(json["addressId"])
          : null,

      deliveryAddress: json["deliveryAddress"] != null
          ? DeliveryAddressModel.fromJson(json["deliveryAddress"])
          : null,

      items: (json["items"] as List? ?? [])
          .map((e) => OrderItemModel.fromJson(e))
          .toList(),

      deliveryBreakdown: (json["deliveryBreakdown"] as List? ?? [])
          .map((e) => DeliveryBreakdownModel.fromJson(e))
          .toList(),

      siteId: json["siteId"] ?? "",
      siteName: json["siteName"] ?? "",

      couponId: json["couponId"],
      couponCode: json["couponCode"] ?? "",

      couponDiscount: (json["couponDiscount"] ?? 0).toDouble(),
      referralDiscount: (json["referralDiscount"] ?? 0).toDouble(),

      isReferralApplied: json["isReferralApplied"] ?? false,
      isExpressOpted: json["isExpressOpted"] ?? false,

      expressCharge: (json["expressCharge"] ?? 0).toDouble(),

      subTotal: (json["subTotal"] ?? 0).toDouble(),
      tax: (json["tax"] ?? 0).toDouble(),
      deliveryCharge: (json["deliveryCharge"] ?? 0).toDouble(),
      discount: (json["discount"] ?? 0).toDouble(),
      totalAmount: (json["totalAmount"] ?? 0).toDouble(),
      payableAmount: (json["payableAmount"] ?? 0).toDouble(),

      paymentMethod: json["paymentMethod"] ?? "",
      paymentStatus: json["paymentStatus"] ?? "",
      transactionId: json["transactionId"] ?? "",

      orderStatus: json["orderStatus"] ?? "",

      cancelReason: json["cancelReason"] ?? "",

      cancelledAt: json["cancelledAt"] != null
          ? DateTime.tryParse(json["cancelledAt"])
          : null,

      deliveredAt: json["deliveredAt"] != null
          ? DateTime.tryParse(json["deliveredAt"])
          : null,

      notes: json["notes"] ?? "",

      preferredDeliveryDate: json["preferredDeliveryDate"] != null
          ? DateTime.tryParse(json["preferredDeliveryDate"])
          : null,

      createdAt: json["createdAt"] != null
          ? DateTime.tryParse(json["createdAt"])
          : null,

      updatedAt: json["updatedAt"] != null
          ? DateTime.tryParse(json["updatedAt"])
          : null,
    );
  }
}

class AddressModel {
  final String id;
  final String mobileNo;
  final String address;
  final String landmark;
  final String city;
  final String state;
  final int pinCode;
  final String addressType;
  final double latitude;
  final double longitude;

  const AddressModel({
    required this.id,
    required this.mobileNo,
    required this.address,
    required this.landmark,
    required this.city,
    required this.state,
    required this.pinCode,
    required this.addressType,
    required this.latitude,
    required this.longitude,
  });

  factory AddressModel.fromJson(Map<String, dynamic> json) {
    return AddressModel(
      id: json["_id"] ?? "",
      mobileNo: json["mobileNo"] ?? "",
      address: json["address"] ?? "",
      landmark: json["landmark"] ?? "",
      city: json["city"] ?? "",
      state: json["state"] ?? "",
      pinCode: json["pinCode"] ?? 0,
      addressType: json["addressType"] ?? "",
      latitude: (json["latitude"] ?? 0).toDouble(),
      longitude: (json["longitude"] ?? 0).toDouble(),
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
  final double latitude;
  final double longitude;
  final String addressType;

  const DeliveryAddressModel({
    required this.fullName,
    required this.mobileNo,
    required this.address,
    required this.landmark,
    required this.city,
    required this.state,
    required this.pinCode,
    required this.latitude,
    required this.longitude,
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
      pinCode: json["pinCode"] ?? 0,
      latitude: (json["latitude"] ?? 0).toDouble(),
      longitude: (json["longitude"] ?? 0).toDouble(),
      addressType: json["addressType"] ?? "",
    );
  }
}

class OrderItemModel {
  final VendorProductModel? vendorProduct;
  final ProductModel? product;
  final String vendorId;
  final String warehouseId;
  final String productName;
  final String productImage;
  final int quantity;
  final double price;
  final String priceType;
  final double gstPercentage;
  final double itemTax;
  final double itemSubTotal;
  final double totalAmount;

  const OrderItemModel({
    this.vendorProduct,
    this.product,
    required this.vendorId,
    required this.warehouseId,
    required this.productName,
    required this.productImage,
    required this.quantity,
    required this.price,
    required this.priceType,
    required this.gstPercentage,
    required this.itemTax,
    required this.itemSubTotal,
    required this.totalAmount,
  });

  factory OrderItemModel.fromJson(Map<String, dynamic> json) {
    return OrderItemModel(
      vendorProduct: json["vendorProductId"] != null
          ? VendorProductModel.fromJson(json["vendorProductId"])
          : null,
      product: json["productId"] != null
          ? ProductModel.fromJson(json["productId"])
          : null,
      vendorId: json["vendorId"] ?? "",
      warehouseId: json["warehouseId"] ?? "",
      productName: json["productName"] ?? "",
      productImage: json["productImage"] ?? "",
      quantity: json["quantity"] ?? 0,
      price: (json["price"] ?? 0).toDouble(),
      priceType: json["priceType"] ?? "",
      gstPercentage: (json["gstPercentage"] ?? 0).toDouble(),
      itemTax: (json["itemTax"] ?? 0).toDouble(),
      itemSubTotal: (json["itemSubTotal"] ?? 0).toDouble(),
      totalAmount: (json["totalAmount"] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() => {};
}

class VendorProductModel {
  final String id;
  final int stockQuantity;
  final double price;

  const VendorProductModel({
    required this.id,
    required this.stockQuantity,
    required this.price,
  });

  factory VendorProductModel.fromJson(Map<String, dynamic> json) {
    return VendorProductModel(
      id: json["_id"] ?? "",
      stockQuantity: json["stockQuantity"] ?? 0,
      price: (json["price"] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() => {
    "_id": id,
    "stockQuantity": stockQuantity,
    "price": price,
  };
}

class ProductModel {
  final String id;
  final String name;
  final String thumbnail;

  const ProductModel({
    required this.id,
    required this.name,
    required this.thumbnail,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json["_id"] ?? "",
      name: json["name"] ?? "",
      thumbnail: json["thumbnail"] ?? "",
    );
  }

  Map<String, dynamic> toJson() => {
    "_id": id,
    "name": name,
    "thumbnail": thumbnail,
  };
}

class DeliveryBreakdownModel {
  final String warehouseId;
  final String warehouseName;
  final double distanceKm;
  final bool expressEligible;
  final String deliveryType;
  final double charge;

  const DeliveryBreakdownModel({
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

  Map<String, dynamic> toJson() => {
    "warehouseId": warehouseId,
    "warehouseName": warehouseName,
    "distanceKm": distanceKm,
    "expressEligible": expressEligible,
    "deliveryType": deliveryType,
    "charge": charge,
  };
}
