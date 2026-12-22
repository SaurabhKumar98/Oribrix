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

class RfqExpiry {
  final String rfqId;
  final String rfqNumber;
  final String? expiresAt;
  final int? expiresInDays;
  final bool isExpired;
  final String? expiryText;

  const RfqExpiry({
    this.rfqId = '',
    this.rfqNumber = '',
    this.expiresAt,
    this.expiresInDays,
    this.isExpired = false,
    this.expiryText,
  });

  factory RfqExpiry.fromJson(Map<String, dynamic> json) {
    final text = json['expiryText']?.toString().trim() ?? '';
    final expiresAt = json['expiresAt']?.toString().trim() ?? '';
    return RfqExpiry(
      rfqId: json['rfqId']?.toString() ?? '',
      rfqNumber: json['rfqNumber']?.toString() ?? '',
      expiresAt: expiresAt.isEmpty ? null : expiresAt,
      expiresInDays: _nullableInt(json['expiresInDays']),
      isExpired: json['isExpired'] == true,
      expiryText: text.isEmpty ? null : text,
    );
  }
}

int? _nullableInt(dynamic value) {
  if (value == null) return null;
  if (value is int) return value;
  if (value is num) return value.round();
  return int.tryParse(value.toString());
}

class QuotationDeliveryUpdate {
  final CartResponseModel? replacement;
  final double? deliveryCharges;
  final double? payableAmount;
  final double? cartTotal;
  final RfqExpiry? rfqExpiry;
  final bool? isAllItemsAvailable;

  const QuotationDeliveryUpdate({
    this.replacement,
    this.deliveryCharges,
    this.payableAmount,
    this.cartTotal,
    this.rfqExpiry,
    this.isAllItemsAvailable,
  });

  factory QuotationDeliveryUpdate.fromJson(Map<String, dynamic> json) {
    final data = json['data'];
    final map = data is Map ? Map<String, dynamic>.from(data) : json;
    final expiryRaw = map['rfqExpiry'] ?? json['rfqExpiry'];
    final expiry = expiryRaw is Map
        ? RfqExpiry.fromJson(Map<String, dynamic>.from(expiryRaw))
        : null;

    if (map['items'] is List) {
      final wrapped = data is Map
          ? json
          : <String, dynamic>{
              'success': json['success'] ?? true,
              'message': json['message']?.toString() ?? '',
              'data': map,
            };
      return QuotationDeliveryUpdate(
        replacement: CartResponseModel.fromJson(wrapped),
        rfqExpiry: expiry,
      );
    }

    return QuotationDeliveryUpdate(
      deliveryCharges: map['deliveryCharges'] is num
          ? (map['deliveryCharges'] as num).toDouble()
          : null,
      payableAmount: map['payableAmount'] is num
          ? (map['payableAmount'] as num).toDouble()
          : null,
      cartTotal: map['cartTotal'] is num
          ? (map['cartTotal'] as num).toDouble()
          : null,
      rfqExpiry: expiry,
      isAllItemsAvailable: map['isAllItemsAvailable'] is bool
          ? map['isAllItemsAvailable'] as bool
          : null,
    );
  }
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
  final ExpectedDeliveryModel? expectedDelivery;
  final RfqExpiry? rfqExpiry;
  final bool isAllItemsAvailable;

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
    this.expectedDelivery,
    this.rfqExpiry,
    this.isAllItemsAvailable = true,
  });

  /// Site the customer actually put on the selected address.
  /// A cart-level site id or an `isSelected` flag is not a choice.
  String? get activeSiteId {
    final fromAddress = addresses
        .where((a) => a.isSelect)
        .firstOrNull
        ?.siteId
        ?.trim();
    if (fromAddress != null && fromAddress.isNotEmpty) return fromAddress;
    return null;
  }

  SiteDiscountModel? get activeSiteOffer {
    final activeId = activeSiteId;
    if (activeId == null) return null;

    for (final site in availableSites) {
      if (site.siteId == activeId && site.hasDiscount) return site;
    }

    for (final candidate in [siteDiscount, siteOffer]) {
      if (candidate == null || !candidate.hasDiscount) continue;
      final candidateId = candidate.siteId?.trim();
      if (candidateId == null ||
          candidateId.isEmpty ||
          candidateId == activeId) {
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
      expectedDelivery: json['expectedDelivery'] is Map
          ? ExpectedDeliveryModel.fromJson(
              Map<String, dynamic>.from(json['expectedDelivery'] as Map),
            )
          : null,
      rfqExpiry: json['rfqExpiry'] is Map
          ? RfqExpiry.fromJson(
              Map<String, dynamic>.from(json['rfqExpiry'] as Map),
            )
          : null,
      isAllItemsAvailable: json['isAllItemsAvailable'] != false,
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
      'expectedDelivery': expectedDelivery?.toJson(),
      'rfqExpiry': rfqExpiry == null
          ? null
          : {
              'rfqId': rfqExpiry!.rfqId,
              'rfqNumber': rfqExpiry!.rfqNumber,
              'expiresAt': rfqExpiry!.expiresAt,
              'expiresInDays': rfqExpiry!.expiresInDays,
              'isExpired': rfqExpiry!.isExpired,
              'expiryText': rfqExpiry!.expiryText,
            },
      'isAllItemsAvailable': isAllItemsAvailable,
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
    ExpectedDeliveryModel? expectedDelivery,
    RfqExpiry? rfqExpiry,
    bool? isAllItemsAvailable,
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
      expectedDelivery: expectedDelivery ?? this.expectedDelivery,
      rfqExpiry: rfqExpiry ?? this.rfqExpiry,
      isAllItemsAvailable: isAllItemsAvailable ?? this.isAllItemsAvailable,
    );
  }
}

class ExpectedDeliveryModel {
  final String daysLabel;
  final String fromDateTimeLabel;
  final String toDateTimeLabel;
  final String expectedWindowLabel;
  final bool isCargo;
  final String toDate;

  const ExpectedDeliveryModel({
    this.daysLabel = '',
    this.fromDateTimeLabel = '',
    this.toDateTimeLabel = '',
    this.expectedWindowLabel = '',
    this.isCargo = false,
    this.toDate = '',
  });

  factory ExpectedDeliveryModel.fromJson(Map<String, dynamic> json) {
    return ExpectedDeliveryModel(
      daysLabel: json['daysLabel']?.toString() ?? '',
      fromDateTimeLabel: json['fromDateTimeLabel']?.toString() ?? '',
      toDateTimeLabel: json['toDateTimeLabel']?.toString() ?? '',
      expectedWindowLabel: json['expectedWindowLabel']?.toString() ?? '',
      isCargo: json['isCargo'] == true,
      toDate: json['toDate']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    'daysLabel': daysLabel,
    'fromDateTimeLabel': fromDateTimeLabel,
    'toDateTimeLabel': toDateTimeLabel,
    'expectedWindowLabel': expectedWindowLabel,
    'isCargo': isCargo,
    'toDate': toDate,
  };

  String get title {
    final days = daysLabel.trim();
    if (days.isEmpty) return 'Expected Delivery';
    return 'Expected Delivery ($days)';
  }

  String get windowLabel {
    final from = fromDateTimeLabel.trim();
    final to = toDateTimeLabel.trim();
    if (from.isNotEmpty && to.isNotEmpty) return '$from - $to';
    final window = expectedWindowLabel.trim();
    if (window.isNotEmpty) return window;
    if (from.isNotEmpty) return from;
    return to;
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
  final bool isRfqItem;
  final String rfqId;
  final String rfqNumber;
  final String? rfqExpiresAt;
  final int? rfqExpiresInDays;
  final bool isRfqExpired;
  final String? rfqExpiryText;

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
    this.isRfqItem = false,
    this.rfqId = '',
    this.rfqNumber = '',
    this.rfqExpiresAt,
    this.rfqExpiresInDays,
    this.isRfqExpired = false,
    this.rfqExpiryText,
  });

  String get issueMessage {
    final message = errorMessage.trim();
    if (message.isNotEmpty) return message;
    if (isRfqExpired) {
      final text = rfqExpiryText?.trim() ?? '';
      return text.isNotEmpty ? text : 'This quotation has expired';
    }
    return '';
  }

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
      isRfqItem: json['isRfqItem'] == true,
      rfqId: json['rfqId']?.toString() ?? '',
      rfqNumber: json['rfqNumber']?.toString() ?? '',
      rfqExpiresAt: json['rfqExpiresAt']?.toString(),
      rfqExpiresInDays: _nullableInt(json['rfqExpiresInDays']),
      isRfqExpired: json['isRfqExpired'] == true,
      rfqExpiryText: json['rfqExpiryText']?.toString(),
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
    'isRfqItem': isRfqItem,
    'rfqId': rfqId,
    'rfqNumber': rfqNumber,
    'rfqExpiresAt': rfqExpiresAt,
    'rfqExpiresInDays': rfqExpiresInDays,
    'isRfqExpired': isRfqExpired,
    'rfqExpiryText': rfqExpiryText,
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
    bool? isRfqItem,
    String? rfqId,
    String? rfqNumber,
    String? rfqExpiresAt,
    int? rfqExpiresInDays,
    bool? isRfqExpired,
    String? rfqExpiryText,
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
      isRfqItem: isRfqItem ?? this.isRfqItem,
      rfqId: rfqId ?? this.rfqId,
      rfqNumber: rfqNumber ?? this.rfqNumber,
      rfqExpiresAt: rfqExpiresAt ?? this.rfqExpiresAt,
      rfqExpiresInDays: rfqExpiresInDays ?? this.rfqExpiresInDays,
      isRfqExpired: isRfqExpired ?? this.isRfqExpired,
      rfqExpiryText: rfqExpiryText ?? this.rfqExpiryText,
    );
  }
}

class CartAddressModel {
  final String addressId;
  final String? siteId;
  final String? siteName;
  final String fullName;
  final String mobileNo;
  final String alternateMobileNo;
  final bool recipientDetailsComplete;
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
    this.fullName = '',
    required this.mobileNo,
    this.alternateMobileNo = '',
    this.recipientDetailsComplete = true,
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
      fullName: json['fullName']?.toString() ?? '',
      mobileNo: json['mobileNo']?.toString() ?? '',
      alternateMobileNo: json['alternateMobileNo']?.toString() ?? '',
      recipientDetailsComplete: json['recipientDetailsComplete'] is bool
          ? json['recipientDetailsComplete'] as bool
          : _cartRecipientComplete(json),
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
      'fullName': fullName,
      'mobileNo': mobileNo,
      'alternateMobileNo': alternateMobileNo,
      'recipientDetailsComplete': recipientDetailsComplete,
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
    String? fullName,
    String? mobileNo,
    String? alternateMobileNo,
    bool? recipientDetailsComplete,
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
      fullName: fullName ?? this.fullName,
      mobileNo: mobileNo ?? this.mobileNo,
      alternateMobileNo: alternateMobileNo ?? this.alternateMobileNo,
      recipientDetailsComplete:
          recipientDetailsComplete ?? this.recipientDetailsComplete,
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

bool _cartRecipientComplete(Map<String, dynamic> json) {
  final name = json['fullName']?.toString().trim() ?? '';
  final mobile = json['mobileNo']?.toString().trim() ?? '';
  return name.isNotEmpty && RegExp(r'^[6-9][0-9]{9}$').hasMatch(mobile);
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
