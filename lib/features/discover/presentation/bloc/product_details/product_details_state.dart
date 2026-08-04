import 'package:equatable/equatable.dart';
import 'package:housizy/features/discover/domain/models/product_details/product_details_model.dart';

class ProductDetailsState extends Equatable {
  final bool loading;
  final bool cartLoading;

  final String productId;

  final ProductDetailsModel? product;

  final int selectedImage;
  final int selectedTab;

  final String? errorMessage;

  const ProductDetailsState({
    this.loading = false,
    this.cartLoading = false,
    this.productId = "",
    this.product,
    this.selectedImage = 0,
    this.selectedTab = 0,
    this.errorMessage,
  });

  ProductDetailsState copyWith({
    String? productId,
    bool? loading,
    bool? cartLoading,
    ProductDetailsModel? product,
    int? selectedImage,
    int? selectedTab,
    String? errorMessage,
    bool clearError = false,
  }) {
    return ProductDetailsState(
      productId: productId ?? this.productId,
      loading: loading ?? this.loading,
      cartLoading: cartLoading ?? this.cartLoading,
      product: product ?? this.product,
      selectedImage: selectedImage ?? this.selectedImage,
      selectedTab: selectedTab ?? this.selectedTab,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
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
    product,
    selectedImage,
    selectedTab,
    errorMessage,
  ];
}
