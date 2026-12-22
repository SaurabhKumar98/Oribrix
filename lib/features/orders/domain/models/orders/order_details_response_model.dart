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
  final double marketplaceFee;
  final double gstOnMarketplaceFee;
  final double totalAmount;
  final double payableAmount;

  final bool isRfqOrder;

  final OrderBillDetailsModel? billDetails;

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
    required this.marketplaceFee,
    required this.gstOnMarketplaceFee,
    required this.totalAmount,
    required this.payableAmount,
    this.isRfqOrder = false,
    this.billDetails,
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
          .whereType<Map>()
          .map((e) => OrderItemModel.fromJson(Map<String, dynamic>.from(e)))
          .toList(),

      address: json['addressId'] is Map
          ? AddressModel.fromJson(
              Map<String, dynamic>.from(json['addressId'] as Map),
            )
          : null,

      deliveryAddress: json['deliveryAddress'] is Map
          ? DeliveryAddressModel.fromJson(
              Map<String, dynamic>.from(json['deliveryAddress'] as Map),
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
      deliveryCharge: _toDouble(
        json['deliveryCharge'] ?? json['deliveryCharges'],
      ),

      deliveryBreakdown: (json['deliveryBreakdown'] as List? ?? [])
          .whereType<Map>()
          .map(
            (e) => DeliveryBreakdownModel.fromJson(
              Map<String, dynamic>.from(e),
            ),
          )
          .toList(),

      discount: _moneyAmount(json['discount']),
      marketplaceFee: _moneyAmount(json['marketplaceFee']),
      gstOnMarketplaceFee: _moneyAmount(json['gstOnMarketplaceFee']),
      totalAmount: _toDouble(json['totalAmount']),
      payableAmount: _toDouble(json['payableAmount']),

      isRfqOrder: json['isRfqOrder'] == true,

      billDetails: json['billDetails'] is Map
          ? OrderBillDetailsModel.fromJson(
              Map<String, dynamic>.from(json['billDetails'] as Map),
            )
          : null,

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
  final double refundAmount;

  final bool isReturn;

  /// Per-item status from the API, e.g. PLACED, CANCELLED, DELIVERED.
  final String itemStatus;

  final bool isRfqItem;
  final String rfqNumber;
  final String productPriceLabel;
  final double? sellingPrice;
  final double? baseTotal;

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
    this.refundAmount = 0,
    required this.isReturn,
    this.itemStatus = '',
    this.isRfqItem = false,
    this.rfqNumber = '',
    this.productPriceLabel = '',
    this.sellingPrice,
    this.baseTotal,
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
      refundAmount: _toDouble(json['refundAmount']),

      isReturn: json['isReturn'] ?? false,

      itemStatus:
          (json['itemStatus'] ?? json['status'] ?? json['currentStatus'])
              ?.toString() ??
          '',

      isRfqItem: json['isRfqItem'] == true,
      rfqNumber: json['rfqNumber']?.toString() ?? '',
      productPriceLabel: json['productPriceLabel']?.toString() ?? '',
      sellingPrice: json.containsKey('sellingPrice')
          ? _toNullableDouble(json['sellingPrice'])
          : null,
      baseTotal: json.containsKey('baseTotal')
          ? _toNullableDouble(json['baseTotal'])
          : null,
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

class OrderBillDetailsModel {
  final double itemsTotal;
  final double productPrice;
  final String productPriceLabel;
  final double deliveryCharges;
  final OrderBillMoneyModel? deliveryCharge;
  final OrderBillMoneyModel? marketplaceFee;
  final OrderBillMoneyModel? gstOnMarketplaceFee;
  final OrderBillMoneyModel? discount;
  final List<OrderBillBreakdownItemModel> breakdown;
  final double? totalPayable;

  const OrderBillDetailsModel({
    required this.itemsTotal,
    required this.productPrice,
    required this.productPriceLabel,
    required this.deliveryCharges,
    this.deliveryCharge,
    this.marketplaceFee,
    this.gstOnMarketplaceFee,
    this.discount,
    required this.breakdown,
    this.totalPayable,
  });

  factory OrderBillDetailsModel.fromJson(Map<String, dynamic> json) {
    return OrderBillDetailsModel(
      itemsTotal: _toDouble(json['itemsTotal']),
      productPrice: _toDouble(json['productPrice'] ?? json['basePrice']),
      productPriceLabel: json['productPriceLabel']?.toString() ?? 'Product price',
      deliveryCharges: _toDouble(
        json['deliveryCharges'] ??
            (json['deliveryCharge'] is Map
                ? json['deliveryCharge']['amount']
                : json['deliveryCharge']),
      ),
      deliveryCharge: json['deliveryCharge'] is Map
          ? OrderBillMoneyModel.fromJson(
              Map<String, dynamic>.from(json['deliveryCharge'] as Map),
            )
          : null,
      marketplaceFee: json['marketplaceFee'] is Map
          ? OrderBillMoneyModel.fromJson(
              Map<String, dynamic>.from(json['marketplaceFee'] as Map),
            )
          : null,
      gstOnMarketplaceFee: json['gstOnMarketplaceFee'] is Map
          ? OrderBillMoneyModel.fromJson(
              Map<String, dynamic>.from(json['gstOnMarketplaceFee'] as Map),
            )
          : null,
      discount: json['discount'] is Map
          ? OrderBillMoneyModel.fromJson(
              Map<String, dynamic>.from(json['discount'] as Map),
            )
          : json['discount'] != null
          ? OrderBillMoneyModel(
              label: 'Discount',
              amount: _toDouble(json['discount']),
            )
          : null,
      breakdown: (json['breakdown'] as List? ?? [])
          .whereType<Map>()
          .map(
            (e) => OrderBillBreakdownItemModel.fromJson(
              Map<String, dynamic>.from(e),
            ),
          )
          .toList(),
      totalPayable: json.containsKey('totalPayable')
          ? _toDouble(json['totalPayable'])
          : null,
    );
  }
}

class OrderBillMoneyModel {
  final String label;
  final double amount;
  final double? percentage;
  final String? display;

  const OrderBillMoneyModel({
    required this.label,
    required this.amount,
    this.percentage,
    this.display,
  });

  factory OrderBillMoneyModel.fromJson(Map<String, dynamic> json) {
    return OrderBillMoneyModel(
      label: json['label']?.toString() ?? '',
      amount: _toDouble(json['amount'] ?? json['value']),
      percentage: _toNullableDouble(json['percentage']),
      display: json['display']?.toString(),
    );
  }
}

class OrderBillBreakdownItemModel {
  final String label;
  final String key;
  final double value;
  final String formattedValue;
  final double? percentage;
  final bool isFree;
  final bool isTotal;

  const OrderBillBreakdownItemModel({
    required this.label,
    required this.key,
    required this.value,
    required this.formattedValue,
    this.percentage,
    required this.isFree,
    required this.isTotal,
  });

  factory OrderBillBreakdownItemModel.fromJson(Map<String, dynamic> json) {
    return OrderBillBreakdownItemModel(
      label: json['label']?.toString() ?? '',
      key: json['key']?.toString() ?? '',
      value: _toDouble(json['value']),
      formattedValue: json['formattedValue']?.toString() ?? '',
      percentage: _toNullableDouble(json['percentage']),
      isFree: json['isFree'] == true,
      isTotal: json['isTotal'] == true,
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

/// Accepts a plain number or `{ amount|value: number }` money object.
double _moneyAmount(dynamic value) {
  if (value == null) return 0;
  if (value is num) return value.toDouble();
  if (value is Map) {
    final map = Map<String, dynamic>.from(value);
    return _toDouble(map['amount'] ?? map['value'] ?? map['discount']);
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