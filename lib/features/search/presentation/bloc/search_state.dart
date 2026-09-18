import 'package:equatable/equatable.dart';
import 'package:housizy/features/discover/domain/models/discover_products/discover_product_model.dart';

class SearchState extends Equatable {
  final bool loading;
  final bool searching;
  final bool clearingHistory;
  final String? errorMessage;

  final List<String> recentSearches;
  final List<DiscoverProductModel> products;

  final String? lastSearch;
  final List<DiscoverProductModel> lastSearchProducts;

  const SearchState({
    this.loading = false,
    this.searching = false,
    this.clearingHistory = false,
    this.errorMessage,
    this.recentSearches = const [],
    this.products = const [],
    this.lastSearch,
    this.lastSearchProducts = const [],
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
  ];
}
