import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/core/constants/navigator_key.dart';
import 'package:housizy/core/session/guest_access.dart';
import 'package:housizy/features/discover/domain/models/cart/update_cart_request_model.dart';
import 'package:housizy/features/quantity_selector/domain/repository/quantity_selector_repository.dart';
import 'package:housizy/features/quantity_selector/presentation/bloc/quantity_selector_event.dart';
import 'package:housizy/features/quantity_selector/presentation/bloc/quantity_selector_state.dart';

class QuantitySelectorBloc
    extends Bloc<QuantitySelectorEvent, QuantitySelectorState> {
  final QuantitySelectorRepository repository;

  QuantitySelectorBloc({required this.repository})
    : super(const QuantitySelectorState()) {
    on<QuantityInitialized>(_onInitialized);
    on<QuantityAddPressed>(_onAddPressed);
    on<QuantityIncrementPressed>(_onIncrementPressed);
    on<QuantityDecrementPressed>(_onDecrementPressed);
    on<QuantityChanged>(_onQuantityChanged);
  }

  void _onInitialized(
    QuantityInitialized event,
    Emitter<QuantitySelectorState> emit,
  ) {
    emit(
      state.copyWith(
        productId: event.productId,
        itemCount: event.quantity,
        clearError: true,
      ),
    );
  }

  Future<void> _onAddPressed(
    QuantityAddPressed event,
    Emitter<QuantitySelectorState> emit,
  ) async {
    await _updateCart(productId: event.productId, quantity: 1, emit: emit);
  }

  Future<void> _onIncrementPressed(
    QuantityIncrementPressed event,
    Emitter<QuantitySelectorState> emit,
  ) async {
    final int quantity = event.currentQuantity + 1;

    await _updateCart(
      productId: event.productId,
      quantity: quantity,
      emit: emit,
    );
  }

  Future<void> _onDecrementPressed(
    QuantityDecrementPressed event,
    Emitter<QuantitySelectorState> emit,
  ) async {
    final int quantity = event.currentQuantity - 1;

    await _updateCart(
      productId: event.productId,
      quantity: quantity < 0 ? 0 : quantity,
      emit: emit,
    );
  }

  Future<void> _onQuantityChanged(
    QuantityChanged event,
    Emitter<QuantitySelectorState> emit,
  ) async {
    final int quantity = event.quantity < 0 ? 0 : event.quantity;

    await _updateCart(
      productId: event.productId,
      quantity: quantity,
      emit: emit,
    );
  }

  Future<void> _updateCart({
    required String productId,
    required int quantity,
    required Emitter<QuantitySelectorState> emit,
  }) async {
    if (state.isLoading) return;

    emit(
      state.copyWith(isLoading: true, productId: productId, clearError: true),
    );

    if (!GuestAccess.isSignedIn) {
      PendingCart.remember(productId: productId, quantity: quantity);
      final ctx = navigatorKey.currentContext;
      final signedIn = ctx != null && await requireAccount(ctx);
      if (isClosed) return;
      if (!signedIn) {
        PendingCart.clear();
        emit(state.copyWith(isLoading: false));
        return;
      }
      emit(
        state.copyWith(
          itemCount: quantity,
          isLoading: false,
          productId: productId,
          quantity: quantity,
          clearError: true,
        ),
      );
      return;
    }

    try {
      await repository.updateCart(
        request: UpdateCartRequestModel(
          productId: productId,
          quantity: quantity,
        ),
      );

      emit(
        state.copyWith(
          itemCount: quantity,
          isLoading: false,
          productId: productId,
          quantity: quantity,
          clearError: true,
        ),
      );
    } catch (e) {
      emit(state.copyWith(isLoading: false, errorMessage: e.toString()));
    }
  }
}
