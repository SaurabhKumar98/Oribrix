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
      data: HomeData.fromJson(json['data'] ?? {}),
    );
  }

  @override
  List<Object?> get props => [success, message, data];
}

class HomeData extends Equatable {
  final SiteAddress siteAddress;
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
      siteAddress: SiteAddress.fromJson(json['siteAddress'] ?? {}),
      latestOrder: LatestOrder.fromJson(json['latestOrder'] ?? {}),
      banner: HomeBanner.fromJson(json['banner'] ?? {}),
      categories: (json['categories'] as List? ?? [])
          .map((e) => HomeCategory.fromJson(e))
          .toList(),
      trending: TrendingProduct.fromJson(json['trending'] ?? {}),
      recentlyBought: (json['recentlyBought'] as List? ?? [])
          .map((e) => RecentlyBoughtProduct.fromJson(e))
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
  final String siteId;
  final String siteName;
  final String siteAddress;
  final String pinCode;

  const SiteAddress({
    required this.siteId,
    required this.siteName,
    required this.siteAddress,
    required this.pinCode,
  });

  factory SiteAddress.fromJson(Map<String, dynamic> json) {
    return SiteAddress(
      siteId: json['siteId'] ?? '',
      siteName: json['siteName'] ?? '',
      siteAddress: json['siteAddress'] ?? '',
      pinCode: json['pinCode'] ?? '',
    );
  }

  @override
  List<Object?> get props => [siteId, siteName, siteAddress, pinCode];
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
      itemCount: json['itemCount'] ?? 0,
      deliveryAddress: DeliveryAddress.fromJson(json['deliveryAddress'] ?? {}),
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
      pinCode: json['pinCode'] ?? 0,
      latitude: (json['latitude'] ?? 0).toDouble(),
      longitude: (json['longitude'] ?? 0).toDouble(),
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
      sellingPrice: (json['sellingPrice'] ?? 0).toDouble(),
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
      sellingPrice: (json['sellingPrice'] ?? 0).toDouble(),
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
