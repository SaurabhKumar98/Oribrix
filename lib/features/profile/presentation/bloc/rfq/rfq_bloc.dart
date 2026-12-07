import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/core/errors/app_exception.dart';
import 'package:housizy/core/utils/logger.dart';
import 'package:housizy/features/profile/domain/models/rfq/rfq_added_item_model.dart';
import 'package:housizy/features/profile/domain/models/rfq/submit_rfq_request_model.dart';
import 'package:housizy/features/profile/domain/repository/rfq/rfq_repository.dart';
import 'package:housizy/features/profile/presentation/bloc/rfq/rfq_event.dart';
import 'package:housizy/features/profile/presentation/bloc/rfq/rfq_state.dart';

class RfqBloc extends Bloc<RfqEvent, RfqState> {
  final RfqRepository repository;

  RfqBloc(this.repository) : super(const RfqState()) {
    on<LoadRfqCategories>(_onLoadCategories);
    on<CategorySelected>(_onCategorySelected);
    on<ProductSelected>(_onProductSelected);
    on<QuantityChanged>(_onQuantityChanged);
    on<AddRfqItem>(_onAddRfqItem);
    on<RemoveRfqItem>(_onRemoveRfqItem);
    on<NeedByChanged>(_onNeedByChanged);
    on<AddressSelected>(_onAddressSelected);
    on<SubmitRfqPressed>(_onSubmitRfq);
    on<ResetRfqSubmitSuccess>(_onResetSubmitSuccess);

    on<PickRfqDocument>(_onPickRfqDocument);
    on<RemoveRfqDocument>(_onRemoveRfqDocument);

    on<SearchRfqCategories>(_onSearchCategories);
    on<SearchRfqProducts>(_onSearchProducts);

    on<LoadRfqHistory>(_onLoadRfqHistory);
    on<CheckOpenRfq>(_onCheckOpenRfq);
    on<RfqHistoryLoadMore>(_onLoadMore);
    on<RFQPlaceCODOrder>(_onPlaceOrder);
    on<RefreshRfqLists>(_onRefreshRfqLists);
    on<DeleteRfq>(_onDeleteRfq);
    on<NotesChanged>(_onNotesChanged);
    on<LoadRfqDetail>(_onLoadRfqDetail);
    on<UpdatePendingRfq>(_onUpdatePendingRfq);
    on<ResetRfqUpdateSuccess>(_onResetUpdateSuccess);
  }

  String _message(Object error) {
    if (error is AppException && error.message.trim().isNotEmpty) {
      return error.message.trim();
    }
    return 'Something went wrong. Please try again.';
  }

  Future<void> _onLoadCategories(
    LoadRfqCategories event,
    Emitter<RfqState> emit,
  ) async {
    emit(state.copyWith(categoriesLoading: true));

    try {
      final response = await repository.getCategories();

      emit(state.copyWith(categories: response.data, categoriesLoading: false));
    } catch (e) {
      emit(state.copyWith(categoriesLoading: false));
    }
  }

  Future<void> _onCategorySelected(
    CategorySelected event,
    Emitter<RfqState> emit,
  ) async {
    emit(
      state.copyWith(
        selectedCategoryId: event.categoryId,
        subCategories: [],
        subCategoriesLoading: true,
        clearSelectedProduct: true,
        quantity: '',
      ),
    );

    try {
      final response = await repository.getSubCategories(
        categoryId: event.categoryId,
      );

      emit(
        state.copyWith(
          subCategories: response.data,
          subCategoriesLoading: false,
        ),
      );
    } catch (e) {
      emit(state.copyWith(subCategoriesLoading: false));
    }
  }

  void _onProductSelected(ProductSelected event, Emitter<RfqState> emit) {
    emit(state.copyWith(selectedProduct: event.product));
  }

  void _onQuantityChanged(QuantityChanged event, Emitter<RfqState> emit) {
    emit(state.copyWith(quantity: event.quantity));
  }

  void _onAddRfqItem(AddRfqItem event, Emitter<RfqState> emit) {
    final product = state.selectedProduct;

    if (product == null) {
      return;
    }

    final quantity = int.tryParse(event.quantity);

    if (quantity == null || quantity <= 0) {
      return;
    }

    final newItem = RfqAddedItem(
      productId: product.id.toString(),
      productName: product.name.toString(),
      quantity: quantity,
      image: product.thumbnail,
      unit: product.unit,
      realPrice: product.displayPrice,
      mrp: product.mrp,
    );

    final updatedItems = <RfqAddedItem>[...state.addedItems, newItem];

    emit(
      state.copyWith(
        addedItems: updatedItems,
        clearSelectedProduct: true,
        quantity: '',
      ),
    );
  }

  void _onRemoveRfqItem(RemoveRfqItem event, Emitter<RfqState> emit) {
    if (event.index < 0 || event.index >= state.addedItems.length) {
      return;
    }

    final List<RfqAddedItem> updatedItems = [...state.addedItems];

    updatedItems.removeAt(event.index);

    emit(state.copyWith(addedItems: updatedItems));
  }

  void _onNeedByChanged(NeedByChanged event, Emitter<RfqState> emit) {
    emit(state.copyWith(needBy: event.value));
  }

  void _onAddressSelected(AddressSelected event, Emitter<RfqState> emit) {
    emit(state.copyWith(addressId: event.addressId));
  }

  Future<void> _onSubmitRfq(
    SubmitRfqPressed event,
    Emitter<RfqState> emit,
  ) async {
    if (state.addedItems.isEmpty) {
      return;
    }

    if (state.hasOpenQuotation) {
      emit(
        state.copyWith(
          loading: false,
          errorMessage:
              'You already have a pending quotation request. Please wait for admin approval or rejection.',
        ),
      );
      return;
    }

    if (state.addressId.isEmpty) {
      emit(state.copyWith(loading: false, errorMessage: "Address is Required"));
      return;
    }

    emit(state.copyWith(loading: true, submitSuccess: false, errorMessage: ''));

    try {
      final request = SubmitRfqRequestModel(
        addressId: state.addressId,

        productIds: state.addedItems.map((item) {
          return RfqProductRequest(
            productId: item.productId,
            quantity: item.quantity,
          );
        }).toList(),

        notes: state.notes.trim(),
        needBy: state.needBy,
        document: state.selectedDocument,
      );

      AppLogger.info('RFQ Submit Request: ${request.toJson()}');

      await repository.submitRFQ(request: request);

      emit(
        state.copyWith(
          loading: false,
          submitSuccess: true,
          successMessage: 'Quotation send Successfully',
          addedItems: [],
          clearNeedBy: true,
          addressId: '',
          notes: '',
          errorMessage: '',
          clearSelectedDocument: true,
        ),
      );
    } catch (e) {
      AppLogger.error('RFQ Submit Error: $e');

      emit(state.copyWith(loading: false, errorMessage: _message(e)));
    }
  }

  void _onResetSubmitSuccess(
    ResetRfqSubmitSuccess event,
    Emitter<RfqState> emit,
  ) {
    emit(state.copyWith(submitSuccess: false));
  }

  Future<void> _onLoadRfqHistory(
    LoadRfqHistory event,
    Emitter<RfqState> emit,
  ) async {
    await _loadHistory(emit, page: 1, isInitialLoad: true);
  }

  Future<void> _onCheckOpenRfq(
    CheckOpenRfq event,
    Emitter<RfqState> emit,
  ) async {
    try {
      final response = await repository.getRFQHistory(page: 1, limit: 50);
      final open = response.rfqs.any((rfq) => rfq.blocksNewRequest);
      emit(
        state.copyWith(
          hasOpenQuotation: open || state.rfqHistory.any((rfq) => rfq.blocksNewRequest),
        ),
      );
    } catch (_) {}
  }

  Future<void> _loadHistory(
    Emitter<RfqState> emit, {
    required int page,
    required bool isInitialLoad,
  }) async {
    try {
      if (isInitialLoad) {
        emit(state.copyWith(rfqHistoryLoading: true, rfqHistoryError: ''));
      } else {
        emit(state.copyWith(isPaginationLoading: true, rfqHistoryError: ''));
      }

      final response = await repository.getRFQHistory(page: page);

      final newData = response.rfqs;

      final pagination = response.pagination;

      final bool hasMore = pagination.page < pagination.totalPages;

      final combined = isInitialLoad
          ? newData
          : [...state.rfqHistory, ...newData];

      if (isInitialLoad) {
        emit(
          state.copyWith(
            rfqHistoryLoading: false,
            rfqHistory: newData,
            page: page,
            hasMore: hasMore,
            isPaginationLoading: false,
            rfqHistoryError: '',
            hasOpenQuotation:
                state.hasOpenQuotation ||
                combined.any((rfq) => rfq.blocksNewRequest),

            isPlaceOrderSuccess: false,
            successMessage: '',
            errorMessage: '',
          ),
        );
      } else {
        emit(
          state.copyWith(
            rfqHistoryLoading: false,

            rfqHistory: combined,

            page: page,
            hasMore: hasMore,
            isPaginationLoading: false,
            errorMessage: '',
            hasOpenQuotation:
                state.hasOpenQuotation ||
                combined.any((rfq) => rfq.blocksNewRequest),
          ),
        );
      }
    } catch (e) {
      emit(
        state.copyWith(
          rfqHistoryLoading: false,
          isPaginationLoading: false,
          rfqHistoryError: isInitialLoad ? _message(e) : state.rfqHistoryError,
          errorMessage: isInitialLoad ? '' : _message(e),
        ),
      );
    }
  }

  Future<void> _onLoadMore(
    RfqHistoryLoadMore event,
    Emitter<RfqState> emit,
  ) async {
    if (state.isPaginationLoading || !state.hasMore) {
      return;
    }

    final nextPage = state.page + 1;

    await _loadHistory(emit, page: nextPage, isInitialLoad: false);
  }

  Future<void> _onPickRfqDocument(
    PickRfqDocument event,
    Emitter<RfqState> emit,
  ) async {
    try {
      final result = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
        withData: false,
      );

      if (result == null || result.files.isEmpty) {
        return;
      }

      emit(state.copyWith(selectedDocument: result.files.first));
    } catch (e) {
      AppLogger.error('Document picker error: $e');

      emit(state.copyWith(errorMessage: 'Unable to select document'));
    }
  }

  void _onRemoveRfqDocument(RemoveRfqDocument event, Emitter<RfqState> emit) {
    emit(state.copyWith(clearSelectedDocument: true));
  }

  Future<void> _onSearchCategories(
    SearchRfqCategories event,
    Emitter<RfqState> emit,
  ) async {
    final search = event.search.trim();

    if (search.isEmpty) {
      add(const LoadRfqCategories());
      return;
    }

    emit(state.copyWith(categoriesLoading: true));

    try {
      final response = await repository.getCategories(search: search);

      emit(state.copyWith(categories: response.data, categoriesLoading: false));
    } catch (e) {
      AppLogger.error('Category Search Error: $e');

      emit(state.copyWith(categoriesLoading: false));
    }
  }

  Future<void> _onSearchProducts(
    SearchRfqProducts event,
    Emitter<RfqState> emit,
  ) async {
    final categoryId = state.selectedCategoryId;

    if (categoryId.isEmpty) {
      return;
    }

    final search = event.search.trim();

    emit(state.copyWith(subCategoriesLoading: true));

    try {
      final response = await repository.getSubCategories(
        categoryId: categoryId,
        search: search.isEmpty ? null : search,
      );

      emit(
        state.copyWith(
          subCategories: response.data,
          subCategoriesLoading: false,
        ),
      );
    } catch (e) {
      AppLogger.error('Product Search Error: $e');

      emit(state.copyWith(subCategoriesLoading: false));
    }
  }

  Future<void> _onPlaceOrder(
    RFQPlaceCODOrder event,
    Emitter<RfqState> emit,
  ) async {
    emit(
      state.copyWith(
        isOrderPlacing: true,
        isPlaceOrderSuccess: false,
        errorMessage: '',
        successMessage: '',
      ),
    );

    try {
      final response = await repository.placeCodOrder(rfqId: event.rfqId);

      debugPrint("Response :${response.message}");

      if (!response.success) {
        emit(
          state.copyWith(
            isOrderPlacing: false,
            isPlaceOrderSuccess: false,
            errorMessage: response.message,
            successMessage: '',
          ),
        );
        add(const RefreshRfqLists());
        return;
      }

      emit(
        state.copyWith(
          isOrderPlacing: false,
          isPlaceOrderSuccess: response.success,
          errorMessage: '',
          successMessage: response.message,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          isOrderPlacing: false,
          isPlaceOrderSuccess: false,
          errorMessage: _message(e),
          successMessage: '',
        ),
      );
      add(const RefreshRfqLists());
    }
  }

  Future<void> _onDeleteRfq(DeleteRfq event, Emitter<RfqState> emit) async {
    emit(
      state.copyWith(
        isUpdating: true,
        errorMessage: '',
        successMessage: '',
        rfqDeleted: false,
      ),
    );

    try {
      await repository.deleteRfq(rfqId: event.rfqId);
      final remaining = state.rfqHistory
          .where(
            (rfq) =>
                rfq.id != event.rfqId &&
                rfq.rfqId != event.rfqId &&
                rfq.cartRfqId != event.rfqId,
          )
          .toList();
      final detail = state.rfqDetail;
      final deletedOpenDetail =
          detail != null &&
          (detail.id == event.rfqId ||
              detail.rfqId == event.rfqId ||
              detail.cartRfqId == event.rfqId);

      emit(
        state.copyWith(
          isUpdating: false,
          rfqHistory: remaining,
          hasOpenQuotation: remaining.any((rfq) => rfq.blocksNewRequest),
          clearRfqDetail: deletedOpenDetail,
          rfqDeleted: deletedOpenDetail,
          successMessage: 'Quotation deleted',
          errorMessage: '',
        ),
      );
      if (!deletedOpenDetail) {
        add(const LoadRfqHistory());
      }
    } catch (e) {
      emit(
        state.copyWith(
          isUpdating: false,
          errorMessage: _message(e),
          rfqDeleted: false,
        ),
      );
    }
  }

  Future<void> _onRefreshRfqLists(
    RefreshRfqLists event,
    Emitter<RfqState> emit,
  ) async {
    final detail = state.rfqDetail;
    if (detail != null && detail.cartRfqId.isNotEmpty) {
      try {
        final rfq = await repository.getRfqDetail(rfqId: detail.cartRfqId);
        emit(
          state.copyWith(
            rfqDetail: rfq,
            rfqDetailLoading: false,
            rfqDetailError: '',
          ),
        );
      } catch (_) {}
    }

    if (state.rfqHistory.isNotEmpty) {
      await _loadHistory(emit, page: 1, isInitialLoad: true);
    }
  }

  void _onNotesChanged(NotesChanged event, Emitter<RfqState> emit) {
    emit(state.copyWith(notes: event.notes));
  }

  Future<void> _onLoadRfqDetail(
    LoadRfqDetail event,
    Emitter<RfqState> emit,
  ) async {
    emit(
      state.copyWith(
        rfqDetailLoading: true,
        rfqDetailError: '',
        clearRfqDetail: true,
      ),
    );

    try {
      final rfq = await repository.getRfqDetail(rfqId: event.rfqId);
      emit(
        state.copyWith(
          rfqDetailLoading: false,
          rfqDetail: rfq,
          rfqDetailError: '',
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          rfqDetailLoading: false,
          rfqDetailError: _message(e),
          clearRfqDetail: true,
        ),
      );
    }
  }

  Future<void> _onUpdatePendingRfq(
    UpdatePendingRfq event,
    Emitter<RfqState> emit,
  ) async {
    emit(
      state.copyWith(
        isUpdating: true,
        updateSuccess: false,
        errorMessage: '',
      ),
    );

    try {
      await repository.updatePendingRfq(
        rfqId: event.rfqId,
        notes: event.notes,
        products: event.products,
      );
      emit(
        state.copyWith(
          isUpdating: false,
          updateSuccess: true,
          errorMessage: '',
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          isUpdating: false,
          updateSuccess: false,
          errorMessage: _message(e),
        ),
      );
    }
  }

  void _onResetUpdateSuccess(
    ResetRfqUpdateSuccess event,
    Emitter<RfqState> emit,
  ) {
    emit(state.copyWith(updateSuccess: false));
  }
}
