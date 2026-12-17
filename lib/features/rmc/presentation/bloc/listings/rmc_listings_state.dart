import 'package:equatable/equatable.dart';
import 'package:housizy/features/rmc/domain/models/rmc_listing.dart';

class RmcListingsState extends Equatable {
  final bool isLoading;
  final bool isRefreshing;
  final bool isPaginationLoading;
  final List<RmcListing> listings;
  final List<String> categories;
  final String? selectedCategory;
  final int page;
  final bool hasMore;
  final String errorMessage;

  const RmcListingsState({
    this.isLoading = false,
    this.isRefreshing = false,
    this.isPaginationLoading = false,
    this.listings = const [],
    this.categories = const [],
    this.selectedCategory,
    this.page = 1,
    this.hasMore = false,
    this.errorMessage = '',
  });

  RmcListingsState copyWith({
    bool? isLoading,
    bool? isRefreshing,
    bool? isPaginationLoading,
    List<RmcListing>? listings,
    List<String>? categories,
    String? selectedCategory,
    bool clearCategory = false,
    int? page,
    bool? hasMore,
    String? errorMessage,
    bool clearError = false,
  }) {
    return RmcListingsState(
      isLoading: isLoading ?? this.isLoading,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      isPaginationLoading: isPaginationLoading ?? this.isPaginationLoading,
      listings: listings ?? this.listings,
      categories: categories ?? this.categories,
      selectedCategory: clearCategory
          ? null
          : (selectedCategory ?? this.selectedCategory),
      page: page ?? this.page,
      hasMore: hasMore ?? this.hasMore,
      errorMessage: clearError ? '' : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
    isLoading,
    isRefreshing,
    isPaginationLoading,
    listings,
    categories,
    selectedCategory,
    page,
    hasMore,
    errorMessage,
  ];
}
