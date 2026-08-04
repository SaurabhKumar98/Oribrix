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
  final String orderId;
  final String status;
  final String driverName;

  const LatestOrder({
    required this.orderId,
    required this.status,
    required this.driverName,
  });

  factory LatestOrder.fromJson(Map<String, dynamic> json) {
    return LatestOrder(
      orderId: json['orderId'] ?? '',
      status: json['status'] ?? '',
      driverName: json['driverName'] ?? '',
    );
  }

  @override
  List<Object?> get props => [orderId, status, driverName];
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
  final String name;

  const RecentlyBoughtProduct({required this.productId, required this.name});

  factory RecentlyBoughtProduct.fromJson(Map<String, dynamic> json) {
    return RecentlyBoughtProduct(
      productId: json['productId'] ?? '',
      name: json['name'] ?? '',
    );
  }

  @override
  List<Object?> get props => [productId, name];
}
