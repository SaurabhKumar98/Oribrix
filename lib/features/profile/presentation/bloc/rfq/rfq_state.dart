import 'package:equatable/equatable.dart';
import 'package:file_picker/file_picker.dart';
import 'package:housizy/features/profile/domain/models/rfq/rfq_added_item_model.dart';
import 'package:housizy/features/profile/domain/models/rfq/rfq_category_response_model.dart';
import 'package:housizy/features/profile/domain/models/rfq/rfq_history_response_model.dart';
import 'package:housizy/features/profile/domain/models/rfq/rfq_sub_category_response_model.dart';

class RfqState extends Equatable {
  final List<RfqCategory> categories;
  final String selectedCategoryId;
  final List<RFQSubCategory> subCategories;
  final RFQSubCategory? selectedProduct;

  final String quantity;
  final DateTime? needBy;

  final String addressId;
  final String deliverTo;

  final List<RfqAddedItem> addedItems;

  final PlatformFile? selectedDocument;

  final bool loading;
  final bool isOrderPlacing;
  final bool isPlaceOrderSuccess;
  final bool categoriesLoading;
  final bool subCategoriesLoading;

  final bool submitSuccess;
  final String errorMessage;
  final String successMessage;

  final List<RfqHistory> rfqHistory;
  final bool rfqHistoryLoading;
  final String rfqHistoryError;

  final int page;
  final bool hasMore;
  final bool isPaginationLoading;

  const RfqState({
    this.categories = const [],
    this.selectedCategoryId = '',
    this.subCategories = const [],
    this.selectedProduct,
    this.quantity = '',
    this.needBy,
    this.addressId = '',
    this.deliverTo = '',
    this.addedItems = const [],
    this.selectedDocument,
    this.loading = false,
    this.isOrderPlacing = false,
    this.isPlaceOrderSuccess = false,
    this.categoriesLoading = false,
    this.subCategoriesLoading = false,

    this.submitSuccess = false,
    this.successMessage = "",
    this.errorMessage = "",

    this.rfqHistory = const [],
    this.rfqHistoryLoading = false,
    this.rfqHistoryError = '',

    this.page = 1,
    this.hasMore = true,
    this.isPaginationLoading = false,
  });

  RfqState copyWith({
    List<RfqCategory>? categories,
    String? selectedCategoryId,
    List<RFQSubCategory>? subCategories,
    RFQSubCategory? selectedProduct,
    String? quantity,
    DateTime? needBy,
    bool clearNeedBy = false,
    String? addressId,
    String? deliverTo,
    List<RfqAddedItem>? addedItems,
    PlatformFile? selectedDocument,
    bool clearSelectedDocument = false,
    bool? loading,
    bool? isOrderPlacing,
    bool? isPlaceOrderSuccess,
    bool? categoriesLoading,
    bool? subCategoriesLoading,
    bool clearSelectedProduct = false,

    bool? submitSuccess,
    String? errorMessage,
    String? successMessage,

    List<RfqHistory>? rfqHistory,
    bool? rfqHistoryLoading,
    String? rfqHistoryError,

    int? page,
    bool? hasMore,
    bool? isPaginationLoading,
  }) {
    return RfqState(
      categories: categories ?? this.categories,
      selectedCategoryId: selectedCategoryId ?? this.selectedCategoryId,
      subCategories: subCategories ?? this.subCategories,
      selectedProduct: clearSelectedProduct
          ? null
          : selectedProduct ?? this.selectedProduct,
      quantity: quantity ?? this.quantity,
      needBy: clearNeedBy ? null : needBy ?? this.needBy,

      addressId: addressId ?? this.addressId,
      deliverTo: deliverTo ?? this.deliverTo,
      addedItems: addedItems ?? this.addedItems,
      selectedDocument: clearSelectedDocument
          ? null
          : selectedDocument ?? this.selectedDocument,
      loading: loading ?? this.loading,
      isOrderPlacing: isOrderPlacing ?? this.isOrderPlacing,
      isPlaceOrderSuccess: isPlaceOrderSuccess ?? this.isPlaceOrderSuccess,
      categoriesLoading: categoriesLoading ?? this.categoriesLoading,
      subCategoriesLoading: subCategoriesLoading ?? this.subCategoriesLoading,

      submitSuccess: submitSuccess ?? this.submitSuccess,
      successMessage: successMessage ?? this.successMessage,
      errorMessage: errorMessage ?? this.errorMessage,

      rfqHistory: rfqHistory ?? this.rfqHistory,

      rfqHistoryLoading: rfqHistoryLoading ?? this.rfqHistoryLoading,

      rfqHistoryError: rfqHistoryError ?? this.rfqHistoryError,

      page: page ?? this.page,
      hasMore: hasMore ?? this.hasMore,
      isPaginationLoading: isPaginationLoading ?? this.isPaginationLoading,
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
    selectedDocument,
    loading,
    isOrderPlacing,
    isPlaceOrderSuccess,
    categoriesLoading,
    subCategoriesLoading,

    submitSuccess,
    successMessage,
    errorMessage,

    rfqHistory,
    rfqHistoryLoading,
    rfqHistoryError,

    page,
    hasMore,
    isPaginationLoading,
  ];
}
