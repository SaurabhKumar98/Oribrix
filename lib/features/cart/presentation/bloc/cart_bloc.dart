import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/features/cart/domain/repository/cart_repository.dart';
import 'package:housizy/features/cart/presentation/bloc/cart_event.dart';
import 'package:housizy/features/cart/presentation/bloc/cart_state.dart';
import 'package:housizy/features/discover/domain/models/cart/update_cart_request_model.dart';

class CartBloc extends Bloc<CartEvent, CartState> {
  final CartRepository repository;

  CartBloc(this.repository) : super(CartState()) {
    on<CartInitialLoaded>(_onInitialLoaded);
    on<CartSummaryRequested>(_onCartSummaryRequested);
    on<CartQuantityIncreased>(_onQuantityIncreased);
    on<CartQuantityDecreased>(_onQuantityDecreased);
    on<CartItemRemoved>(_onItemRemoved);
    on<UpdateCartInstructions>(_onUpdateCartInstructions);
    on<SelectExpressDelivery>((event, emit) {
      emit(state.copyWith(isExpressDelivery: true, selectedDeliveryDate: null));
    });

    on<SelectScheduledDelivery>((event, emit) {
      emit(
        state.copyWith(
          isExpressDelivery: false,
          selectedDeliveryDate: event.date,
        ),
      );
    });
    on<ApplyCoupon>(_onApplyCoupon);
    on<PlaceOrder>(_onPlaceOrder);

    on<ClearErrorMessage>((event, emit) {
      emit(state.copyWith(errorMessage: null));
    });
  }

  Future<void> _onInitialLoaded(
    CartInitialLoaded event,
    Emitter<CartState> emit,
  ) async {
    emit(state.copyWith(loading: true, errorMessage: null));

    try {
      final response = await repository.getCart();

      emit(state.copyWith(loading: false, cart: response.data));
    } catch (e) {
      emit(state.copyWith(loading: false, errorMessage: e.toString()));
    }
  }

  Future<void> _onQuantityIncreased(
    CartQuantityIncreased event,
    Emitter<CartState> emit,
  ) async {
    final item = state.cart!.items.firstWhere(
      (e) => e.productId == event.productId,
    );

    emit(state.copyWith(updatingCartItemId: event.productId));

    try {
      final response = await repository.updateCart(
        request: UpdateCartRequestModel(
          productId: item.productId,
          quantity: item.quantity + 1,
        ),
      );

      emit(state.copyWith(cart: response.data, clearUpdatingCartItem: true));
    } catch (e) {
      emit(
        state.copyWith(clearUpdatingCartItem: true, errorMessage: e.toString()),
      );
    }
  }

  Future<void> _onQuantityDecreased(
    CartQuantityDecreased event,
    Emitter<CartState> emit,
  ) async {
    final item = state.cart!.items.firstWhere(
      (e) => e.productId == event.productId,
    );

    emit(state.copyWith(updatingCartItemId: event.productId));

    try {
      final response = await repository.updateCart(
        request: UpdateCartRequestModel(
          productId: item.productId,
          quantity: item.quantity - 1,
        ),
      );

      emit(state.copyWith(cart: response.data, clearUpdatingCartItem: true));
    } catch (e) {
      emit(
        state.copyWith(clearUpdatingCartItem: true, errorMessage: e.toString()),
      );
    }
  }

  Future<void> _onItemRemoved(
    CartItemRemoved event,
    Emitter<CartState> emit,
  ) async {
    emit(state.copyWith(updatingCartItemId: event.cartItemId));

    try {
      await repository.removeCartItem(event.cartItemId);

      final cartResponse = await repository.getCart();

      emit(
        state.copyWith(cart: cartResponse.data, clearUpdatingCartItem: true),
      );
    } catch (e) {
      emit(
        state.copyWith(clearUpdatingCartItem: true, errorMessage: e.toString()),
      );
    }
  }

  Future<void> _onUpdateCartInstructions(
    UpdateCartInstructions event,
    Emitter<CartState> emit,
  ) async {
    emit(state.copyWith(updatingAddress: true, clearError: true));

    try {
      final body = <String, dynamic>{};

      if (event.addressId != null) {
        body["addressId"] = event.addressId;
      }

      if (event.isExpressOpted != null) {
        body["isExpressOpted"] = event.isExpressOpted;
      }

      if (event.isReferralApplied != null) {
        body["isReferralApplied"] = event.isReferralApplied;
      }

      if (event.isGSTSelected != null) {
        body["gstSelected"] = event.isGSTSelected;
      }

      final result = await repository.updateCartInstructions(body);

      emit(
        state.copyWith(
          cart: result.data,
          updatingAddress: false,
          clearError: true,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          updatingAddress: false,
          errorMessage: "Something went wrong. Please try again.",
        ),
      );
    }
  }

  Future<void> _onApplyCoupon(
    ApplyCoupon event,
    Emitter<CartState> emit,
  ) async {
    try {
      emit(state.copyWith(applyingCoupon: true, clearError: true));

      final body = {"appliedCouponId": event.appliedCouponId};

      final result = await repository.updateCartInstructions(body);

      emit(
        state.copyWith(
          applyingCoupon: false,
          cart: result.data,
          clearError: false,
        ),
      );
    } catch (e) {
      emit(state.copyWith(applyingCoupon: false, errorMessage: e.toString()));
    }
  }

  Future<void> _onPlaceOrder(PlaceOrder event, Emitter<CartState> emit) async {
    try {
      emit(state.copyWith(placingOrder: true, placeOrderSuccess: false));

      final body = {"paymentMethod": event.paymentMethod};

      if (event.deliveryDate != null) {
        body["deliveryDate"] = event.deliveryDate!.toUtc().toIso8601String();
      }

      if (event.notes != null && event.notes!.trim().isNotEmpty) {
        body["notes"] = event.notes!.trim();
      }

      final message = await repository.placeOrder(body: body);

      emit(
        state.copyWith(
          placingOrder: false,
          placeOrderSuccess: true,
          placeOrderMessage: message,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          placingOrder: false,
          placeOrderSuccess: false,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onCartSummaryRequested(
    CartSummaryRequested event,
    Emitter<CartState> emit,
  ) async {
    try {
      final summary = await repository.getCartSummary();

      emit(state.copyWith(cartSummary: summary));
    } catch (e) {}
  }
}
