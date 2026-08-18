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
  final String needBy;

  final String addressId;
  final String deliverTo;

  final List<RfqAddedItem> addedItems;

  final PlatformFile? selectedDocument;

  final bool loading;
  final bool categoriesLoading;
  final bool subCategoriesLoading;

  final bool submitSuccess;
  final String errorMessage;
  final String successMessage;

  final List<RfqHistory> rfqHistory;
  final bool rfqHistoryLoading;
  final String rfqHistoryError;

  final int rfqHistoryPage;
  final int rfqHistoryLimit;
  final int rfqHistoryTotal;
  final int rfqHistoryTotalPages;

  const RfqState({
    this.categories = const [],
    this.selectedCategoryId = '',
    this.subCategories = const [],
    this.selectedProduct,
    this.quantity = '',
    this.needBy = '',
    this.addressId = '',
    this.deliverTo = '',
    this.addedItems = const [],
    this.selectedDocument,
    this.loading = false,
    this.categoriesLoading = false,
    this.subCategoriesLoading = false,

    this.submitSuccess = false,
    this.successMessage = "",
    this.errorMessage = "",

    this.rfqHistory = const [],
    this.rfqHistoryLoading = false,
    this.rfqHistoryError = '',
    this.rfqHistoryPage = 1,
    this.rfqHistoryLimit = 10,
    this.rfqHistoryTotal = 0,
    this.rfqHistoryTotalPages = 0,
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
    PlatformFile? selectedDocument,
    bool clearSelectedDocument = false,
    bool? loading,
    bool? categoriesLoading,
    bool? subCategoriesLoading,
    bool clearSelectedProduct = false,

    bool? submitSuccess,
    String? errorMessage,
    String? successMessage,

    List<RfqHistory>? rfqHistory,
    bool? rfqHistoryLoading,
    String? rfqHistoryError,
    int? rfqHistoryPage,
    int? rfqHistoryLimit,
    int? rfqHistoryTotal,
    int? rfqHistoryTotalPages,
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
      selectedDocument: clearSelectedDocument
          ? null
          : selectedDocument ?? this.selectedDocument,
      loading: loading ?? this.loading,
      categoriesLoading: categoriesLoading ?? this.categoriesLoading,
      subCategoriesLoading: subCategoriesLoading ?? this.subCategoriesLoading,

      submitSuccess: submitSuccess ?? this.submitSuccess,
      successMessage: successMessage ?? this.successMessage,
      errorMessage: errorMessage ?? this.errorMessage,

      rfqHistory: rfqHistory ?? this.rfqHistory,

      rfqHistoryLoading: rfqHistoryLoading ?? this.rfqHistoryLoading,

      rfqHistoryError: rfqHistoryError ?? this.rfqHistoryError,

      rfqHistoryPage: rfqHistoryPage ?? this.rfqHistoryPage,

      rfqHistoryLimit: rfqHistoryLimit ?? this.rfqHistoryLimit,

      rfqHistoryTotal: rfqHistoryTotal ?? this.rfqHistoryTotal,

      rfqHistoryTotalPages: rfqHistoryTotalPages ?? this.rfqHistoryTotalPages,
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
    categoriesLoading,
    subCategoriesLoading,

    submitSuccess,
    successMessage,
    errorMessage,

    rfqHistory,
    rfqHistoryLoading,
    rfqHistoryError,
    rfqHistoryPage,
    rfqHistoryLimit,
    rfqHistoryTotal,
    rfqHistoryTotalPages,
  ];
}
