import 'dart:developer';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/features/cart/domain/models/cart_response_model.dart';
import 'package:housizy/features/cart/domain/repository/cart_repository.dart';
import 'package:housizy/features/cart/presentation/bloc/cart_event.dart';
import 'package:housizy/features/cart/presentation/bloc/cart_state.dart';
import 'package:housizy/features/discover/domain/models/cart/update_cart_request_model.dart';

class CartBloc extends Bloc<CartEvent, CartState> {
  final CartRepository repository;

  bool _initialOfferShown = false;

  CartBloc(this.repository) : super(CartState()) {
    on<CartInitialLoaded>(_onInitialLoaded);
    on<CartSummaryRequested>(_onCartSummaryRequested);
    on<CartQuantityIncreased>(_onQuantityIncreased);
    on<CartQuantityDecreased>(_onQuantityDecreased);
    on<CartItemRemoved>(_onItemRemoved);
    on<CartSuggestedProductAdded>(_onSuggestedProductAdded);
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
    on<RemoveCoupon>(_onRemoveCoupon);
    on<PlaceOrder>(_onPlaceOrder);

    on<ClearErrorMessage>((event, emit) {
      emit(state.copyWith(clearError: true));
    });

    on<ClearSiteOfferPopup>((event, emit) {
      emit(state.copyWith(clearSiteOfferPopup: true));
    });
  }
  void _logSite(String tag, CartDataModel? cart) {
    if (cart == null) {
      log('cart is null', name: tag);
      return;
    }

    log(
      'cart.siteId=${cart.siteId} '
      'activeSiteId=${cart.activeSiteId} '
      'topSiteDiscount=${cart.siteDiscount?.siteId}/${cart.siteDiscount?.hasDiscount} '
      'siteOffer=${cart.siteOffer?.siteId}/${cart.siteOffer?.hasDiscount} '
      'availableSites=${cart.availableSites.map((s) => '${s.siteId}:has=${s.hasDiscount}:used=${s.isDiscountUsed}:sel=${s.isSelected}').toList()} '
      'addresses=${cart.addresses.map((a) => '${a.addressId}:site=${a.siteId}:sel=${a.isSelect}').toList()} '
      'RESULT=${cart.activeSiteOffer?.siteName}/${cart.activeSiteOffer?.discountAmount}',
      name: tag,
    );
  }
  Future<void> _onInitialLoaded(
    CartInitialLoaded event,
    Emitter<CartState> emit,
  ) async {
    emit(state.copyWith(loading: true, clearError: true));

    try {
      final response = await repository.getCart();

      _logSite('CART_SITE_LOAD', response.data);

      final siteDiscount = response.data?.activeSiteOffer;
      final showOffer = !_initialOfferShown && siteDiscount != null;

      if (response.data != null) {
        _initialOfferShown = true;
      }

      emit(
        state.copyWith(
          loading: false,
          cart: response.data,
          siteOfferPopup: showOffer ? siteDiscount : null,
          clearSiteOfferPopup: !showOffer,
        ),
      );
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

  Future<void> _onSuggestedProductAdded(
    CartSuggestedProductAdded event,
    Emitter<CartState> emit,
  ) async {
    if (state.addingSuggestedProductId != null) return;

    emit(state.copyWith(addingSuggestedProductId: event.productId));

    try {
      await repository.updateCart(
        request: UpdateCartRequestModel(
          productId: event.productId,
          quantity: event.quantity,
        ),
      );

      final fresh = await repository.getCart();

      emit(
        state.copyWith(cart: fresh.data, clearAddingSuggestedProduct: true),
      );
    } catch (e) {
      emit(
        state.copyWith(
          clearAddingSuggestedProduct: true,
          errorMessage: e.toString(),
        ),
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

      if (event.siteId != null) {
        body["siteId"] = event.siteId;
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

      final previousSiteId = state.cart?.activeSiteId;
      final previousAddressId = state.cart?.addresses
          .where((a) => a.isSelect)
          .firstOrNull
          ?.addressId;

      await repository.updateCartInstructions(body);

      final fresh = await repository.getCart();

      _logSite('CART_SITE_UPDATE', fresh.data);

      final newSiteId = fresh.data?.activeSiteId;

      final siteChanged = event.addressId != null &&
          (newSiteId != previousSiteId ||
              event.addressId != previousAddressId);

      final siteDiscount = fresh.data?.activeSiteOffer;
      final showOffer = siteChanged && siteDiscount != null;

      emit(
        state.copyWith(
          cart: fresh.data,
          updatingAddress: false,
          clearError: true,
          siteOfferPopup: showOffer ? siteDiscount : null,
          clearSiteOfferPopup: !showOffer,
        ),
      );
    } catch (e) {
      log('update instructions failed: $e', name: 'CART_SITE_UPDATE');
      emit(
        state.copyWith(
          updatingAddress: false,
          errorMessage: "Something went wrong. Please try again.",
        ),
      );
    }
  }
  Future<void> _onApplyCoupon(ApplyCoupon event, Emitter<CartState> emit) =>
      _setCoupon(event.appliedCouponId, emit);

  Future<void> _onRemoveCoupon(RemoveCoupon event, Emitter<CartState> emit) =>
      _setCoupon(null, emit);

  Future<void> _setCoupon(String? couponId, Emitter<CartState> emit) async {
    emit(state.copyWith(applyingCoupon: true, clearError: true));

    try {
      await repository.updateCartInstructions({"appliedCouponId": couponId});
      final fresh = await repository.getCart();

      emit(state.copyWith(applyingCoupon: false, cart: fresh.data));
    } catch (e) {
      emit(state.copyWith(applyingCoupon: false, errorMessage: e.toString()));
    }
  }

  Future<void> _onPlaceOrder(PlaceOrder event, Emitter<CartState> emit) async {
    try {
      emit(state.copyWith(placingOrder: true, placeOrderSuccess: false));

      final cart = state.cart;
      final addresses = cart?.addresses ?? [];

      if (addresses.isEmpty) {
        throw Exception("Please select a delivery address");
      }

      final selectedAddress = addresses.firstWhere(
        (e) => e.isSelect,
        orElse: () => addresses.first,
      );

      final couponId = cart?.appliedCouponId;

      if (event.paymentMethod == "VOUCHER" && couponId == null) {
        throw Exception("No voucher applied");
      }

      final body = <String, dynamic>{
        "addressId": selectedAddress.addressId,
        "paymentMethod": event.paymentMethod,
        if (couponId != null) "couponId": couponId,
      };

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
    } catch (_) {}
  }
}