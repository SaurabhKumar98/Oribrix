import 'package:equatable/equatable.dart';
import 'package:housizy/features/home/domain/models/home/best_sellers_response_model.dart';
import 'package:housizy/features/home/domain/models/home/home_broadcast_response_model.dart';
import 'package:housizy/features/home/domain/models/home/home_category_wise_response_model.dart';
import 'package:housizy/features/rmc/domain/models/rmc_listing.dart';
import 'package:housizy/features/rmc/domain/rmc_json.dart';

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
  final int rmcLimit;
  final int total;
  final int totalPages;
  final bool hasNextPage;
  final int? nextPage;

  const HomePagination({
    this.page = 1,
    this.limit = 0,
    this.rmcLimit = 4,
    this.total = 0,
    this.totalPages = 0,
    this.hasNextPage = false,
    this.nextPage,
  });

  factory HomePagination.fromJson(Map<String, dynamic> json) {
    final next = json['nextPage'];
    return HomePagination(
      page: json['page'] == null ? 1 : _parseInt(json['page']),
      limit: _parseInt(json['limit']),
      rmcLimit: json['rmcLimit'] == null ? 4 : _parseInt(json['rmcLimit']),
      total: _parseInt(json['total']),
      totalPages: _parseInt(json['totalPages']),
      hasNextPage: json['hasNextPage'] == true,
      nextPage: next == null ? null : _parseInt(next),
    );
  }

  @override
  List<Object?> get props => [
    page,
    limit,
    rmcLimit,
    total,
    totalPages,
    hasNextPage,
    nextPage,
  ];
}

class HomeData extends Equatable {
  final LatestOrder? latestOrder;
  final List<BroadCast> banners;
  final List<HomeCategory> categories;
  final List<CategoryWiseProductModel> categoryWise;
  final List<TrendingProduct> trending;
  final List<BestSellerProduct> bestSellers;
  final List<HomeMiniProduct> smallPrices;
  final List<HomeMiniProduct> recommended;
  final List<HomeMiniProduct> newArrivals;
  final List<HomeMiniProduct> products;
  final HomePagination feedPagination;
  final RmcListingsPage rmcListings;

  const HomeData({
    this.latestOrder,
    this.banners = const [],
    this.categories = const [],
    this.categoryWise = const [],
    this.trending = const [],
    this.bestSellers = const [],
    this.smallPrices = const [],
    this.recommended = const [],
    this.newArrivals = const [],
    this.products = const [],
    this.feedPagination = const HomePagination(),
    this.rmcListings = RmcListingsPage.empty,
  });

  HomeData copyWith({
    LatestOrder? latestOrder,
    List<BroadCast>? banners,
    List<HomeCategory>? categories,
    List<CategoryWiseProductModel>? categoryWise,
    List<TrendingProduct>? trending,
    List<BestSellerProduct>? bestSellers,
    List<HomeMiniProduct>? smallPrices,
    List<HomeMiniProduct>? recommended,
    List<HomeMiniProduct>? newArrivals,
    List<HomeMiniProduct>? products,
    HomePagination? feedPagination,
    RmcListingsPage? rmcListings,
  }) {
    return HomeData(
      latestOrder: latestOrder ?? this.latestOrder,
      banners: banners ?? this.banners,
      categories: categories ?? this.categories,
      categoryWise: categoryWise ?? this.categoryWise,
      trending: trending ?? this.trending,
      bestSellers: bestSellers ?? this.bestSellers,
      smallPrices: smallPrices ?? this.smallPrices,
      recommended: recommended ?? this.recommended,
      newArrivals: newArrivals ?? this.newArrivals,
      products: products ?? this.products,
      feedPagination: feedPagination ?? this.feedPagination,
      rmcListings: rmcListings ?? this.rmcListings,
    );
  }

  factory HomeData.fromJson(Map<String, dynamic> json) {
    final latest = json['latestOrder'];

    final categoryWise =
        ((json['categoryWise'] ?? json['categoryWiseProducts']) as List? ?? [])
            .map(
              (e) =>
                  CategoryWiseProductModel.fromJson(e as Map<String, dynamic>),
            )
            .toList();

    final trending = ((json['trendingNow'] ?? json['trending']) as List? ?? [])
        .map((e) => TrendingProduct.fromJson(e as Map<String, dynamic>))
        .toList();

    final Map<String, dynamic> productById = {};
    for (final c in categoryWise) {
      for (final p in c.products) {
        productById[p.productId] = p;
      }
    }
    final Map<String, int> stockById = {
      for (final t in trending) t.productId: t.stockQuantity,
    };

    final bestSellers = (json['bestSellers'] as List? ?? []).map((e) {
      final map = Map<String, dynamic>.from(e as Map);
      final b = BestSellerProduct.fromJson(map);
      final dynamic p = productById[b.productId];
      final bool reportedStock = _hasStockSignal(map);

      final int stock = reportedStock || b.stockQuantity > 0
          ? b.stockQuantity
          : (p?.stockQuantity as int? ?? stockById[b.productId] ?? 0);

      return b.copyWith(
        stockQuantity: stock,
        isOutOfStock: reportedStock ? b.isOutOfStock : false,
        itemCount: p != null ? (p.itemCount as int) : b.itemCount,
        brandName: b.brandName.isEmpty
            ? (p?.brandName as String? ?? '')
            : b.brandName,
        rating: (b.rating == '0' || b.rating.isEmpty)
            ? (p?.rating as String? ?? '0')
            : b.rating,
        bulkPricing: b.bulkPricing.isEmpty && p != null
            ? (p.bulkPricing as List)
                  .map(
                    (x) => BestSellerBulkPricingModel(
                      minQty: x.minQty as int,
                      price: x.price as double,
                    ),
                  )
                  .toList()
            : b.bulkPricing,
      );
    }).toList();

    List<HomeMiniProduct> mini(String key) {
      return (json[key] as List? ?? []).map((e) {
        final m = HomeMiniProduct.fromJson(e as Map<String, dynamic>);
        final dynamic p = productById[m.productId];
        if (p == null) return m;
        final count = p.itemCount;
        if (count is! int || count <= 0 || m.itemCount > 0) return m;
        return m.copyWith(itemCount: count);
      }).toList();
    }

    final paginationJson = json['pagination'] is Map
        ? Map<String, dynamic>.from(json['pagination'] as Map)
        : const <String, dynamic>{};

    return HomeData(
      latestOrder: latest is Map<String, dynamic>
          ? LatestOrder.fromJson(latest)
          : null,
      banners: (json['banners'] as List? ?? [])
          .map((e) => BroadCast.fromJson(e as Map<String, dynamic>))
          .toList(),
      categories: (json['categories'] as List? ?? [])
          .map((e) => HomeCategory.fromJson(e as Map<String, dynamic>))
          .toList(),
      categoryWise: categoryWise,
      trending: trending,
      bestSellers: bestSellers,
      smallPrices: mini('smallPrices'),
      recommended: mini('recommendedForYou'),
      newArrivals: mini('newArrivals'),
      products: mini('products'),
      feedPagination: HomePagination.fromJson(paginationJson),
      rmcListings: RmcListingsPage.fromData(rmcMap(json['rmcListings'])),
    );
  }

  @override
  List<Object?> get props => [
    latestOrder,
    banners,
    categories,
    categoryWise,
    trending,
    bestSellers,
    smallPrices,
    recommended,
    newArrivals,
    products,
    feedPagination,
    rmcListings,
  ];
}

class HomeMiniProduct extends Equatable {
  final String productId;
  final String name;
  final String image;
  final String categoryName;
  final double sellingPrice;
  final double mrp;
  final int stockQuantity;
  final bool isOutOfStock;
  final int itemCount;

  const HomeMiniProduct({
    required this.productId,
    required this.name,
    required this.image,
    required this.categoryName,
    required this.sellingPrice,
    required this.mrp,
    required this.stockQuantity,
    this.isOutOfStock = false,
    this.itemCount = 0,
  });

  int get discountPercent {
    if (mrp <= 0 || sellingPrice <= 0 || sellingPrice >= mrp) return 0;
    return (((mrp - sellingPrice) / mrp) * 100).round();
  }

  factory HomeMiniProduct.fromJson(Map<String, dynamic> json) {
    return HomeMiniProduct(
      productId: json['productId']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      image: (json['image'] ?? json['thumbnail'] ?? '').toString(),
      categoryName: json['categoryName']?.toString() ?? '',
      sellingPrice: _parseDouble(json['sellingPrice']),
      mrp: _parseDouble(json['mrp']),
      stockQuantity: _readStock(json) ?? 0,
      isOutOfStock: _isOutOfStock(json),
      itemCount: _parseInt(json['itemCount']),
    );
  }

  HomeMiniProduct copyWith({
    String? productId,
    String? name,
    String? image,
    String? categoryName,
    double? sellingPrice,
    double? mrp,
    int? stockQuantity,
    bool? isOutOfStock,
    int? itemCount,
  }) {
    return HomeMiniProduct(
      productId: productId ?? this.productId,
      name: name ?? this.name,
      image: image ?? this.image,
      categoryName: categoryName ?? this.categoryName,
      sellingPrice: sellingPrice ?? this.sellingPrice,
      mrp: mrp ?? this.mrp,
      stockQuantity: stockQuantity ?? this.stockQuantity,
      isOutOfStock: isOutOfStock ?? this.isOutOfStock,
      itemCount: itemCount ?? this.itemCount,
    );
  }

  @override
  List<Object?> get props => [
    productId,
    name,
    image,
    categoryName,
    sellingPrice,
    mrp,
    stockQuantity,
    isOutOfStock,
    itemCount,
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
  final bool isOutOfStock;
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
    this.isOutOfStock = false,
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
      stockQuantity: _readStock(json) ?? 0,
      isOutOfStock: _isOutOfStock(json),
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
    isOutOfStock,
    color,
    backgroundColor,
    textColor,
    colors,
  ];
}

int? _readStock(Map<String, dynamic> json) {
  for (final key in const [
    'stockQuantity',
    'stock',
    'availableStock',
    'availableQuantity',
  ]) {
    if (json.containsKey(key) && json[key] != null) {
      return _parseInt(json[key]);
    }
  }
  return null;
}

bool _hasStockSignal(Map<String, dynamic> json) {
  if (_readStock(json) != null) return true;
  if (json['isOutOfStock'] is bool || json['outOfStock'] is bool) return true;
  if (json['inStock'] is bool || json['isInStock'] is bool) return true;
  final status =
      (json['stockStatus'] ?? json['availability'])?.toString().trim() ?? '';
  return status.isNotEmpty;
}

bool _isOutOfStock(Map<String, dynamic> json) {
  final flag = json['isOutOfStock'] ?? json['outOfStock'];
  if (flag is bool) return flag;
  if (json['inStock'] == false || json['isInStock'] == false) return true;
  final status =
      (json['stockStatus'] ?? json['availability'])
          ?.toString()
          .toLowerCase()
          .replaceAll('_', ' ')
          .replaceAll('-', ' ') ??
      '';
  if (status.contains('out of stock') || status == 'unavailable') return true;
  final stock = _readStock(json);
  if (stock == null) return false;
  return stock <= 0;
}

int _parseInt(dynamic value) {
  if (value is int) return value;
  if (value is double) return value.toInt();
  if (value is bool) return value ? 1 : 0;
  return int.tryParse(value?.toString() ?? '') ?? 0;
}

double _parseDouble(dynamic value) {
  if (value is double) return value;
  if (value is int) return value.toDouble();
  return double.tryParse(value?.toString() ?? '') ?? 0.0;
}
