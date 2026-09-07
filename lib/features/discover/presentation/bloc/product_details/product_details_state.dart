import 'package:equatable/equatable.dart';
import 'package:housizy/features/discover/domain/models/discover_products/discover_product_model.dart';
import 'package:housizy/features/discover/domain/models/product_details/product_details_response_model.dart';
import 'package:housizy/features/discover/domain/models/product_details/product_ratings_response_model.dart';

class ProductDetailsState extends Equatable {
  final bool loading;
  final bool cartLoading;
  final bool reviewsLoading;
  final bool brandWiseProductsLoading;

  final String productId;

  final ProductDetailsModel? product;

  final List<ProductReviewModel> reviews;

  final List<DiscoverProductModel> brandWiseProductsData;

  final String searchQuery;

  final int selectedImage;
  final int selectedTab;

  final String? errorMessage;

  // Pagination
  final int page;
  final bool hasMore;
  final bool isPaginationLoading;

  final int brandWiseProductsPage;
  final bool hasbrandWiseProductsMore;
  final bool isBrandWiseProductsPaginationLoading;

  const ProductDetailsState({
    this.loading = false,
    this.cartLoading = false,
    this.reviewsLoading = false,
    this.brandWiseProductsLoading = false,
    this.productId = "",
    this.product,
    this.reviews = const [],
    this.brandWiseProductsData = const [],
    this.searchQuery = "",
    this.selectedImage = 0,
    this.selectedTab = 0,
    this.errorMessage,

    //pagination
    this.page = 1,
    this.hasMore = true,
    this.isPaginationLoading = false,

    this.brandWiseProductsPage = 1,
    this.hasbrandWiseProductsMore = true,
    this.isBrandWiseProductsPaginationLoading = false,
  });

  ProductDetailsState copyWith({
    String? productId,
    bool? loading,
    bool? cartLoading,
    bool? brandWiseProductsLoading,
    ProductDetailsModel? product,
    bool? reviewsLoading,
    List<ProductReviewModel>? reviews,
    List<DiscoverProductModel>? brandWiseProductData,
    String? searchQuery,
    int? selectedImage,
    int? selectedTab,
    String? errorMessage,
    bool clearError = false,

    // Brand-wise products
    bool clearBrandWiseProducts = false,

    // Pagination
    int? page,
    bool? hasMore,
    bool? isPaginationLoading,

    int? brandWiseProductsPage,
    bool? hasbrandWiseProductsMore,
    bool? isBrandWiseProductsPaginationLoading,
  }) {
    return ProductDetailsState(
      productId: productId ?? this.productId,
      loading: loading ?? this.loading,
      cartLoading: cartLoading ?? this.cartLoading,
      brandWiseProductsLoading:
          brandWiseProductsLoading ?? this.brandWiseProductsLoading,
      product: product ?? this.product,
      reviewsLoading: reviewsLoading ?? this.reviewsLoading,
      reviews: reviews ?? this.reviews,

      brandWiseProductsData: clearBrandWiseProducts
          ? const []
          : brandWiseProductData ?? this.brandWiseProductsData,

      searchQuery: searchQuery ?? this.searchQuery,
      selectedImage: selectedImage ?? this.selectedImage,
      selectedTab: selectedTab ?? this.selectedTab,

      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),

      page: page ?? this.page,
      hasMore: hasMore ?? this.hasMore,
      isPaginationLoading: isPaginationLoading ?? this.isPaginationLoading,

      brandWiseProductsPage:
          brandWiseProductsPage ?? this.brandWiseProductsPage,

      hasbrandWiseProductsMore:
          hasbrandWiseProductsMore ?? this.hasbrandWiseProductsMore,

      isBrandWiseProductsPaginationLoading:
          isBrandWiseProductsPaginationLoading ??
          this.isBrandWiseProductsPaginationLoading,
    );
  }

  int get cartCount => product?.cartCount ?? 0;

  int get itemCount => product?.itemCount ?? 0;

  double get sellingPrice => product?.sellingPrice ?? 0;

  double get mrp => product?.mrp ?? 0;

  bool get hasBulkPricing => product?.bulkPricing.isNotEmpty ?? false;

  @override
  List<Object?> get props => [
    productId,
    loading,
    cartLoading,
    reviewsLoading,
    brandWiseProductsLoading,
    product,
    reviews,
    brandWiseProductsData,
    searchQuery,
    selectedImage,
    selectedTab,
    errorMessage,

    page,
    hasMore,
    isPaginationLoading,

    brandWiseProductsPage,
    hasbrandWiseProductsMore,
    isBrandWiseProductsPaginationLoading,
  ];
}
