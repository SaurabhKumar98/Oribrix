import 'package:equatable/equatable.dart';
import 'package:housizy/features/discover/domain/models/discover_products/discover_product_response_model.dart';
import 'package:housizy/features/discover/domain/models/discover_products/discover_subcategory_model.dart';

class DiscoverProductsState extends Equatable {
  final bool loadingSubCategories;
  final bool loadingProducts;
  final String? errorMessage;

  final List<DiscoverSubCategoryModel> subCategories;
  final List<DiscoverProductModel> products;

  final int selectedSubCategoryIndex;

  // Pagination
  final int page;
  final bool hasMore;
  final bool isPaginationLoading;

  const DiscoverProductsState({
    this.loadingSubCategories = false,
    this.loadingProducts = false,
    this.errorMessage,
    this.subCategories = const [],
    this.products = const [],
    this.selectedSubCategoryIndex = -1,

    this.page = 1,
    this.hasMore = true,
    this.isPaginationLoading = false,
  });

  DiscoverProductsState copyWith({
    bool? loadingSubCategories,
    bool? loadingProducts,
    String? errorMessage,

    List<DiscoverSubCategoryModel>? subCategories,
    List<DiscoverProductModel>? products,

    int? selectedSubCategoryIndex,

    // Pagination
    int? page,
    bool? hasMore,
    bool? isPaginationLoading,
  }) {
    return DiscoverProductsState(
      loadingSubCategories: loadingSubCategories ?? this.loadingSubCategories,

      loadingProducts: loadingProducts ?? this.loadingProducts,

      errorMessage: errorMessage,

      subCategories: subCategories ?? this.subCategories,

      products: products ?? this.products,

      selectedSubCategoryIndex:
          selectedSubCategoryIndex ?? this.selectedSubCategoryIndex,

      page: page ?? this.page,

      hasMore: hasMore ?? this.hasMore,

      isPaginationLoading: isPaginationLoading ?? this.isPaginationLoading,
    );
  }

  @override
  List<Object?> get props => [
    loadingSubCategories,
    loadingProducts,
    errorMessage,
    subCategories,
    products,
    selectedSubCategoryIndex,
    page,
    hasMore,
    isPaginationLoading,
  ];
}
