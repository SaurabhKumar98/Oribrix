import 'dart:developer';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/core/storage/app_preferences.dart';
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
  Future<CartResponseModel> _fetchCart() async {
    final id = state.quotationRfqId.trim();
    final response = await repository.getCart(rfqId: id.isEmpty ? null : id);
    if (id.isEmpty) return response;
    return _attachDeliveryCharges(response, id);
  }

  Future<CartResponseModel> _attachDeliveryCharges(
    CartResponseModel response,
    String rfqId,
  ) async {
    final cart = response.data;
    if (cart == null) return response;

    final selected = cart.addresses.where((address) => address.isSelect);
    final address = selected.isNotEmpty
        ? selected.first
        : (cart.addresses.isNotEmpty ? cart.addresses.first : null);
    final lat = address?.latitude;
    final lng = address?.longitude;
    if (lat == null || lng == null) return response;

    try {
      final update = await repository.calculateDeliveryCharges(
        lat: lat,
        lng: lng,
        isExpressOpted: cart.isExpressOpted,
        rfqId: rfqId,
      );
      final replacement = update.replacement?.data;
      if (replacement != null &&
          (replacement.items.isNotEmpty || replacement.cartId.isNotEmpty)) {
        return update.replacement!;
      }

      return response.copyWith(
        data: cart.copyWith(
          deliveryCharges: update.deliveryCharges ?? cart.deliveryCharges,
          payableAmount: update.payableAmount ?? cart.payableAmount,
          cartTotal: update.cartTotal ?? cart.cartTotal,
          rfqExpiry: update.rfqExpiry ?? cart.rfqExpiry,
          isAllItemsAvailable:
              update.isAllItemsAvailable ?? cart.isAllItemsAvailable,
        ),
      );
    } catch (e) {
      log('delivery charges failed: $e', name: 'CART_DELIVERY');
      return response;
    }
  }

  Future<void> _onInitialLoaded(
    CartInitialLoaded event,
    Emitter<CartState> emit,
  ) async {
    final incoming = event.rfqId?.trim() ?? '';
    final quotationRfqId = incoming.isNotEmpty
        ? incoming
        : state.quotationRfqId;
    emit(
      state.copyWith(
        loading: true,
        clearError: true,
        quotationRfqId: quotationRfqId,
      ),
    );

    try {
      final response = await _fetchCart();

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

      final cartResponse = await _fetchCart();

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

      final fresh = await _fetchCart();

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

  /// Full checkout-options payload (no live lat/lng / useLiveLocation —
  /// those go through save-address when user picks live location).
  Map<String, dynamic> _buildCheckoutOptionsBody(UpdateCartInstructions event) {
    final cart = state.cart;

    final isExpressOpted = event.isExpressOpted ?? cart?.isExpressOpted ?? false;
    final isReferralApplied =
        event.isReferralApplied ?? cart?.isReferralApplied ?? false;
    final gstSelected = event.isGSTSelected ?? cart?.gstSelected ?? false;

    final selectedAddress = cart?.addresses.where((a) => a.isSelect).firstOrNull;
    final addressId = event.addressId ??
        selectedAddress?.addressId ??
        AppPreferences.getSelectedAddressId();

    // Same as add-address: only send siteId when the address actually has one.
    // Never fall back to cart.activeSiteId / cart.siteId.
    final siteId = event.addressId != null
        ? event.siteId
        : (event.siteId ?? selectedAddress?.siteId);

    final body = <String, dynamic>{
      'isExpressOpted': isExpressOpted,
      'isReferralApplied': isReferralApplied,
      'gstSelected': gstSelected,
    };

    // Clear coupon explicitly — empty string so backends that drop `null` still clear.
    if (event.clearAppliedCoupon) {
      body['appliedCouponId'] = '';
    } else if (event.appliedCouponId != null &&
        event.appliedCouponId!.isNotEmpty) {
      body['appliedCouponId'] = event.appliedCouponId;
    } else if (cart?.appliedCouponId != null &&
        cart!.appliedCouponId!.isNotEmpty) {
      body['appliedCouponId'] = cart.appliedCouponId;
    }

    if (addressId != null &&
        addressId.isNotEmpty &&
        addressId != 'current_location') {
      body['addressId'] = addressId;
    }
    if (siteId != null && siteId.isNotEmpty) {
      body['siteId'] = siteId;
    }

    log('CHECKOUT_OPTIONS => $body', name: 'CART_SITE_UPDATE');
    return body;
  }

  Future<void> _onUpdateCartInstructions(
    UpdateCartInstructions event,
    Emitter<CartState> emit,
  ) async {
    emit(state.copyWith(updatingAddress: true, clearError: true));

    try {
      final body = _buildCheckoutOptionsBody(event);

      final previousSiteId = state.cart?.activeSiteId;
      final previousAddressId = state.cart?.addresses
          .where((a) => a.isSelect)
          .firstOrNull
          ?.addressId;

      await repository.updateCartInstructions(body);

      final fresh = await _fetchCart();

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
    final trackingId = couponId ?? state.cart?.appliedCouponId ?? 'remove';

    emit(
      state.copyWith(
        applyingCoupon: true,
        applyingCouponId: trackingId,
        clearError: true,
      ),
    );

    try {
      final body = _buildCheckoutOptionsBody(
        UpdateCartInstructions(
          appliedCouponId: couponId,
          clearAppliedCoupon: couponId == null,
        ),
      );

      await repository.updateCartInstructions(body);
      final fresh = await _fetchCart();

      emit(
        state.copyWith(
          applyingCoupon: false,
          clearApplyingCouponId: true,
          cart: fresh.data,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          applyingCoupon: false,
          clearApplyingCouponId: true,
          errorMessage: e.toString(),
        ),
      );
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

      // Only include site if this address was saved with a site (optional).
      final siteId = selectedAddress.siteId;

      final body = <String, dynamic>{
        "addressId": selectedAddress.addressId,
        "paymentMethod": event.paymentMethod,
        if (siteId != null && siteId.isNotEmpty) "siteId": siteId,
        if (couponId != null) "couponId": couponId,
      };

      final deliveryDate = event.deliveryDate?.trim() ?? '';
      if (deliveryDate.isNotEmpty) {
        body["deliveryDate"] = deliveryDate;
      }
      final quotationId = state.quotationRfqId.trim();
      if (event.notes != null && event.notes!.trim().isNotEmpty) {
        body["notes"] = event.notes!.trim();
      } else if (quotationId.isNotEmpty) {
        body["notes"] = "";
      }
      if (quotationId.isNotEmpty && cart != null) {
        body["rfqId"] = quotationId;
        final blocked =
            cart.rfqExpiry?.isExpired == true ||
            !cart.isAllItemsAvailable ||
            cart.items.any(
              (item) => item.isRfqExpired || item.issueMessage.isNotEmpty,
            );
        if (blocked) {
          String? itemMessage;
          for (final item in cart.items) {
            if (item.issueMessage.isNotEmpty) {
              itemMessage = item.issueMessage;
              break;
            }
          }
          emit(
            state.copyWith(
              placingOrder: false,
              placeOrderSuccess: false,
              errorMessage:
                  itemMessage ??
                  cart.rfqExpiry?.expiryText ??
                  'This quotation has expired',
            ),
          );
          return;
        }
      }

      log('PLACE_ORDER => $body', name: 'CART_CHECKOUT');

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
      final quotationId = state.quotationRfqId.trim();
      final summary = await repository.getCartSummary(
        rfqId: quotationId.isEmpty ? null : quotationId,
      );

      emit(state.copyWith(cartSummary: summary));
    } catch (_) {}
  }
}