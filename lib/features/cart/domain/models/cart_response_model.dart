class CartResponseModel {
  final bool success;
  final String message;
  final CartDataModel? data;

  const CartResponseModel({
    required this.success,
    required this.message,
    this.data,
  });

  factory CartResponseModel.fromJson(Map<String, dynamic> json) {
    return CartResponseModel(
      success: json['success'] ?? false,
      message: json['message']?.toString() ?? '',
      data: json['data'] != null ? CartDataModel.fromJson(json['data']) : null,
    );
  }

  CartResponseModel copyWith({
    bool? success,
    String? message,
    CartDataModel? data,
  }) {
    return CartResponseModel(
      success: success ?? this.success,
      message: message ?? this.message,
      data: data ?? this.data,
    );
  }
}

class CartDataModel {
  final String cartId;
  final String userId;
  final List<CartItemModel> items;

  final double cartSubTotal;
  final double cartTaxTotal;
  final double cartTotal;
  final double deliveryCharges;
  final bool isCodAvailable;

  final List<CartAddressModel> addresses;

  final DeliveryDetailsModel? deliveryDetails;

  final bool isExpressOpted;
  final bool isReferralApplied;
  final String gstNumber;
  final bool gstSelected;

  final List<ApplicableOfferModel> applicableOffers;

  final double cartDiscount;
  final String? appliedCouponId;

  const CartDataModel({
    required this.cartId,
    required this.userId,
    required this.items,
    required this.cartSubTotal,
    required this.cartTaxTotal,
    required this.cartTotal,
    required this.deliveryCharges,
    required this.isCodAvailable,
    required this.addresses,
    this.deliveryDetails,
    required this.isExpressOpted,
    required this.isReferralApplied,
    required this.gstNumber,
    required this.gstSelected,
    required this.applicableOffers,
    required this.cartDiscount,
    this.appliedCouponId,
  });

  factory CartDataModel.fromJson(Map<String, dynamic> json) {
    return CartDataModel(
      cartId: json['cartId']?.toString() ?? '',
      userId: json['userId']?.toString() ?? '',
      items: (json['items'] as List? ?? [])
          .map((e) => CartItemModel.fromJson(e))
          .toList(),
      cartSubTotal: (json['cartSubTotal'] ?? 0).toDouble(),
      cartTaxTotal: (json['cartTaxTotal'] ?? 0).toDouble(),
      cartTotal: (json['cartTotal'] ?? 0).toDouble(),
      deliveryCharges: (json['deliveryCharges'] ?? 0).toDouble(),
      isCodAvailable: json['isCodAvailable'] ?? false,
      addresses: (json['addresses'] as List? ?? [])
          .map((e) => CartAddressModel.fromJson(e))
          .toList(),
      deliveryDetails: json['deliveryDetails'] != null
          ? DeliveryDetailsModel.fromJson(json['deliveryDetails'])
          : null,
      isExpressOpted: json['isExpressOpted'] ?? false,
      isReferralApplied: json['isReferralApplied'] ?? false,
      gstNumber: json['gstNumber']?.toString() ?? '',
      gstSelected: json['gstSelected'] ?? false,
      applicableOffers: (json['applicableOffers'] as List? ?? [])
          .map((e) => ApplicableOfferModel.fromJson(e))
          .toList(),
      cartDiscount: (json['cartDiscount'] ?? 0).toDouble(),
      appliedCouponId: json['appliedCouponId']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'cartId': cartId,
      'userId': userId,
      'items': items.map((e) => e.toJson()).toList(),
      'cartSubTotal': cartSubTotal,
      'cartTaxTotal': cartTaxTotal,
      'cartTotal': cartTotal,
      'deliveryCharges': deliveryCharges,
      'isCodAvailable': isCodAvailable,
      'addresses': addresses.map((e) => e.toJson()).toList(),
      'deliveryDetails': deliveryDetails?.toJson(),
      'isExpressOpted': isExpressOpted,
      'isReferralApplied': isReferralApplied,
      'gstNumber': gstNumber,
      'gstSelected': gstSelected,
      'applicableOffers': applicableOffers.map((e) => e.toJson()).toList(),
      'cartDiscount': cartDiscount,
      'appliedCouponId': appliedCouponId,
    };
  }

  CartDataModel copyWith({
    String? cartId,
    String? userId,
    List<CartItemModel>? items,
    double? cartSubTotal,
    double? cartTaxTotal,
    double? cartTotal,
    double? deliveryCharges,
    bool? isCodAvailable,
    List<CartAddressModel>? addresses,
    DeliveryDetailsModel? deliveryDetails,
    bool? isExpressOpted,
    bool? isReferralApplied,
    String? gstNumber,
    bool? gstSelected,
    List<ApplicableOfferModel>? applicableOffers,
    double? cartDiscount,
    String? appliedCouponId,
  }) {
    return CartDataModel(
      cartId: cartId ?? this.cartId,
      userId: userId ?? this.userId,
      items: items ?? this.items,
      cartSubTotal: cartSubTotal ?? this.cartSubTotal,
      cartTaxTotal: cartTaxTotal ?? this.cartTaxTotal,
      cartTotal: cartTotal ?? this.cartTotal,
      deliveryCharges: deliveryCharges ?? this.deliveryCharges,
      isCodAvailable: isCodAvailable ?? this.isCodAvailable,
      addresses: addresses ?? this.addresses,
      deliveryDetails: deliveryDetails ?? this.deliveryDetails,
      isExpressOpted: isExpressOpted ?? this.isExpressOpted,
      isReferralApplied: isReferralApplied ?? this.isReferralApplied,
      gstNumber: gstNumber ?? this.gstNumber,
      gstSelected: gstSelected ?? this.gstSelected,
      applicableOffers: applicableOffers ?? this.applicableOffers,
      cartDiscount: cartDiscount ?? this.cartDiscount,
      appliedCouponId: appliedCouponId ?? this.appliedCouponId,
    );
  }
}

class CartItemModel {
  final String cartItemId;
  final String productId;
  final String productName;
  final String image;

  final int quantity;

  final double price;

  final String priceType;
  final int gstPercentage;

  final double itemTax;
  final double itemSubTotal;
  final double totalAmount;

  final String vendorId;
  final int stockQuantity;
  final int minOrderQuantity;
  final bool isCodAvailable;
  final bool isAvailable;
  final String errorMessage;
  final bool isExpressEligible;

  const CartItemModel({
    required this.cartItemId,
    required this.productId,
    required this.productName,
    required this.image,
    required this.quantity,
    required this.price,
    required this.priceType,
    required this.gstPercentage,
    required this.itemTax,
    required this.itemSubTotal,
    required this.totalAmount,
    required this.vendorId,
    required this.stockQuantity,
    required this.minOrderQuantity,
    required this.isCodAvailable,
    required this.isAvailable,
    required this.errorMessage,
    required this.isExpressEligible,
  });

  factory CartItemModel.fromJson(Map<String, dynamic> json) {
    return CartItemModel(
      cartItemId: json['cartItemId']?.toString() ?? '',
      productId: json['productId']?.toString() ?? '',
      productName: json['productName']?.toString() ?? '',
      image: json['image']?.toString() ?? '',
      quantity: json['quantity'] ?? 0,
      price: (json['price'] ?? 0).toDouble(),
      priceType: json['priceType']?.toString() ?? '',
      gstPercentage: json['gstPercentage'] ?? 0,
      itemTax: (json['itemTax'] ?? 0).toDouble(),
      itemSubTotal: (json['itemSubTotal'] ?? 0).toDouble(),
      totalAmount: (json['totalAmount'] ?? 0).toDouble(),
      vendorId: json['vendorId']?.toString() ?? '',
      stockQuantity: json['stockQuantity'] ?? 0,
      minOrderQuantity: json['minOrderQuantity'] ?? 0,
      isCodAvailable: json['isCodAvailable'] ?? false,
      isAvailable: json['isAvailable'] ?? false,
      isExpressEligible: json['isExpressEligible'] ?? false,
      errorMessage: json['errorMessage']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    'cartItemId': cartItemId,
    'productId': productId,
    'productName': productName,
    'image': image,
    'quantity': quantity,
    'price': price,
    'priceType': priceType,
    'gstPercentage': gstPercentage,
    'itemTax': itemTax,
    'itemSubTotal': itemSubTotal,
    'totalAmount': totalAmount,
    'vendorId': vendorId,
    'stockQuantity': stockQuantity,
    'minOrderQuantity': minOrderQuantity,
    'isCodAvailable': isCodAvailable,
    'isAvailable': isAvailable,
    'errorMessage': errorMessage,
    'isExpressEligible': isExpressEligible,
  };

  CartItemModel copyWith({
    String? cartItemId,
    String? productId,
    String? productName,
    String? image,
    int? quantity,
    double? price,
    String? priceType,
    int? gstPercentage,
    double? itemTax,
    double? itemSubTotal,
    double? totalAmount,
    String? vendorId,
    int? stockQuantity,
    int? minOrderQuantity,
    bool? isCodAvailable,
    bool? isAvailable,
    String? errorMessage,
    bool? isExpressEligible,
  }) {
    return CartItemModel(
      cartItemId: cartItemId ?? this.cartItemId,
      productId: productId ?? this.productId,
      productName: productName ?? this.productName,
      image: image ?? this.image,
      quantity: quantity ?? this.quantity,
      price: price ?? this.price,
      priceType: priceType ?? this.priceType,
      gstPercentage: gstPercentage ?? this.gstPercentage,
      itemTax: itemTax ?? this.itemTax,
      itemSubTotal: itemSubTotal ?? this.itemSubTotal,
      totalAmount: totalAmount ?? this.totalAmount,
      vendorId: vendorId ?? this.vendorId,
      stockQuantity: stockQuantity ?? this.stockQuantity,
      minOrderQuantity: minOrderQuantity ?? this.minOrderQuantity,
      isCodAvailable: isCodAvailable ?? this.isCodAvailable,
      isAvailable: isAvailable ?? this.isAvailable,
      errorMessage: errorMessage ?? this.errorMessage,
      isExpressEligible: isExpressEligible ?? this.isExpressEligible,
    );
  }
}

class CartAddressModel {
  final String addressId;
  final String? siteId;
  final String? siteName;
  final String mobileNo;
  final String address;
  final String landmark;
  final String city;
  final String state;
  final int pinCode;
  final String addressType;
  final bool isSelect;
  final double? latitude;
  final double? longitude;

  const CartAddressModel({
    required this.addressId,
    this.siteId,
    this.siteName,
    required this.mobileNo,
    required this.address,
    required this.landmark,
    required this.city,
    required this.state,
    required this.pinCode,
    required this.addressType,
    required this.isSelect,
    this.latitude,
    this.longitude,
  });

  factory CartAddressModel.fromJson(Map<String, dynamic> json) {
    return CartAddressModel(
      addressId: json['addressId']?.toString() ?? '',
      siteId: json['siteId']?.toString(),
      siteName: json['siteName']?.toString(),
      mobileNo: json['mobileNo']?.toString() ?? '',
      address: json['address']?.toString() ?? '',
      landmark: json['landmark']?.toString() ?? '',
      city: json['city']?.toString() ?? '',
      state: json['state']?.toString() ?? '',
      pinCode: json['pinCode'] ?? 0,
      addressType: json['addressType']?.toString() ?? '',
      isSelect: json['isSelect'] ?? false,
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'addressId': addressId,
      'siteId': siteId,
      'siteName': siteName,
      'mobileNo': mobileNo,
      'address': address,
      'landmark': landmark,
      'city': city,
      'state': state,
      'pinCode': pinCode,
      'addressType': addressType,
      'isSelect': isSelect,
      'latitude': latitude,
      'longitude': longitude,
    };
  }

  CartAddressModel copyWith({
    String? addressId,
    String? siteId,
    String? siteName,
    String? mobileNo,
    String? address,
    String? landmark,
    String? city,
    String? state,
    int? pinCode,
    String? addressType,
    bool? isSelect,
    double? latitude,
    double? longitude,
  }) {
    return CartAddressModel(
      addressId: addressId ?? this.addressId,
      siteId: siteId ?? this.siteId,
      siteName: siteName ?? this.siteName,
      mobileNo: mobileNo ?? this.mobileNo,
      address: address ?? this.address,
      landmark: landmark ?? this.landmark,
      city: city ?? this.city,
      state: state ?? this.state,
      pinCode: pinCode ?? this.pinCode,
      addressType: addressType ?? this.addressType,
      isSelect: isSelect ?? this.isSelect,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
    );
  }
}

class ApplicableOfferModel {
  final String offerType;
  final String? couponId;
  final String? uniqueId;
  final double? percentage;
  final double? amount;
  final double? discountAmount;
  final double? minCartValue;
  final double? walletBalance;
  final bool? isUsable;

  const ApplicableOfferModel({
    required this.offerType,
    this.couponId,
    this.uniqueId,
    this.percentage,
    this.amount,
    this.discountAmount,
    this.minCartValue,
    this.walletBalance,
    this.isUsable,
  });

  factory ApplicableOfferModel.fromJson(Map<String, dynamic> json) {
    return ApplicableOfferModel(
      offerType: json["offerType"] ?? "",
      couponId: json["couponId"],
      uniqueId: json["uniqueId"],
      percentage: (json["percentage"] as num?)?.toDouble(),
      amount: (json["amount"] as num?)?.toDouble(),
      discountAmount: (json["discountAmount"] as num?)?.toDouble(),
      minCartValue: (json["minCartValue"] as num?)?.toDouble(),
      walletBalance: (json["walletBalance"] as num?)?.toDouble(),
      isUsable: json["isUsable"],
    );
  }

  Map<String, dynamic> toJson() => {
    "offerType": offerType,
    "couponId": couponId,
    "uniqueId": uniqueId,
    "percentage": percentage,
    "amount": amount,
    "discountAmount": discountAmount,
    "minCartValue": minCartValue,
    "walletBalance": walletBalance,
    "isUsable": isUsable,
  };
}

class DeliveryDetailsModel {
  final double totalDeliveryCharge;
  final bool isGlobalFreeDeliveryApplied;
  final int splitShipmentsCount;
  final List<DeliveryBreakdownModel> breakdown;

  const DeliveryDetailsModel({
    required this.totalDeliveryCharge,
    required this.isGlobalFreeDeliveryApplied,
    required this.splitShipmentsCount,
    required this.breakdown,
  });

  factory DeliveryDetailsModel.fromJson(Map<String, dynamic> json) {
    return DeliveryDetailsModel(
      totalDeliveryCharge: (json["totalDeliveryCharge"] ?? 0).toDouble(),
      isGlobalFreeDeliveryApplied: json["isGlobalFreeDeliveryApplied"] ?? false,
      splitShipmentsCount: json["splitShipmentsCount"] ?? 0,
      breakdown: (json["breakdown"] as List? ?? [])
          .map((e) => DeliveryBreakdownModel.fromJson(e))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
    "totalDeliveryCharge": totalDeliveryCharge,
    "isGlobalFreeDeliveryApplied": isGlobalFreeDeliveryApplied,
    "splitShipmentsCount": splitShipmentsCount,
    "breakdown": breakdown.map((e) => e.toJson()).toList(),
  };
}

class DeliveryBreakdownModel {
  final String warehouseName;
  final double distanceKm;
  final bool expressEligible;
  final String deliveryType;
  final double charge;

  const DeliveryBreakdownModel({
    required this.warehouseName,
    required this.distanceKm,
    required this.expressEligible,
    required this.deliveryType,
    required this.charge,
  });

  factory DeliveryBreakdownModel.fromJson(Map<String, dynamic> json) {
    return DeliveryBreakdownModel(
      warehouseName: json["warehouseName"] ?? "",
      distanceKm: (json["distanceKm"] ?? 0).toDouble(),
      expressEligible: json["expressEligible"] ?? false,
      deliveryType: json["deliveryType"] ?? "",
      charge: (json["charge"] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() => {
    "warehouseName": warehouseName,
    "distanceKm": distanceKm,
    "expressEligible": expressEligible,
    "deliveryType": deliveryType,
    "charge": charge,
  };
}
