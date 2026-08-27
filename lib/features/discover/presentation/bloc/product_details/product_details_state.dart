import 'package:equatable/equatable.dart';
import 'package:housizy/features/discover/domain/models/product_details/product_details_response_model.dart';
import 'package:housizy/features/discover/domain/models/product_details/product_ratings_response_model.dart';

class ProductDetailsState extends Equatable {
  final bool loading;
  final bool cartLoading;
  final bool reviewsLoading;

  final String productId;

  final ProductDetailsModel? product;

  final List<ProductReviewModel> reviews;

  final int selectedImage;
  final int selectedTab;

  final String? errorMessage;

  // Pagination
  final int page;
  final bool hasMore;
  final bool isPaginationLoading;

  const ProductDetailsState({
    this.loading = false,
    this.cartLoading = false,
    this.reviewsLoading = false,
    this.productId = "",
    this.product,
    this.reviews = const [],
    this.selectedImage = 0,
    this.selectedTab = 0,
    this.errorMessage,

    //pagination
    this.page = 1,
    this.hasMore = true,
    this.isPaginationLoading = false,
  });

  ProductDetailsState copyWith({
    String? productId,
    bool? loading,
    bool? cartLoading,
    ProductDetailsModel? product,
    bool? reviewsLoading,
    List<ProductReviewModel>? reviews,
    int? selectedImage,
    int? selectedTab,
    String? errorMessage,
    bool clearError = false,

    // Pagination
    int? page,
    bool? hasMore,
    bool? isPaginationLoading,
  }) {
    return ProductDetailsState(
      productId: productId ?? this.productId,
      loading: loading ?? this.loading,
      cartLoading: cartLoading ?? this.cartLoading,
      product: product ?? this.product,
      reviewsLoading: reviewsLoading ?? this.reviewsLoading,
      reviews: reviews ?? this.reviews,
      selectedImage: selectedImage ?? this.selectedImage,
      selectedTab: selectedTab ?? this.selectedTab,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),

      page: page ?? this.page,
      hasMore: hasMore ?? this.hasMore,
      isPaginationLoading: isPaginationLoading ?? this.isPaginationLoading,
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
    product,
    reviews,
    selectedImage,
    selectedTab,
    errorMessage,

    page,
    hasMore,
    isPaginationLoading,
  ];
}
