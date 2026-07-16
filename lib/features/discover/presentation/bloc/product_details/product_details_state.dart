import 'package:equatable/equatable.dart';
import 'package:housizy/features/discover/domain/models/product_details/product_details_model.dart';

class ProductDetailsState extends Equatable {
  final bool loading;
  final ProductDetailsModel? product;
  final int quantity;
  final bool cartLoading;
  final int selectedImage;
  final int selectedTab;
  final String? errorMessage;

  const ProductDetailsState({
    this.loading = false,
    this.product,
    this.quantity = 0,
    this.cartLoading = false,
    this.selectedImage = 0,
    this.selectedTab = 0,
    this.errorMessage,
  });

  ProductDetailsState copyWith({
    bool? loading,
    ProductDetailsModel? product,
    int? quantity,
    bool? cartLoading,
    int? selectedImage,
    int? selectedTab,
    String? errorMessage,
    bool clearError = false,
  }) {
    return ProductDetailsState(
      loading: loading ?? this.loading,
      product: product ?? this.product,
      quantity: quantity ?? this.quantity,
      cartLoading: cartLoading ?? this.cartLoading,
      selectedImage: selectedImage ?? this.selectedImage,
      selectedTab: selectedTab ?? this.selectedTab,
      errorMessage:
          clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
        loading,
        product,
        quantity,
        cartLoading,
        selectedImage,
        selectedTab,
        errorMessage,
      ];
}