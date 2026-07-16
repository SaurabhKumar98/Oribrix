import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/features/cart/domain/models/delivery_slot_model.dart';
import 'package:housizy/features/cart/domain/repository/cart_repository.dart';
import 'package:housizy/features/discover/domain/models/cart/update_cart_request_model.dart';

import 'cart_event.dart';
import 'cart_state.dart';

class CartBloc extends Bloc<CartEvent, CartState> {
  final CartRepository repository;

  CartBloc(this.repository) : super(const CartState()) {
    on<CartInitialLoaded>(_onInitialLoaded);
    on<CartQuantityIncreased>(_onQuantityIncreased);
    on<CartQuantityDecreased>(_onQuantityDecreased);
    on<DeliverySlotChanged>(_onDeliverySlotChanged);
  }

  Future<void> _onInitialLoaded(
    CartInitialLoaded event,
    Emitter<CartState> emit,
  ) async {
    emit(
      state.copyWith(
        loading: true,
        errorMessage: null,
      ),
    );

    try {
      final response = await repository.getCart();

      emit(
        state.copyWith(
          loading: false,
          cart: response.data,
          deliverySlots: const [
            DeliverySlotModel(
              title: 'Express 60\nmin',
              subtitle: '+₹350',
              selected: true,
            ),
            DeliverySlotModel(
              title: 'Today 4–6 PM',
              subtitle: '',
            ),
            DeliverySlotModel(
              title: 'Tomorrow',
              subtitle: '',
            ),
          ],
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          loading: false,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onQuantityIncreased(
    CartQuantityIncreased event,
    Emitter<CartState> emit,
  ) async {
    final item = state.cart!.items.firstWhere(
      (e) => e.cartItemId == event.cartItemId,
    );

    emit(
      state.copyWith(
        updatingCartItemId: event.cartItemId,
      ),
    );

    try {
      await repository.updateCart(
        request: UpdateCartRequestModel(
          vendorProductId: item.cartItemId,
          quantity: item.quantity + 1,
        ),
      );

      emit(
        state.copyWith(
          clearUpdatingCartItem: true,
        ),
      );

      add(const CartInitialLoaded());
    } catch (e) {
      emit(
        state.copyWith(
          clearUpdatingCartItem: true,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onQuantityDecreased(
    CartQuantityDecreased event,
    Emitter<CartState> emit,
  ) async {
    final item = state.cart!.items.firstWhere(
      (e) => e.cartItemId == event.cartItemId,
    );

    if (item.quantity <= 1) return;

    emit(
      state.copyWith(
        updatingCartItemId: event.cartItemId,
      ),
    );

    try {
      await repository.updateCart(
        request: UpdateCartRequestModel(
          vendorProductId: item.cartItemId,
          quantity: item.quantity - 1,
        ),
      );

      emit(
        state.copyWith(
          clearUpdatingCartItem: true,
        ),
      );

      add(const CartInitialLoaded());
    } catch (e) {
      emit(
        state.copyWith(
          clearUpdatingCartItem: true,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  void _onDeliverySlotChanged(
    DeliverySlotChanged event,
    Emitter<CartState> emit,
  ) {
    final updatedSlots = List.generate(
      state.deliverySlots.length,
      (index) => state.deliverySlots[index].copyWith(
        selected: index == event.index,
      ),
    );

    emit(
      state.copyWith(
        deliverySlots: updatedSlots,
      ),
    );
  }
}