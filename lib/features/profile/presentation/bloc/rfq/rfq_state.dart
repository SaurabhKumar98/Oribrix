import 'package:equatable/equatable.dart';
import 'package:housizy/features/profile/domain/models/rfq/rfq_added_item_model.dart';
import 'package:housizy/features/profile/domain/models/rfq/rfq_category_response_model.dart';
import 'package:housizy/features/profile/domain/models/rfq/rfq_sub_category_response_model.dart';

class RfqState extends Equatable {
  final List<RfqCategory> categories;
  final String selectedCategoryId;
  final List<RFQSubCategory> subCategories;
  final RFQSubCategory? selectedProduct;

  final String quantity;
  final String needBy;

  final String addressId;
  final String deliverTo;

  final List<RfqAddedItem> addedItems;

  final bool loading;
  final bool categoriesLoading;
  final bool subCategoriesLoading;

  const RfqState({
    this.categories = const [],
    this.selectedCategoryId = '',
    this.subCategories = const [],
    this.selectedProduct,
    this.quantity = '',
    this.needBy = '',
    this.addressId = '6a71e1b8c5698abc6e430b43',
    this.deliverTo = 'Site B-12 · Whitefield · 560066',
    this.addedItems = const [],
    this.loading = false,
    this.categoriesLoading = false,
    this.subCategoriesLoading = false,
  });

  RfqState copyWith({
    List<RfqCategory>? categories,
    String? selectedCategoryId,
    List<RFQSubCategory>? subCategories,
    RFQSubCategory? selectedProduct,
    String? quantity,
    String? needBy,
    String? addressId,
    String? deliverTo,
    List<RfqAddedItem>? addedItems,
    bool? loading,
    bool? categoriesLoading,
    bool? subCategoriesLoading,
    bool clearSelectedProduct = false,
  }) {
    return RfqState(
      categories: categories ?? this.categories,
      selectedCategoryId: selectedCategoryId ?? this.selectedCategoryId,
      subCategories: subCategories ?? this.subCategories,
      selectedProduct: clearSelectedProduct
          ? null
          : selectedProduct ?? this.selectedProduct,
      quantity: quantity ?? this.quantity,
      needBy: needBy ?? this.needBy,
      addressId: addressId ?? this.addressId,
      deliverTo: deliverTo ?? this.deliverTo,
      addedItems: addedItems ?? this.addedItems,
      loading: loading ?? this.loading,
      categoriesLoading: categoriesLoading ?? this.categoriesLoading,
      subCategoriesLoading: subCategoriesLoading ?? this.subCategoriesLoading,
    );
  }

  @override
  List<Object?> get props => [
    categories,
    selectedCategoryId,
    subCategories,
    selectedProduct,
    quantity,
    needBy,
    addressId,
    deliverTo,
    addedItems,
    loading,
    categoriesLoading,
    subCategoriesLoading,
  ];
}
