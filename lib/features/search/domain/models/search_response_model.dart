import 'package:equatable/equatable.dart';
import 'package:housizy/features/discover/domain/models/discover_products/discover_product_model.dart';
import 'package:housizy/features/rmc/domain/models/rmc_listing.dart';
import 'package:housizy/features/rmc/domain/models/rmc_pagination.dart';
import 'package:housizy/features/rmc/domain/rmc_json.dart';

class SearchResponseModel extends Equatable {
  final bool success;
  final String message;
  final SearchDataModel? data;

  const SearchResponseModel({
    required this.success,
    required this.message,
    this.data,
  });

  factory SearchResponseModel.fromJson(Map<String, dynamic> json) {
    return SearchResponseModel(
      success: json['success'] == true,
      message: json['message']?.toString() ?? '',
      data: json['data'] is Map<String, dynamic>
          ? SearchDataModel.fromJson(json['data'] as Map<String, dynamic>)
          : null,
    );
  }

  @override
  List<Object?> get props => [success, message, data];
}

class SearchDataModel extends Equatable {
  final List<String> recentSearches;
  final List<DiscoverProductModel> products;
  final String? lastSearch;
  final List<DiscoverProductModel> lastSearchProducts;
  final RmcPagination pagination;
  final RmcListingsPage rmcListings;

  const SearchDataModel({
    this.recentSearches = const [],
    this.products = const [],
    this.lastSearch,
    this.lastSearchProducts = const [],
    this.pagination = const RmcPagination(),
    this.rmcListings = RmcListingsPage.empty,
  });

  factory SearchDataModel.fromJson(Map<String, dynamic> json) {
    return SearchDataModel(
      recentSearches:
          (json['recentSearches'] as List?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],

      products:
          (json['products'] as List?)
              ?.whereType<Map<String, dynamic>>()
              .map(DiscoverProductModel.fromJson)
              .toList() ??
          const [],

      lastSearch: json['lastSearch']?.toString(),

      lastSearchProducts:
          (json['lastSearchProducts'] as List?)
              ?.whereType<Map<String, dynamic>>()
              .map(DiscoverProductModel.fromJson)
              .toList() ??
          const [],

      pagination: RmcPagination.fromJson(
        json['pagination'] is Map
            ? Map<String, dynamic>.from(json['pagination'] as Map)
            : null,
      ),

      rmcListings: RmcListingsPage.fromData(rmcMap(json['rmcListings'])),
    );
  }

  @override
  List<Object?> get props => [
    recentSearches,
    products,
    lastSearch,
    lastSearchProducts,
    pagination,
    rmcListings,
  ];
}
