import 'dart:async';
import 'dart:developer';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/core/storage/app_preferences.dart';
import 'package:housizy/features/cart/domain/models/cart_response_model.dart';
import 'package:housizy/features/cart/domain/models/express_quote_model.dart';
import 'package:housizy/features/cart/domain/repository/cart_repository.dart';
import 'package:housizy/features/cart/presentation/bloc/cart_event.dart';
import 'package:housizy/features/cart/presentation/bloc/cart_state.dart';
import 'package:housizy/features/discover/domain/models/cart/update_cart_request_model.dart';

class CartBloc extends Bloc<CartEvent, CartState> {
  final CartRepository repository;

  bool _initialOfferShown = false;
  Timer? _expressQuoteTimer;
  int _expressQuoteSeq = 0;
  bool _clearingUnavailableExpress = false;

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
    on<PrepareShiprocketExpressCheckout>(_onPrepareExpressCheckout);
    on<SelectShiprocketExpress>((event, emit) {
      final eligible =
          state.cart?.items.any((item) => item.isExpressEligible) ?? false;
      if (!eligible || state.expressQuoteUnavailable) return;
      emit(state.copyWith(shiprocketExpressSelected: true));
    });
    on<ClearShiprocketExpress>((event, emit) {
      if (!state.shiprocketExpressSelected) return;
      emit(state.copyWith(shiprocketExpressSelected: false));
    });
    on<RefreshExpressQuote>((event, emit) async {
      await _syncExpressQuote(emit);
    });
    on<ClearExpressCheckoutPrompt>((event, emit) {
      emit(
        state.copyWith(
          clearExpressCheckoutConfirmation: true,
          expressOnlineReady: false,
        ),
      );
    });
    on<ClearExpressUnavailableMessage>((event, emit) {
      emit(state.copyWith(clearExpressUnavailableMessage: true));
    });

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
          shiprocketExpressSelected: _cartWantsExpress(response.data),
        ),
      );
      await _syncExpressQuote(emit);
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
      await _syncExpressQuote(emit);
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
      await _syncExpressQuote(emit);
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
      await _syncExpressQuote(emit);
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

      emit(state.copyWith(cart: fresh.data, clearAddingSuggestedProduct: true));
      await _syncExpressQuote(emit);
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

    final isExpressOpted =
        event.isExpressOpted ?? cart?.isExpressOpted ?? false;
    final isReferralApplied =
        event.isReferralApplied ?? cart?.isReferralApplied ?? false;
    final gstSelected = event.isGSTSelected ?? cart?.gstSelected ?? false;

    final selectedAddress = cart?.addresses
        .where((a) => a.isSelect)
        .firstOrNull;
    final addressId =
        event.addressId ??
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
    if (event.addressId != null) {
      body['siteId'] = (siteId != null && siteId.trim().isNotEmpty)
          ? siteId.trim()
          : '';
    } else if (siteId != null && siteId.trim().isNotEmpty) {
      body['siteId'] = siteId.trim();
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

      final siteChanged =
          event.addressId != null &&
          (newSiteId != previousSiteId || event.addressId != previousAddressId);

      final siteDiscount = fresh.data?.activeSiteOffer;
      final showOffer = siteChanged && siteDiscount != null;

      emit(
        state.copyWith(
          cart: fresh.data,
          updatingAddress: false,
          clearError: true,
          siteOfferPopup: showOffer ? siteDiscount : null,
          clearSiteOfferPopup: !showOffer,
          shiprocketExpressSelected: _cartWantsExpress(fresh.data),
        ),
      );
      await _syncExpressQuote(emit);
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
      await _syncExpressQuote(emit);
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

      ExpressQuoteModel? expressQuote;
      if (event.shiprocketExpress) {
        expressQuote = await _quoteForCheckout(
          emit,
          paymentMethod: event.paymentMethod,
          deliveryDate: event.deliveryDate,
          notes: event.notes,
          acceptUpdatedQuote: event.acceptUpdatedQuote,
          acknowledgedQuoteId: event.acknowledgedQuoteId,
        );
        if (expressQuote == null) return;
      }

      final quoteId = expressQuote?.quoteId.trim() ?? '';
      if (event.shiprocketExpress && quoteId.isEmpty) {
        emit(state.copyWith(placingOrder: false, placeOrderSuccess: false));
        return;
      }

      final body = <String, dynamic>{
        "addressId": selectedAddress.addressId,
        "paymentMethod": event.paymentMethod,
        if (siteId != null && siteId.isNotEmpty) "siteId": siteId,
        if (couponId != null) "couponId": couponId,
        if (quoteId.isNotEmpty) "deliveryMethod": "SHIPROCKET_EXPRESS",
        if (quoteId.isNotEmpty) "expressQuoteId": quoteId,
      };

      final deliveryDate = event.deliveryDate?.trim() ?? '';
      if (expressQuote == null && deliveryDate.isNotEmpty) {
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

  Future<void> _onPrepareExpressCheckout(
    PrepareShiprocketExpressCheckout event,
    Emitter<CartState> emit,
  ) async {
    emit(
      state.copyWith(
        placingOrder: true,
        placeOrderSuccess: false,
        clearError: true,
      ),
    );

    final quote = await _quoteForCheckout(
      emit,
      paymentMethod: event.paymentMethod,
      notes: event.notes,
      acceptUpdatedQuote: event.acceptUpdatedQuote,
      acknowledgedQuoteId: event.acknowledgedQuoteId,
    );
    if (quote == null || isClosed) return;

    emit(
      state.copyWith(
        placingOrder: false,
        expressOnlineReady: true,
        clearExpressCheckoutConfirmation: true,
      ),
    );
  }

  Future<ExpressQuoteModel?> _quoteForCheckout(
    Emitter<CartState> emit, {
    required String paymentMethod,
    String? deliveryDate,
    String? notes,
    required bool acceptUpdatedQuote,
    String? acknowledgedQuoteId,
  }) async {
    final cart = state.cart;
    if (cart == null) {
      emit(
        state.copyWith(
          placingOrder: false,
          errorMessage: 'Please select a delivery address',
        ),
      );
      return null;
    }

    final key = _expressContextKey(cart);
    final current = state.expressQuote;
    final acknowledgedMismatch =
        acknowledgedQuoteId != null &&
        acknowledgedQuoteId.isNotEmpty &&
        current?.quoteId != acknowledgedQuoteId;
    final stale =
        current == null ||
        !current.available ||
        current.isExpired ||
        current.contextKey != key ||
        acknowledgedMismatch;

    if (!stale) return current;

    try {
      final fresh = await repository.fetchExpressQuote(
        couponId: _checkoutCouponId(cart),
      );
      if (isClosed) return null;

      final stored = fresh.withContext(key);
      if (!stored.available || stored.isExpired) {
        _expressQuoteTimer?.cancel();
        _hideExpressQuote(emit, stopPlacingOrder: true);
        return null;
      }

      _scheduleExpressQuoteExpiry(stored.expiresAt);
      final totalsChanged =
          current == null ||
          current.payableAmount != stored.payableAmount ||
          current.deliveryCharge != stored.deliveryCharge;
      final accepted =
          acceptUpdatedQuote && acknowledgedQuoteId == stored.quoteId;

      if (totalsChanged && !accepted) {
        emit(
          state.copyWith(
            placingOrder: false,
            expressQuoteLoading: false,
            expressQuote: stored,
            shiprocketExpressSelected: true,
            expressOnlineReady: false,
            expressCheckoutConfirmation: ExpressCheckoutConfirmation(
              paymentMethod: paymentMethod,
              deliveryDate: deliveryDate,
              notes: notes,
              quoteId: stored.quoteId,
              payableAmount: stored.payableAmount,
              deliveryCharge: stored.deliveryCharge,
            ),
          ),
        );
        return null;
      }

      emit(
        state.copyWith(
          expressQuote: stored,
          expressQuoteLoading: false,
          shiprocketExpressSelected: true,
        ),
      );
      return stored;
    } catch (_) {
      if (isClosed) return null;
      _expressQuoteTimer?.cancel();
      _hideExpressQuote(emit, stopPlacingOrder: true);
      return null;
    }
  }

  Future<void> _syncExpressQuote(Emitter<CartState> emit) async {
    final cart = state.cart;
    final address = cart == null ? null : _selectedCartAddress(cart);
    final eligible = cart?.items.any((item) => item.isExpressEligible) ?? false;
    if (cart == null || cart.items.isEmpty || address == null || !eligible) {
      _expressQuoteTimer?.cancel();
      if (state.expressQuote != null ||
          state.shiprocketExpressSelected ||
          state.expressQuoteLoading ||
          state.expressQuoteUnavailable) {
        emit(
          state.copyWith(
            clearExpressQuote: true,
            expressQuoteLoading: false,
            expressQuoteUnavailable: false,
            shiprocketExpressSelected: false,
          ),
        );
      }
      return;
    }

    if (!cart.isExpressOpted) {
      _clearingUnavailableExpress = false;
    }

    final key = _expressContextKey(cart);
    final current = state.expressQuote;
    if (current != null &&
        current.available &&
        current.contextKey == key &&
        !current.isExpired) {
      _scheduleExpressQuoteExpiry(current.expiresAt);
      return;
    }

    final requestId = ++_expressQuoteSeq;
    emit(
      state.copyWith(expressQuoteLoading: true, expressQuoteUnavailable: false),
    );

    try {
      final quote = await repository.fetchExpressQuote(
        couponId: _checkoutCouponId(cart),
      );
      if (requestId != _expressQuoteSeq || isClosed) return;

      final stored = quote.withContext(key);
      if (!stored.available || stored.isExpired) {
        _expressQuoteTimer?.cancel();
        _hideExpressQuote(emit);
        return;
      }

      emit(
        state.copyWith(
          expressQuoteLoading: false,
          expressQuoteUnavailable: false,
          expressQuote: stored,
        ),
      );
      _scheduleExpressQuoteExpiry(stored.expiresAt);
    } catch (_) {
      if (requestId != _expressQuoteSeq || isClosed) return;
      _expressQuoteTimer?.cancel();
      _hideExpressQuote(emit);
    }
  }

  void _hideExpressQuote(
    Emitter<CartState> emit, {
    bool stopPlacingOrder = false,
  }) {
    final wasOpted = state.cart?.isExpressOpted ?? false;
    emit(
      state.copyWith(
        placingOrder: stopPlacingOrder ? false : state.placingOrder,
        expressQuoteLoading: false,
        expressQuoteUnavailable: true,
        clearExpressQuote: true,
        shiprocketExpressSelected: false,
      ),
    );
    if (wasOpted && !_clearingUnavailableExpress) {
      _clearingUnavailableExpress = true;
      add(const UpdateCartInstructions(isExpressOpted: false));
    }
  }

  void _scheduleExpressQuoteExpiry(DateTime? expiresAt) {
    _expressQuoteTimer?.cancel();
    if (expiresAt == null || isClosed) return;

    final delay = expiresAt.difference(DateTime.now());
    if (delay <= Duration.zero) {
      add(const RefreshExpressQuote());
      return;
    }

    _expressQuoteTimer = Timer(delay + const Duration(milliseconds: 200), () {
      if (!isClosed) add(const RefreshExpressQuote());
    });
  }

  bool _cartWantsExpress(CartDataModel? cart) {
    if (cart == null || !cart.isExpressOpted) return false;
    return cart.items.any((item) => item.isExpressEligible);
  }

  CartAddressModel? _selectedCartAddress(CartDataModel cart) {
    for (final address in cart.addresses) {
      if (address.isSelect) return address;
    }
    return null;
  }

  String _expressContextKey(CartDataModel cart) {
    final addressId = _selectedCartAddress(cart)?.addressId ?? '';
    final coupon = cart.appliedCouponId ?? '';
    final items = cart.items
        .map(
          (item) =>
              '${item.cartItemId}:${item.productId}:${item.quantity}:${item.totalAmount}',
        )
        .join(',');
    return '$addressId|$coupon|$items';
  }

  String? _checkoutCouponId(CartDataModel cart) {
    final coupon = cart.appliedCouponId?.trim() ?? '';
    return coupon.isEmpty ? null : coupon;
  }

  @override
  Future<void> close() {
    _expressQuoteTimer?.cancel();
    return super.close();
  }
}
