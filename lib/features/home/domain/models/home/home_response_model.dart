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

class HomePagination extends Equatable {
  final int page;
  final int limit;
  final int total;
  final int totalPages;
  final bool hasNextPage;

  const HomePagination({
    this.page = 1,
    this.limit = 0,
    this.total = 0,
    this.totalPages = 0,
    this.hasNextPage = false,
  });

  factory HomePagination.fromJson(Map<String, dynamic> json) {
    return HomePagination(
      page: json['page'] == null ? 1 : _parseInt(json['page']),
      limit: _parseInt(json['limit']),
      total: _parseInt(json['total']),
      totalPages: _parseInt(json['totalPages']),
      hasNextPage: json['hasNextPage'] == true,
    );
  }

  @override
  List<Object?> get props => [page, limit, total, totalPages, hasNextPage];
}

class HomeData extends Equatable {
  final LatestOrder latestOrder;
  final List<HomeCategory> categories;
  final List<TrendingProduct> trending;
  final HomePagination categoriesPagination;
  final HomePagination trendingPagination;

  const HomeData({
    required this.latestOrder,
    required this.categories,
    required this.trending,
    this.categoriesPagination = const HomePagination(),
    this.trendingPagination = const HomePagination(),
  });

  factory HomeData.fromJson(Map<String, dynamic> json) {
    final trendingList =
        (json['trendingNow'] ?? json['trending']) as List? ?? [];

    return HomeData(
      latestOrder: LatestOrder.fromJson(
        json['latestOrder'] as Map<String, dynamic>? ?? {},
      ),
      categories: (json['categories'] as List? ?? [])
          .map((e) => HomeCategory.fromJson(e as Map<String, dynamic>))
          .toList(),
      trending: trendingList
          .map((e) => TrendingProduct.fromJson(e as Map<String, dynamic>))
          .toList(),
      categoriesPagination: _sectionPagination(json, 'categories'),
      trendingPagination: _sectionPagination(json, 'trendingNow'),
    );
  }

  static HomePagination _sectionPagination(
    Map<String, dynamic> json,
    String id,
  ) {
    final sections = json['sections'];

    if (sections is List) {
      for (final section in sections) {
        if (section is Map &&
            section['id'] == id &&
            section['pagination'] is Map) {
          return HomePagination.fromJson(
            Map<String, dynamic>.from(section['pagination'] as Map),
          );
        }
      }
    }

    return const HomePagination();
  }

  @override
  List<Object?> get props => [
    latestOrder,
    categories,
    trending,
    categoriesPagination,
    trendingPagination,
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
  final String pinCode;

  const DeliveryAddress({
    required this.fullName,
    required this.mobileNo,
    required this.address,
    required this.landmark,
    required this.city,
    required this.state,
    required this.pinCode,
  });

  factory DeliveryAddress.fromJson(Map<String, dynamic> json) {
    return DeliveryAddress(
      fullName: json['fullName'] ?? '',
      mobileNo: json['mobileNo'] ?? '',
      address: json['address'] ?? '',
      landmark: json['landmark'] ?? '',
      city: json['city'] ?? '',
      state: json['state'] ?? '',
      pinCode: json['pinCode']?.toString() ?? '',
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
  ];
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
  final double mrp;
  final int stockQuantity;
  final String? color;
  final String? backgroundColor;
  final String? textColor;
  final Map<String, String> colors;

  const TrendingProduct({
    required this.vendorProductId,
    required this.productId,
    required this.name,
    required this.image,
    required this.sellingPrice,
    required this.mrp,
    required this.stockQuantity,
    this.color,
    this.backgroundColor,
    this.textColor,
    this.colors = const {},
  });

  factory TrendingProduct.fromJson(Map<String, dynamic> json) {
    final rawColors = json['colors'];

    return TrendingProduct(
      vendorProductId: json['vendorProductId'] ?? '',
      productId: json['productId'] ?? '',
      name: json['name'] ?? '',
      image: json['image'] ?? json['thumbnail'] ?? '',
      sellingPrice: _parseDouble(json['sellingPrice']),
      mrp: _parseDouble(json['mrp']),
      stockQuantity: _parseInt(json['stockQuantity']),
      color: json['color']?.toString(),
      backgroundColor: json['backgroundColor']?.toString(),
      textColor: json['textColor']?.toString(),
      colors: rawColors is Map
          ? rawColors.map((k, v) => MapEntry(k.toString(), v.toString()))
          : const {},
    );
  }

  @override
  List<Object?> get props => [
    vendorProductId,
    productId,
    name,
    image,
    sellingPrice,
    mrp,
    stockQuantity,
    color,
    backgroundColor,
    textColor,
    colors,
  ];
}

int _parseInt(dynamic value) {
  if (value is int) {
    return value;
  }

  if (value is double) {
    return value.toInt();
  }

  return int.tryParse(value?.toString() ?? '') ?? 0;
}

double _parseDouble(dynamic value) {
  if (value is double) {
    return value;
  }

  if (value is int) {
    return value.toDouble();
  }

  return double.tryParse(value?.toString() ?? '') ?? 0.0;
}