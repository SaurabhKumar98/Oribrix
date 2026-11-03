import 'package:equatable/equatable.dart';
import 'package:housizy/features/discover/domain/models/discover/discover_response_model.dart';
import 'package:housizy/features/discover/domain/models/discover_products/discover_product_model.dart';
import 'package:housizy/features/discover/domain/models/discover_products/discover_product_response_model.dart';

enum DiscoverStatus { initial, loading, success, failure }

enum DiscoverSearchStatus { idle, searching }

class DiscoverState extends Equatable {
  final DiscoverStatus status;
  final String? errorMessage;
  final DiscoverSearchStatus searchStatus;

  final List<DiscoverCategoryModel> categories;

  final int selectedIndex;

  final String searchQuery;

  final bool leftHasMore;
  final bool leftPaginationLoading;
  final int leftPage;

  final bool rightLoading;

  final List<DiscoverProductModel> rightItems;

  final int rightSelectedIndex;

  final String? rightCategoryId;

  final bool rightHasMore;
  final bool rightPaginationLoading;
  final int rightPage;
  final List<BrandModel> brands;

  /// Bumped on each fetch so refresh listeners always get a new state.
  final int revision;

  const DiscoverState({
    this.status = DiscoverStatus.initial,
    this.searchStatus = DiscoverSearchStatus.idle,
    this.errorMessage,
    this.categories = const [],
    this.selectedIndex = -1,
    this.searchQuery = '',
    this.leftHasMore = true,
    this.leftPaginationLoading = false,
    this.leftPage = 1,
    this.brands = const [],
    this.rightLoading = false,
    this.rightItems = const [],
    this.rightSelectedIndex = -1,
    this.rightCategoryId,
    this.rightHasMore = true,
    this.rightPaginationLoading = false,
    this.rightPage = 1,
    this.revision = 0,
  });

  DiscoverCategoryModel? get selectedCategory {
    if (categories.isEmpty ||
        selectedIndex < 0 ||
        selectedIndex >= categories.length) {
      return null;
    }

    return categories[selectedIndex];
  }

  DiscoverProductModel? get selectedRightItem {
    if (rightItems.isEmpty ||
        rightSelectedIndex < 0 ||
        rightSelectedIndex >= rightItems.length) {
      return null;
    }

    return rightItems[rightSelectedIndex];
  }

  DiscoverState copyWith({
    DiscoverStatus? status,
    DiscoverSearchStatus? searchStatus,
    String? errorMessage,

    List<DiscoverCategoryModel>? categories,
    int? selectedIndex,
    String? searchQuery,
    bool? leftHasMore,
    bool? leftPaginationLoading,
    int? leftPage,

    bool? rightLoading,
    List<DiscoverProductModel>? rightItems,
    int? rightSelectedIndex,
    String? rightCategoryId,
    bool? rightHasMore,
    bool? rightPaginationLoading,
    int? rightPage,
    List<BrandModel>? brands,
    int? revision,
  }) {
    return DiscoverState(
      status: status ?? this.status,
      searchStatus: searchStatus ?? this.searchStatus,
      errorMessage: errorMessage ?? this.errorMessage,

      // LEFT
      categories: categories ?? this.categories,
      selectedIndex: selectedIndex ?? this.selectedIndex,
      searchQuery: searchQuery ?? this.searchQuery,
      leftHasMore: leftHasMore ?? this.leftHasMore,
      leftPaginationLoading:
          leftPaginationLoading ?? this.leftPaginationLoading,
      leftPage: leftPage ?? this.leftPage,
      brands: brands ?? this.brands,
      // RIGHT
      rightLoading: rightLoading ?? this.rightLoading,
      rightItems: rightItems ?? this.rightItems,
      rightSelectedIndex: rightSelectedIndex ?? this.rightSelectedIndex,
      rightCategoryId: rightCategoryId ?? this.rightCategoryId,
      rightHasMore: rightHasMore ?? this.rightHasMore,
      rightPaginationLoading:
          rightPaginationLoading ?? this.rightPaginationLoading,
      rightPage: rightPage ?? this.rightPage,
      revision: revision ?? this.revision,
    );
  }

  @override
  List<Object?> get props => [
    status,
    searchStatus,
    errorMessage,

    // LEFT
    categories,
    selectedIndex,
    searchQuery,
    leftHasMore,
    leftPaginationLoading,
    leftPage,

    // RIGHT
    rightLoading,
    rightItems,
    rightSelectedIndex,
    rightCategoryId,
    rightHasMore,
    rightPaginationLoading,
    rightPage,
    brands,
    revision,
  ];
}
