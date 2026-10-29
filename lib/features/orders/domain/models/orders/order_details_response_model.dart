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
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: OrderDetailsModel.fromJson(
        json['data'] is Map<String, dynamic>
            ? json['data'] as Map<String, dynamic>
            : {},
      ),
    );
  }
}

class OrderDetailsModel {
  final String id;
  final String userId;
  final String orderId;

  final List<OrderItemModel> items;

  final AddressModel? address;
  final DeliveryAddressModel? deliveryAddress;

  final String siteId;
  final String siteName;

  final String? couponId;
  final String couponCode;
  final double couponDiscount;

  final bool isReferralApplied;
  final double referralDiscount;

  final bool isExpressOpted;
  final double expressCharge;

  final double subTotal;
  final double tax;
  final double deliveryCharge;

  final List<DeliveryBreakdownModel> deliveryBreakdown;

  final double discount;
  final double totalAmount;
  final double payableAmount;

  final String paymentMethod;
  final String paymentStatus;
  final String transactionId;

  final String razorpayOrderId;
  final String razorpayPaymentId;

  final String orderStatus;

  final String cancelReason;
  final DateTime? cancelledAt;
  final DateTime? deliveredAt;

  final String notes;

  final DateTime? preferredDeliveryDate;
  final bool isDelete;

  final DateTime? createdAt;
  final DateTime? updatedAt;

  const OrderDetailsModel({
    required this.id,
    required this.userId,
    required this.orderId,
    required this.items,
    this.address,
    this.deliveryAddress,
    required this.siteId,
    required this.siteName,
    this.couponId,
    required this.couponCode,
    required this.couponDiscount,
    required this.isReferralApplied,
    required this.referralDiscount,
    required this.isExpressOpted,
    required this.expressCharge,
    required this.subTotal,
    required this.tax,
    required this.deliveryCharge,
    required this.deliveryBreakdown,
    required this.discount,
    required this.totalAmount,
    required this.payableAmount,
    required this.paymentMethod,
    required this.paymentStatus,
    required this.transactionId,
    required this.razorpayOrderId,
    required this.razorpayPaymentId,
    required this.orderStatus,
    required this.cancelReason,
    this.cancelledAt,
    this.deliveredAt,
    required this.notes,
    this.preferredDeliveryDate,
    required this.isDelete,
    this.createdAt,
    this.updatedAt,
  });

  factory OrderDetailsModel.fromJson(Map<String, dynamic> json) {
    return OrderDetailsModel(
      id: json['_id']?.toString() ?? '',
      userId: json['userId']?.toString() ?? '',
      orderId: json['orderId']?.toString() ?? '',

      items: (json['items'] as List? ?? [])
          .whereType<Map<String, dynamic>>()
          .map(OrderItemModel.fromJson)
          .toList(),

      address: json['addressId'] is Map<String, dynamic>
          ? AddressModel.fromJson(json['addressId'] as Map<String, dynamic>)
          : null,

      deliveryAddress: json['deliveryAddress'] is Map<String, dynamic>
          ? DeliveryAddressModel.fromJson(
              json['deliveryAddress'] as Map<String, dynamic>,
            )
          : null,

      siteId: json['siteId']?.toString() ?? '',
      siteName: json['siteName']?.toString() ?? '',

      couponId: json['couponId']?.toString(),
      couponCode: json['couponCode']?.toString() ?? '',
      couponDiscount: _toDouble(json['couponDiscount']),

      isReferralApplied: json['isReferralApplied'] ?? false,
      referralDiscount: _toDouble(json['referralDiscount']),

      isExpressOpted: json['isExpressOpted'] ?? false,
      expressCharge: _toDouble(json['expressCharge']),

      subTotal: _toDouble(json['subTotal']),
      tax: _toDouble(json['tax']),
      deliveryCharge: _toDouble(json['deliveryCharge']),

      deliveryBreakdown: (json['deliveryBreakdown'] as List? ?? [])
          .whereType<Map<String, dynamic>>()
          .map(DeliveryBreakdownModel.fromJson)
          .toList(),

      discount: _toDouble(json['discount']),
      totalAmount: _toDouble(json['totalAmount']),
      payableAmount: _toDouble(json['payableAmount']),

      paymentMethod: json['paymentMethod']?.toString() ?? '',
      paymentStatus: json['paymentStatus']?.toString() ?? '',
      transactionId: json['transactionId']?.toString() ?? '',

      razorpayOrderId: json['razorpayOrderId']?.toString() ?? '',
      razorpayPaymentId: json['razorpayPaymentId']?.toString() ?? '',

      orderStatus: json['orderStatus']?.toString() ?? '',

      cancelReason: json['cancelReason']?.toString() ?? '',

      cancelledAt: _toDateTime(json['cancelledAt']),
      deliveredAt: _toDateTime(json['deliveredAt']),

      notes: json['notes']?.toString() ?? '',

      preferredDeliveryDate: _toDateTime(json['preferredDeliveryDate']),

      isDelete: json['isDelete'] ?? false,

      createdAt: _toDateTime(json['createdAt']),
      updatedAt: _toDateTime(json['updatedAt']),
    );
  }
}

class AddressModel {
  final String id;
  final String userId;
  final String siteId;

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

  final bool isDelete;
  final bool isSelect;

  final DateTime? createdAt;
  final DateTime? updatedAt;

  const AddressModel({
    required this.id,
    required this.userId,
    required this.siteId,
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
    required this.isDelete,
    required this.isSelect,
    this.createdAt,
    this.updatedAt,
  });

  factory AddressModel.fromJson(Map<String, dynamic> json) {
    return AddressModel(
      id: json['_id']?.toString() ?? '',
      userId: json['userId']?.toString() ?? '',
      siteId: json['siteId']?.toString() ?? '',

      fullName: json['fullName']?.toString() ?? '',
      mobileNo: json['mobileNo']?.toString() ?? '',

      address: json['address']?.toString() ?? '',
      landmark: json['landmark']?.toString() ?? '',
      city: json['city']?.toString() ?? '',
      state: json['state']?.toString() ?? '',

      pinCode: _toInt(json['pinCode']),

      latitude: _toNullableDouble(json['latitude']),
      longitude: _toNullableDouble(json['longitude']),

      addressType: json['addressType']?.toString() ?? '',

      isDelete: json['isDelete'] ?? false,
      isSelect: json['isSelect'] ?? false,

      createdAt: _toDateTime(json['createdAt']),
      updatedAt: _toDateTime(json['updatedAt']),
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

  const DeliveryAddressModel({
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
      fullName: json['fullName']?.toString() ?? '',
      mobileNo: json['mobileNo']?.toString() ?? '',

      address: json['address']?.toString() ?? '',
      landmark: json['landmark']?.toString() ?? '',
      city: json['city']?.toString() ?? '',
      state: json['state']?.toString() ?? '',

      pinCode: _toInt(json['pinCode']),

      latitude: _toNullableDouble(json['latitude']),
      longitude: _toNullableDouble(json['longitude']),

      addressType: json['addressType']?.toString() ?? '',
    );
  }
}

class OrderItemModel {
  final String id;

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

  final bool isReturn;

  /// Per-item status from the API, e.g. PLACED, CANCELLED, DELIVERED.
  final String itemStatus;

  const OrderItemModel({
    required this.id,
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
    required this.isReturn,
    this.itemStatus = '',
  });

  factory OrderItemModel.fromJson(Map<String, dynamic> json) {
    return OrderItemModel(
      id: json['_id']?.toString() ?? '',

      vendorProduct: json['vendorProductId'] is Map<String, dynamic>
          ? VendorProductModel.fromJson(
              json['vendorProductId'] as Map<String, dynamic>,
            )
          : null,

      product: json['productId'] is Map<String, dynamic>
          ? ProductModel.fromJson(json['productId'] as Map<String, dynamic>)
          : null,

      vendorId: json['vendorId']?.toString() ?? '',
      warehouseId: json['warehouseId']?.toString() ?? '',

      productName: json['productName']?.toString() ?? '',
      productImage: json['productImage']?.toString() ?? '',

      quantity: _toInt(json['quantity']),

      price: _toDouble(json['price']),
      priceType: json['priceType']?.toString() ?? '',

      gstPercentage: _toDouble(json['gstPercentage']),
      itemTax: _toDouble(json['itemTax']),
      itemSubTotal: _toDouble(json['itemSubTotal']),
      totalAmount: _toDouble(json['totalAmount']),

      isReturn: json['isReturn'] ?? false,

      itemStatus: json['itemStatus']?.toString() ?? '',
    );
  }
}

class VendorProductModel {
  final String id;

  final String vendorId;
  final String productId;
  final String warehouseId;

  final String? vendorSku;

  final int? minOrderQuantity;

  final String? warranty;
  final String? returnPolicy;

  final bool isCodAvailable;

  final int stockQuantity;

  final String status;

  final bool isDeleted;

  final double? mrp;
  final String? priceType;
  final double? sellingPrice;

  final DateTime? createdAt;
  final DateTime? updatedAt;

  const VendorProductModel({
    required this.id,
    required this.vendorId,
    required this.productId,
    required this.warehouseId,
    this.vendorSku,
    this.minOrderQuantity,
    this.warranty,
    this.returnPolicy,
    required this.isCodAvailable,
    required this.stockQuantity,
    required this.status,
    required this.isDeleted,
    this.mrp,
    this.priceType,
    this.sellingPrice,
    this.createdAt,
    this.updatedAt,
  });

  factory VendorProductModel.fromJson(Map<String, dynamic> json) {
    return VendorProductModel(
      id: json['_id']?.toString() ?? '',

      vendorId: json['vendorId']?.toString() ?? '',
      productId: json['productId']?.toString() ?? '',
      warehouseId: json['warehouseId']?.toString() ?? '',

      vendorSku: json['vendorSku']?.toString(),

      minOrderQuantity: json['minOrderQuantity'] != null
          ? _toInt(json['minOrderQuantity'])
          : null,

      warranty: json['warranty']?.toString(),
      returnPolicy: json['returnPolicy']?.toString(),

      isCodAvailable: json['isCodAvailable'] ?? false,

      stockQuantity: _toInt(json['stockQuantity']),

      status: json['status']?.toString() ?? '',

      isDeleted: json['isDeleted'] ?? false,

      mrp: _toNullableDouble(json['mrp']),
      priceType: json['priceType']?.toString(),
      sellingPrice: _toNullableDouble(json['sellingPrice']),

      createdAt: _toDateTime(json['createdAt']),
      updatedAt: _toDateTime(json['updatedAt']),
    );
  }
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
      id: json['_id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      thumbnail: json['thumbnail']?.toString() ?? '',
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
      warehouseId: json['warehouseId']?.toString() ?? '',
      warehouseName: json['warehouseName']?.toString() ?? '',

      distanceKm: _toDouble(json['distanceKm']),

      expressEligible: json['expressEligible'] ?? false,

      deliveryType: json['deliveryType']?.toString() ?? '',

      charge: _toDouble(json['charge']),
    );
  }
}

double _toDouble(dynamic value) {
  if (value == null) return 0;

  if (value is num) {
    return value.toDouble();
  }

  return double.tryParse(value.toString()) ?? 0;
}

double? _toNullableDouble(dynamic value) {
  if (value == null) return null;

  if (value is num) {
    return value.toDouble();
  }

  return double.tryParse(value.toString());
}

int _toInt(dynamic value) {
  if (value == null) return 0;

  if (value is num) {
    return value.toInt();
  }

  return int.tryParse(value.toString()) ?? 0;
}

DateTime? _toDateTime(dynamic value) {
  if (value == null) return null;

  final stringValue = value.toString();

  if (stringValue.isEmpty) return null;

  return DateTime.tryParse(stringValue);
}