import 'package:flutter_bloc/flutter_bloc.dart';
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
    on<DeliverToChanged>(_onDeliverToChanged);
    on<SubmitRfqPressed>(_onSubmitRfq);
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

  void _onDeliverToChanged(DeliverToChanged event, Emitter<RfqState> emit) {
    emit(state.copyWith(deliverTo: event.value));
  }

  Future<void> _onSubmitRfq(
    SubmitRfqPressed event,
    Emitter<RfqState> emit,
  ) async {
    if (state.addedItems.isEmpty) {
      return;
    }

    emit(state.copyWith(loading: true));

    try {
      final request = SubmitRfqRequestModel(
        addressId: state.addressId,
        productIds: state.addedItems.map((item) {
          return RfqProductRequest(
            productId: item.productId,
            quantity: item.quantity,
          );
        }).toList(),
        notes: 'Bulk order quotation request',
      );

      AppLogger.info('RFQ Submit Request: ${request.toJson()}');

      await repository.submitRFQ(SubmitRfqRequestModel: request);

      emit(state.copyWith(loading: false));
    } catch (e) {
      emit(state.copyWith(loading: false));
    }
  }
}
