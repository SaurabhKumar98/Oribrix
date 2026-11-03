import 'package:equatable/equatable.dart';
import 'package:housizy/features/cart/domain/models/siggest_cart_models.dart';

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

class SiteDiscountModel extends Equatable {
  final String? siteId;
  final String siteName;
  final String discountType;
  final double discountValue;
  final double discountAmount;
  final String formattedDiscount;
  final bool hasDiscount;
  final bool isDiscountUsed;
  final bool isSelected;

  const SiteDiscountModel({
    this.siteId,
    this.siteName = '',
    this.discountType = '',
    this.discountValue = 0,
    this.discountAmount = 0,
    this.formattedDiscount = '',
    this.hasDiscount = false,
    this.isDiscountUsed = false,
    this.isSelected = false,
  });

  factory SiteDiscountModel.fromJson(Map<String, dynamic> json) {
    final used = json['isDiscountUsed'] == true;
    final offer = json['offer'] is Map
        ? Map<String, dynamic>.from(json['offer'] as Map)
        : null;

    double toD(dynamic v) => v is num ? v.toDouble() : 0;

    final amount = toD(
      json['discountAmount'] ??
          json['estimatedDiscountAmount'] ??
          offer?['discountAmount'],
    );

    final flag = json['hasDiscount'] == true || offer?['hasDiscount'] == true;

    return SiteDiscountModel(
      siteId: json['siteId']?.toString(),
      siteName: json['siteName']?.toString() ?? '',
      discountType:
          json['discountType']?.toString() ??
          offer?['discountType']?.toString() ??
          '',
      discountValue: toD(json['discountValue'] ?? offer?['discountValue']),
      discountAmount: amount,
      formattedDiscount: json['formattedDiscount']?.toString() ?? '',
      hasDiscount: flag && !used,
      isDiscountUsed: used,
      isSelected: json['isSelected'] == true,
    );
  }

  Map<String, dynamic> toJson() => {
    'siteId': siteId,
    'siteName': siteName,
    'discountType': discountType,
    'discountValue': discountValue,
    'discountAmount': discountAmount,
    'formattedDiscount': formattedDiscount,
    'hasDiscount': hasDiscount,
    'isDiscountUsed': isDiscountUsed,
    'isSelected': isSelected,
  };

  String get label => discountType.toUpperCase() == 'PERCENTAGE'
      ? '${discountValue.toStringAsFixed(0)}% OFF'
      : '₹${discountValue.toStringAsFixed(2)} OFF';

  @override
  List<Object?> get props => [
    siteId,
    siteName,
    discountType,
    discountValue,
    discountAmount,
    hasDiscount,
    isDiscountUsed,
    isSelected,
  ];
}

class CartDataModel {
  final String cartId;
  final String userId;
  final String? siteId;
  final List<CartItemModel> items;

  final double cartSubTotal;
  final double cartTaxTotal;
  final double cartTotal;
  final double payableAmount;
  final double deliveryCharges;
  final bool isCodAvailable;

  final List<CartAddressModel> addresses;

  final DeliveryDetailsModel? deliveryDetails;

  final bool isExpressOpted;
  final bool isReferralApplied;
  final String gstNumber;
  final bool gstSelected;

  final List<ApplicableOfferModel> applicableOffers;
  final List<SuggestedProductModel> suggestedProducts;

  final double cartDiscount;
  final String? appliedCouponId;
  final double cartPlatformFee;
  final double cartGstOnServiceFee;
  final double cartTaxIncluded;
  final SiteDiscountModel? siteDiscount;
  final SiteDiscountModel? siteOffer;
  final List<SiteDiscountModel> availableSites;

  const CartDataModel({
    required this.cartId,
    required this.userId,
    this.siteId,
    required this.items,
    required this.cartSubTotal,
    required this.cartTaxTotal,
    required this.cartTotal,
    required this.payableAmount,
    required this.deliveryCharges,
    required this.isCodAvailable,
    required this.addresses,
    this.deliveryDetails,
    required this.isExpressOpted,
    required this.isReferralApplied,
    required this.gstNumber,
    required this.gstSelected,
    required this.applicableOffers,
    this.suggestedProducts = const [],
    required this.cartDiscount,
    this.appliedCouponId,
    this.cartPlatformFee = 0,
    this.cartGstOnServiceFee = 0,
    this.cartTaxIncluded = 0,
    this.siteDiscount,
    this.siteOffer,
    this.availableSites = const [],
  });

  String? get activeSiteId {
    final fromCart = siteId;
    if (fromCart != null && fromCart.isNotEmpty) return fromCart;

    final fromAddress = addresses
        .where((a) => a.isSelect)
        .firstOrNull
        ?.siteId;
    if (fromAddress != null && fromAddress.isNotEmpty) return fromAddress;

    return null;
  }

  SiteDiscountModel? get activeSiteOffer {
    final activeId = activeSiteId;

    SiteDiscountModel? match;

    if (activeId != null) {
      for (final s in availableSites) {
        if (s.siteId == activeId) {
          match = s;
          break;
        }
      }
    }

    if (match == null) {
      for (final s in availableSites) {
        if (s.isSelected) {
          match = s;
          break;
        }
      }
    }

    if (match != null) {
      if (match.hasDiscount) return match;
      if (match.isDiscountUsed) return null;
    }

    for (final candidate in [siteDiscount, siteOffer]) {
      if (candidate == null || !candidate.hasDiscount) continue;
      if (activeId == null ||
          candidate.siteId == null ||
          candidate.siteId == activeId) {
        return candidate;
      }
    }

    return null;
  }

  factory CartDataModel.fromJson(Map<String, dynamic> json) {
    SiteDiscountModel? parseSite(dynamic v) => v is Map
        ? SiteDiscountModel.fromJson(Map<String, dynamic>.from(v))
        : null;

    return CartDataModel(
      cartId: json['cartId']?.toString() ?? '',
      userId: json['userId']?.toString() ?? '',
      siteId: json['siteId']?.toString(),
      items: (json['items'] as List? ?? [])
          .map((e) => CartItemModel.fromJson(e))
          .toList(),
      cartSubTotal: (json['cartSubTotal'] ?? 0).toDouble(),
      cartTaxTotal: (json['cartTaxTotal'] ?? 0).toDouble(),
      cartTotal: (json['cartTotal'] ?? 0).toDouble(),
      payableAmount: (json['payableAmount'] ?? json['cartTotal'] ?? 0)
          .toDouble(),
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
      suggestedProducts: (json['suggestedProducts'] as List? ?? [])
          .map((e) => SuggestedProductModel.fromJson(e))
          .toList(),
      cartDiscount: (json['cartDiscount'] ?? 0).toDouble(),
      appliedCouponId: json['appliedCouponId']?.toString(),
      cartPlatformFee: (json['cartPlatformFee'] ?? 0).toDouble(),
      cartGstOnServiceFee: (json['cartGstOnServiceFee'] ?? 0).toDouble(),
      cartTaxIncluded: (json['cartTaxIncluded'] ?? 0).toDouble(),
      siteDiscount: parseSite(json['siteDiscount']),
      siteOffer: parseSite(json['siteOffer']),
      availableSites: (json['availableSites'] as List? ?? [])
          .whereType<Map>()
          .map((e) => SiteDiscountModel.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'cartId': cartId,
      'userId': userId,
      'siteId': siteId,
      'items': items.map((e) => e.toJson()).toList(),
      'cartSubTotal': cartSubTotal,
      'cartTaxTotal': cartTaxTotal,
      'cartTotal': cartTotal,
      'payableAmount': payableAmount,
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
      'cartPlatformFee': cartPlatformFee,
      'cartGstOnServiceFee': cartGstOnServiceFee,
      'cartTaxIncluded': cartTaxIncluded,
      'siteDiscount': siteDiscount?.toJson(),
      'siteOffer': siteOffer?.toJson(),
      'availableSites': availableSites.map((e) => e.toJson()).toList(),
    };
  }

  CartDataModel copyWith({
    String? cartId,
    String? userId,
    String? siteId,
    List<CartItemModel>? items,
    double? cartSubTotal,
    double? cartTaxTotal,
    double? cartTotal,
    double? payableAmount,
    double? deliveryCharges,
    bool? isCodAvailable,
    List<CartAddressModel>? addresses,
    DeliveryDetailsModel? deliveryDetails,
    bool? isExpressOpted,
    bool? isReferralApplied,
    String? gstNumber,
    bool? gstSelected,
    List<ApplicableOfferModel>? applicableOffers,
    List<SuggestedProductModel>? suggestedProducts,
    double? cartDiscount,
    String? appliedCouponId,
    bool clearAppliedCoupon = false,
    double? cartPlatformFee,
    double? cartGstOnServiceFee,
    double? cartTaxIncluded,
    SiteDiscountModel? siteDiscount,
    SiteDiscountModel? siteOffer,
    List<SiteDiscountModel>? availableSites,
  }) {
    return CartDataModel(
      cartId: cartId ?? this.cartId,
      userId: userId ?? this.userId,
      siteId: siteId ?? this.siteId,
      items: items ?? this.items,
      cartSubTotal: cartSubTotal ?? this.cartSubTotal,
      cartTaxTotal: cartTaxTotal ?? this.cartTaxTotal,
      cartTotal: cartTotal ?? this.cartTotal,
      payableAmount: payableAmount ?? this.payableAmount,
      deliveryCharges: deliveryCharges ?? this.deliveryCharges,
      isCodAvailable: isCodAvailable ?? this.isCodAvailable,
      addresses: addresses ?? this.addresses,
      deliveryDetails: deliveryDetails ?? this.deliveryDetails,
      isExpressOpted: isExpressOpted ?? this.isExpressOpted,
      isReferralApplied: isReferralApplied ?? this.isReferralApplied,
      gstNumber: gstNumber ?? this.gstNumber,
      gstSelected: gstSelected ?? this.gstSelected,
      applicableOffers: applicableOffers ?? this.applicableOffers,
      suggestedProducts: suggestedProducts ?? this.suggestedProducts,
      cartDiscount: cartDiscount ?? this.cartDiscount,
      appliedCouponId: clearAppliedCoupon
          ? null
          : appliedCouponId ?? this.appliedCouponId,
      cartPlatformFee: cartPlatformFee ?? this.cartPlatformFee,
      cartGstOnServiceFee: cartGstOnServiceFee ?? this.cartGstOnServiceFee,
      cartTaxIncluded: cartTaxIncluded ?? this.cartTaxIncluded,
      siteDiscount: siteDiscount ?? this.siteDiscount,
      siteOffer: siteOffer ?? this.siteOffer,
      availableSites: availableSites ?? this.availableSites,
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
  final double productPrice;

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
    this.productPrice = 0,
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
      productPrice: (json['productPrice'] ?? json['price'] ?? 0).toDouble(),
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
    'productPrice': productPrice,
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
    double? productPrice,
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
      productPrice: productPrice ?? this.productPrice,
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
  final String name;
  final String source;
  final double? percentage;
  final double? amount;
  final double? discountAmount;
  final double minOrderValue;
  final double? minCartValue;
  final double? walletBalance;
  final bool? isUsable;
  final DateTime? expiryDate;

  const ApplicableOfferModel({
    required this.offerType,
    this.couponId,
    this.uniqueId,
    this.name = '',
    this.source = '',
    this.percentage,
    this.amount,
    this.discountAmount,
    this.minOrderValue = 0,
    this.minCartValue,
    this.walletBalance,
    this.isUsable,
    this.expiryDate,
  });

  factory ApplicableOfferModel.fromJson(Map<String, dynamic> json) {
    return ApplicableOfferModel(
      offerType: json["offerType"]?.toString() ?? "",
      couponId: json["couponId"]?.toString(),
      uniqueId: json["uniqueId"]?.toString(),
      name: json["name"]?.toString() ?? "",
      source: json["source"]?.toString() ?? "",
      percentage: (json["percentage"] as num?)?.toDouble(),
      amount: (json["amount"] as num?)?.toDouble(),
      discountAmount: (json["discountAmount"] as num?)?.toDouble(),
      minOrderValue: (json["minOrderValue"] as num?)?.toDouble() ?? 0,
      minCartValue: (json["minCartValue"] as num?)?.toDouble(),
      walletBalance: (json["walletBalance"] as num?)?.toDouble(),
      isUsable: json["isUsable"],
      expiryDate: json["expiryDate"] == null
          ? null
          : DateTime.tryParse(json["expiryDate"].toString())?.toLocal(),
    );
  }

  Map<String, dynamic> toJson() => {
    "offerType": offerType,
    "couponId": couponId,
    "uniqueId": uniqueId,
    "name": name,
    "source": source,
    "percentage": percentage,
    "amount": amount,
    "discountAmount": discountAmount,
    "minOrderValue": minOrderValue,
    "minCartValue": minCartValue,
    "walletBalance": walletBalance,
    "isUsable": isUsable,
    "expiryDate": expiryDate?.toIso8601String(),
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