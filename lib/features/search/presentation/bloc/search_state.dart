import 'package:equatable/equatable.dart';
import 'package:housizy/features/discover/domain/models/discover_products/discover_product_model.dart';
import 'package:housizy/features/rmc/domain/models/rmc_listing.dart';
import 'package:housizy/features/rmc/domain/models/rmc_pagination.dart';

class SearchState extends Equatable {
  final bool loading;
  final bool searching;
  final bool clearingHistory;
  final String? errorMessage;

  final List<String> recentSearches;
  final List<DiscoverProductModel> products;

  final String? lastSearch;
  final List<DiscoverProductModel> lastSearchProducts;
  final String activeQuery;
  final RmcPagination productPagination;
  final bool isProductsLoadingMore;
  final List<RmcListing> rmcListings;
  final RmcPagination rmcPagination;
  final bool isRmcLoadingMore;

  const SearchState({
    this.loading = false,
    this.searching = false,
    this.clearingHistory = false,
    this.errorMessage,
    this.recentSearches = const [],
    this.products = const [],
    this.lastSearch,
    this.lastSearchProducts = const [],
    this.activeQuery = '',
    this.productPagination = const RmcPagination(),
    this.isProductsLoadingMore = false,
    this.rmcListings = const [],
    this.rmcPagination = const RmcPagination(),
    this.isRmcLoadingMore = false,
  });

  SearchState copyWith({
    bool? loading,
    bool? searching,
    bool? clearingHistory,
    String? errorMessage,
    bool clearError = false,
    List<String>? recentSearches,
    List<DiscoverProductModel>? products,
    String? lastSearch,
    List<DiscoverProductModel>? lastSearchProducts,
    bool clearLastSearch = false,
    String? activeQuery,
    RmcPagination? productPagination,
    bool? isProductsLoadingMore,
    List<RmcListing>? rmcListings,
    RmcPagination? rmcPagination,
    bool? isRmcLoadingMore,
  }) {
    return SearchState(
      loading: loading ?? this.loading,
      searching: searching ?? this.searching,
      clearingHistory: clearingHistory ?? this.clearingHistory,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
      recentSearches: recentSearches ?? this.recentSearches,
      products: products ?? this.products,
      lastSearch: clearLastSearch ? null : lastSearch ?? this.lastSearch,
      lastSearchProducts: lastSearchProducts ?? this.lastSearchProducts,
      activeQuery: activeQuery ?? this.activeQuery,
      productPagination: productPagination ?? this.productPagination,
      isProductsLoadingMore: isProductsLoadingMore ?? this.isProductsLoadingMore,
      rmcListings: rmcListings ?? this.rmcListings,
      rmcPagination: rmcPagination ?? this.rmcPagination,
      isRmcLoadingMore: isRmcLoadingMore ?? this.isRmcLoadingMore,
    );
  }

  @override
  List<Object?> get props => [
    loading,
    searching,
    clearingHistory,
    errorMessage,
    recentSearches,
    products,
    lastSearch,
    lastSearchProducts,
    activeQuery,
    productPagination,
    isProductsLoadingMore,
    rmcListings,
    rmcPagination,
    isRmcLoadingMore,
  ];
}
