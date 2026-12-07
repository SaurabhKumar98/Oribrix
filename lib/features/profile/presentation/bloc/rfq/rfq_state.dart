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
  final String notes;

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

  final RfqHistory? rfqDetail;
  final bool rfqDetailLoading;
  final String rfqDetailError;

  final bool isUpdating;
  final bool updateSuccess;

  final int page;
  final bool hasMore;
  final bool isPaginationLoading;
  final bool hasOpenQuotation;
  final bool rfqDeleted;

  const RfqState({
    this.categories = const [],
    this.selectedCategoryId = '',
    this.subCategories = const [],
    this.selectedProduct,
    this.quantity = '',
    this.needBy,
    this.addressId = '',
    this.deliverTo = '',
    this.notes = '',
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

    this.rfqDetail,
    this.rfqDetailLoading = false,
    this.rfqDetailError = '',

    this.isUpdating = false,
    this.updateSuccess = false,

    this.page = 1,
    this.hasMore = true,
    this.isPaginationLoading = false,
    this.hasOpenQuotation = false,
    this.rfqDeleted = false,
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
    String? notes,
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

    RfqHistory? rfqDetail,
    bool clearRfqDetail = false,
    bool? rfqDetailLoading,
    String? rfqDetailError,

    bool? isUpdating,
    bool? updateSuccess,

    int? page,
    bool? hasMore,
    bool? isPaginationLoading,
    bool? hasOpenQuotation,
    bool? rfqDeleted,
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
      notes: notes ?? this.notes,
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

      rfqDetail: clearRfqDetail ? null : rfqDetail ?? this.rfqDetail,
      rfqDetailLoading: rfqDetailLoading ?? this.rfqDetailLoading,
      rfqDetailError: rfqDetailError ?? this.rfqDetailError,

      isUpdating: isUpdating ?? this.isUpdating,
      updateSuccess: updateSuccess ?? this.updateSuccess,

      page: page ?? this.page,
      hasMore: hasMore ?? this.hasMore,
      isPaginationLoading: isPaginationLoading ?? this.isPaginationLoading,
      hasOpenQuotation: hasOpenQuotation ?? this.hasOpenQuotation,
      rfqDeleted: rfqDeleted ?? this.rfqDeleted,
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
    notes,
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

    rfqDetail,
    rfqDetailLoading,
    rfqDetailError,
    isUpdating,
    updateSuccess,

    page,
    hasMore,
    isPaginationLoading,
    hasOpenQuotation,
    rfqDeleted,
  ];
}
