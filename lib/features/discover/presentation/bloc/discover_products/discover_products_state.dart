import 'package:equatable/equatable.dart';
import 'package:housizy/features/discover/domain/models/discover_products/discover_product_model.dart';
import 'package:housizy/features/discover/domain/models/discover_products/discover_subcategory_model.dart';

class DiscoverProductsState extends Equatable {
  final bool loadingSubCategories;
  final bool loadingProducts;
  final String? errorMessage;
  final List<DiscoverSubCategoryModel> subCategories;
  final List<DiscoverProductModel> products;
  final int selectedSubCategoryIndex;
  const DiscoverProductsState({
    this.loadingProducts = false,
    this.loadingSubCategories = false,
    this.subCategories = const [],
    this.products = const [],
    this.errorMessage,
    this.selectedSubCategoryIndex = -1,
  });
  DiscoverProductsState copyWith({
    bool? loadingProducts,
    bool? loadingSubCategories,
    List<DiscoverSubCategoryModel>? subCategories,
    List<DiscoverProductModel>? products,
    String? errorMessage,
    int? selectedSubCategoryIndex,
  }) {
    return DiscoverProductsState(
      loadingProducts: loadingProducts ?? this.loadingProducts,
      loadingSubCategories: loadingSubCategories ?? this.loadingSubCategories,
      subCategories: subCategories ?? this.subCategories,
      products: products ?? this.products,
      errorMessage: errorMessage,
      selectedSubCategoryIndex:
          selectedSubCategoryIndex ?? this.selectedSubCategoryIndex,
    );
  }

  @override
  List<Object?> get props => [
    loadingProducts,
    loadingSubCategories,
    subCategories,
    products,
    selectedSubCategoryIndex,
    errorMessage,
  ];
}
