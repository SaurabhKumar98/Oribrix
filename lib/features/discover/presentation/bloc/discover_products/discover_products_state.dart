import 'package:equatable/equatable.dart';
import 'package:housizy/features/discover/domain/models/discover_products/discover_product_model.dart';
import 'package:housizy/features/discover/domain/models/discover_products/discover_product_response_model.dart';
import 'package:housizy/features/discover/domain/models/discover_products/discover_subcategory_model.dart';

class DiscoverProductsState extends Equatable {
  final bool loadingSubCategories;
  final bool loadingProducts;
  final String? errorMessage;

  final List<DiscoverSubCategoryModel> subCategories;
  final List<DiscoverProductModel> products;
  final List<BrandModel> brands;

  final int selectedSubCategoryIndex;

  // Pagination
  final int productsPage;
  final bool productsHasMore;
  final bool productsPaginationLoading;

  final int subCategoriesPage;
  final bool subCategoriesHasMore;
  final bool subCategoriesPaginationLoading;

  const DiscoverProductsState({
    this.loadingSubCategories = false,
    this.loadingProducts = false,
    this.errorMessage,
    this.subCategories = const [],
    this.products = const [],
    this.brands = const [],
    this.selectedSubCategoryIndex = -1,

    this.productsPage = 1,
    this.productsHasMore = true,
    this.productsPaginationLoading = false,

    this.subCategoriesPage = 1,
    this.subCategoriesHasMore = true,
    this.subCategoriesPaginationLoading = false,
  });

  DiscoverProductsState copyWith({
    bool? loadingSubCategories,
    bool? loadingProducts,
    String? errorMessage,

    List<DiscoverSubCategoryModel>? subCategories,
    List<DiscoverProductModel>? products,
    List<BrandModel>? brands,

    int? selectedSubCategoryIndex,

    // Pagination
    int? productsPage,
    bool? productsHasMore,
    bool? productsPaginationLoading,

    int? subCategoriesPage,
    bool? subCategoriesHasMore,
    bool? subCategoriesPaginationLoading,
  }) {
    return DiscoverProductsState(
      loadingSubCategories: loadingSubCategories ?? this.loadingSubCategories,
      loadingProducts: loadingProducts ?? this.loadingProducts,
      errorMessage: errorMessage,
      subCategories: subCategories ?? this.subCategories,
      products: products ?? this.products,
      brands: brands ?? this.brands,
      selectedSubCategoryIndex:
          selectedSubCategoryIndex ?? this.selectedSubCategoryIndex,

      productsPage: productsPage ?? this.productsPage,
      productsHasMore: productsHasMore ?? this.productsHasMore,
      productsPaginationLoading:
          productsPaginationLoading ?? this.productsPaginationLoading,

      subCategoriesPage: subCategoriesPage ?? this.subCategoriesPage,
      subCategoriesHasMore: subCategoriesHasMore ?? this.subCategoriesHasMore,
      subCategoriesPaginationLoading:
          subCategoriesPaginationLoading ?? this.subCategoriesPaginationLoading,
    );
  }

  @override
  List<Object?> get props => [
    loadingSubCategories,
    loadingProducts,
    errorMessage,
    subCategories,
    products,
    brands,
    selectedSubCategoryIndex,

    productsPage,
    productsHasMore,
    productsPaginationLoading,

    subCategoriesPage,
    subCategoriesHasMore,
    subCategoriesPaginationLoading,
  ];
}
