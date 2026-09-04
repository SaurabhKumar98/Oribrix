import 'package:equatable/equatable.dart';

class HomeResponseModel extends Equatable {
  final bool success;
  final String message;
  final HomeData data;

  const HomeResponseModel({
    required this.success,
    required this.message,
    required this.data,
  });

  factory HomeResponseModel.fromJson(Map<String, dynamic> json) {
    return HomeResponseModel(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: HomeData.fromJson(json['data'] as Map<String, dynamic>? ?? {}),
    );
  }

  @override
  List<Object?> get props => [success, message, data];
}

class HomeData extends Equatable {
  final List<SiteAddress> siteAddress;
  final LatestOrder latestOrder;
  final HomeBanner banner;
  final List<HomeCategory> categories;
  final TrendingProduct trending;
  final List<RecentlyBoughtProduct> recentlyBought;

  const HomeData({
    required this.siteAddress,
    required this.latestOrder,
    required this.banner,
    required this.categories,
    required this.trending,
    required this.recentlyBought,
  });

  factory HomeData.fromJson(Map<String, dynamic> json) {
    return HomeData(
      siteAddress: (json['siteAddress'] as List? ?? [])
          .map((e) => SiteAddress.fromJson(e as Map<String, dynamic>))
          .toList(),

      latestOrder: LatestOrder.fromJson(
        json['latestOrder'] as Map<String, dynamic>? ?? {},
      ),

      banner: HomeBanner.fromJson(
        json['banner'] as Map<String, dynamic>? ?? {},
      ),

      categories: (json['categories'] as List? ?? [])
          .map((e) => HomeCategory.fromJson(e as Map<String, dynamic>))
          .toList(),

      trending: TrendingProduct.fromJson(
        json['trending'] as Map<String, dynamic>? ?? {},
      ),

      recentlyBought: (json['recentlyBought'] as List? ?? [])
          .map((e) => RecentlyBoughtProduct.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  @override
  List<Object?> get props => [
    siteAddress,
    latestOrder,
    banner,
    categories,
    trending,
    recentlyBought,
  ];
}

class SiteAddress extends Equatable {
  final String addressId;
  final String siteId;
  final String siteName;
  final String fullName;
  final String mobileNo;
  final String address;
  final String landmark;
  final String city;
  final String state;
  final int pinCode;
  final String addressType;
  final bool isSelect;
  final double latitude;
  final double longitude;

  const SiteAddress({
    required this.addressId,
    required this.siteId,
    required this.siteName,
    required this.fullName,
    required this.mobileNo,
    required this.address,
    required this.landmark,
    required this.city,
    required this.state,
    required this.pinCode,
    required this.addressType,
    required this.isSelect,
    required this.latitude,
    required this.longitude,
  });

  factory SiteAddress.fromJson(Map<String, dynamic> json) {
    return SiteAddress(
      addressId: json['addressId'] ?? '',
      siteId: json['siteId'] ?? '',
      siteName: json['siteName'] ?? '',
      fullName: json['fullName'] ?? '',
      mobileNo: json['mobileNo'] ?? '',
      address: json['address'] ?? '',
      landmark: json['landmark'] ?? '',
      city: json['city'] ?? '',
      state: json['state'] ?? '',
      pinCode: _parseInt(json['pinCode']),
      addressType: json['addressType'] ?? '',
      isSelect: json['isSelect'] ?? false,
      latitude: _parseDouble(json['latitude']),
      longitude: _parseDouble(json['longitude']),
    );
  }

  @override
  List<Object?> get props => [
    addressId,
    siteId,
    siteName,
    fullName,
    mobileNo,
    address,
    landmark,
    city,
    state,
    pinCode,
    addressType,
    isSelect,
    latitude,
    longitude,
  ];
}

class LatestOrder extends Equatable {
  final String id;
  final String orderId;
  final String status;
  final String driverName;
  final String createdAt;
  final int itemCount;
  final DeliveryAddress deliveryAddress;

  const LatestOrder({
    required this.id,
    required this.orderId,
    required this.status,
    required this.driverName,
    required this.createdAt,
    required this.itemCount,
    required this.deliveryAddress,
  });

  factory LatestOrder.fromJson(Map<String, dynamic> json) {
    return LatestOrder(
      id: json['_id'] ?? '',
      orderId: json['orderId'] ?? '',
      status: json['status'] ?? '',
      driverName: json['driverName'] ?? '',
      createdAt: json['createdAt'] ?? '',
      itemCount: _parseInt(json['itemCount']),
      deliveryAddress: DeliveryAddress.fromJson(
        json['deliveryAddress'] as Map<String, dynamic>? ?? {},
      ),
    );
  }

  @override
  List<Object?> get props => [
    id,
    orderId,
    status,
    driverName,
    createdAt,
    itemCount,
    deliveryAddress,
  ];
}

class DeliveryAddress extends Equatable {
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

  const DeliveryAddress({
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

  factory DeliveryAddress.fromJson(Map<String, dynamic> json) {
    return DeliveryAddress(
      fullName: json['fullName'] ?? '',
      mobileNo: json['mobileNo'] ?? '',
      address: json['address'] ?? '',
      landmark: json['landmark'] ?? '',
      city: json['city'] ?? '',
      state: json['state'] ?? '',
      pinCode: _parseInt(json['pinCode']),
      latitude: _parseDouble(json['latitude']),
      longitude: _parseDouble(json['longitude']),
      addressType: json['addressType'] ?? '',
    );
  }

  @override
  List<Object?> get props => [
    fullName,
    mobileNo,
    address,
    landmark,
    city,
    state,
    pinCode,
    latitude,
    longitude,
    addressType,
  ];
}

class HomeBanner extends Equatable {
  final String title;
  final String description;

  const HomeBanner({required this.title, required this.description});

  factory HomeBanner.fromJson(Map<String, dynamic> json) {
    return HomeBanner(
      title: json['title'] ?? '',
      description: json['description'] ?? '',
    );
  }

  @override
  List<Object?> get props => [title, description];
}

class HomeCategory extends Equatable {
  final String categoryId;
  final String name;
  final String image;

  const HomeCategory({
    required this.categoryId,
    required this.name,
    required this.image,
  });

  factory HomeCategory.fromJson(Map<String, dynamic> json) {
    return HomeCategory(
      categoryId: json['categoryId'] ?? '',
      name: json['name'] ?? '',
      image: json['image'] ?? '',
    );
  }

  @override
  List<Object?> get props => [categoryId, name, image];
}

class TrendingProduct extends Equatable {
  final String vendorProductId;
  final String productId;
  final String name;
  final String image;
  final double sellingPrice;

  const TrendingProduct({
    required this.vendorProductId,
    required this.productId,
    required this.name,
    required this.image,
    required this.sellingPrice,
  });

  factory TrendingProduct.fromJson(Map<String, dynamic> json) {
    return TrendingProduct(
      vendorProductId: json['vendorProductId'] ?? '',
      productId: json['productId'] ?? '',
      name: json['name'] ?? '',
      image: json['image'] ?? '',
      sellingPrice: _parseDouble(json['sellingPrice']),
    );
  }

  @override
  List<Object?> get props => [
    vendorProductId,
    productId,
    name,
    image,
    sellingPrice,
  ];
}

class RecentlyBoughtProduct extends Equatable {
  final String productId;
  final String vendorProductId;
  final String name;
  final String image;
  final double sellingPrice;
  final String purchasedAt;

  const RecentlyBoughtProduct({
    required this.productId,
    required this.vendorProductId,
    required this.name,
    required this.image,
    required this.sellingPrice,
    required this.purchasedAt,
  });

  factory RecentlyBoughtProduct.fromJson(Map<String, dynamic> json) {
    return RecentlyBoughtProduct(
      productId: json['productId'] ?? '',
      vendorProductId: json['vendorProductId'] ?? '',
      name: json['name'] ?? '',
      image: json['image'] ?? '',
      sellingPrice: _parseDouble(json['sellingPrice']),
      purchasedAt: json['purchasedAt'] ?? '',
    );
  }

  @override
  List<Object?> get props => [
    productId,
    vendorProductId,
    name,
    image,
    sellingPrice,
    purchasedAt,
  ];
}

int _parseInt(dynamic value) {
  if (value is int) return value;
  if (value is double) return value.toInt();
  return int.tryParse(value?.toString() ?? '') ?? 0;
}

double _parseDouble(dynamic value) {
  if (value is double) return value;
  if (value is int) return value.toDouble();
  return double.tryParse(value?.toString() ?? '') ?? 0.0;
}
