import 'package:equatable/equatable.dart';
import 'package:housizy/features/cart/domain/models/cart_response_model.dart';
import 'package:housizy/features/cart/domain/models/cart_summary_model.dart';
import 'package:housizy/features/cart/domain/models/express_quote_model.dart';

class CartState extends Equatable {
  final bool loading;
  final String? updatingCartItemId;
  final String? removingCartItemId;
  final String? addingSuggestedProductId;

  final CartDataModel? cart;
  final CartSummaryModel? cartSummary;
  final String? errorMessage;

  final bool updatingAddress;

  final bool isExpressDelivery;
  final DateTime? selectedDeliveryDate;

  final bool applyingCoupon;

  /// Coupon currently being applied/removed — only that button shows loading.
  final String? applyingCouponId;

  final bool placingOrder;
  final bool placeOrderSuccess;
  final String? placeOrderMessage;

  final SiteDiscountModel? siteOfferPopup;
  final String quotationRfqId;

  final ExpressQuoteModel? expressQuote;
  final bool expressQuoteLoading;
  final bool expressQuoteUnavailable;
  final String? expressUnavailableMessage;
  final bool shiprocketExpressSelected;
  final ExpressCheckoutConfirmation? expressCheckoutConfirmation;
  final bool expressOnlineReady;

  CartState({
    this.loading = false,
    this.updatingCartItemId,
    this.removingCartItemId,
    this.addingSuggestedProductId,
    this.cart,
    this.cartSummary,
    this.errorMessage,
    this.updatingAddress = false,
    this.isExpressDelivery = true,
    this.applyingCoupon = false,
    this.applyingCouponId,
    this.placingOrder = false,
    this.placeOrderSuccess = false,
    this.placeOrderMessage,
    this.siteOfferPopup,
    this.quotationRfqId = '',
    this.expressQuote,
    this.expressQuoteLoading = false,
    this.expressQuoteUnavailable = false,
    this.expressUnavailableMessage,
    this.shiprocketExpressSelected = false,
    this.expressCheckoutConfirmation,
    this.expressOnlineReady = false,
    DateTime? selectedDeliveryDate,
  }) : selectedDeliveryDate = selectedDeliveryDate ?? DateTime.now();

  CartState copyWith({
    bool? loading,

    String? updatingCartItemId,
    bool clearUpdatingCartItem = false,

    String? removingCartItemId,
    bool clearRemovingCartItem = false,

    String? addingSuggestedProductId,
    bool clearAddingSuggestedProduct = false,

    CartDataModel? cart,
    CartSummaryModel? cartSummary,

    String? errorMessage,
    bool clearError = false,

    bool? updatingAddress,

    bool? isExpressDelivery,
    DateTime? selectedDeliveryDate,

    bool? applyingCoupon,
    String? applyingCouponId,
    bool clearApplyingCouponId = false,

    bool? placingOrder,
    bool? placeOrderSuccess,
    String? placeOrderMessage,

    SiteDiscountModel? siteOfferPopup,
    bool clearSiteOfferPopup = false,
    String? quotationRfqId,
    ExpressQuoteModel? expressQuote,
    bool clearExpressQuote = false,
    bool? expressQuoteLoading,
    bool? expressQuoteUnavailable,
    String? expressUnavailableMessage,
    bool clearExpressUnavailableMessage = false,
    bool? shiprocketExpressSelected,
    ExpressCheckoutConfirmation? expressCheckoutConfirmation,
    bool clearExpressCheckoutConfirmation = false,
    bool? expressOnlineReady,
  }) {
    return CartState(
      loading: loading ?? this.loading,
      updatingCartItemId: clearUpdatingCartItem
          ? null
          : updatingCartItemId ?? this.updatingCartItemId,
      removingCartItemId: clearRemovingCartItem
          ? null
          : removingCartItemId ?? this.removingCartItemId,
      addingSuggestedProductId: clearAddingSuggestedProduct
          ? null
          : addingSuggestedProductId ?? this.addingSuggestedProductId,
      cart: cart ?? this.cart,
      cartSummary: cartSummary ?? this.cartSummary,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
      updatingAddress: updatingAddress ?? this.updatingAddress,
      isExpressDelivery: isExpressDelivery ?? this.isExpressDelivery,
      selectedDeliveryDate: selectedDeliveryDate ?? this.selectedDeliveryDate,
      applyingCoupon: applyingCoupon ?? this.applyingCoupon,
      applyingCouponId: clearApplyingCouponId
          ? null
          : applyingCouponId ?? this.applyingCouponId,
      placingOrder: placingOrder ?? this.placingOrder,
      placeOrderSuccess: placeOrderSuccess ?? this.placeOrderSuccess,
      placeOrderMessage: placeOrderMessage ?? this.placeOrderMessage,
      siteOfferPopup: clearSiteOfferPopup
          ? null
          : siteOfferPopup ?? this.siteOfferPopup,
      quotationRfqId: quotationRfqId ?? this.quotationRfqId,
      expressQuote: clearExpressQuote
          ? null
          : expressQuote ?? this.expressQuote,
      expressQuoteLoading: expressQuoteLoading ?? this.expressQuoteLoading,
      expressQuoteUnavailable:
          expressQuoteUnavailable ?? this.expressQuoteUnavailable,
      expressUnavailableMessage: clearExpressUnavailableMessage
          ? null
          : expressUnavailableMessage ?? this.expressUnavailableMessage,
      shiprocketExpressSelected:
          shiprocketExpressSelected ?? this.shiprocketExpressSelected,
      expressCheckoutConfirmation: clearExpressCheckoutConfirmation
          ? null
          : expressCheckoutConfirmation ?? this.expressCheckoutConfirmation,
      expressOnlineReady: expressOnlineReady ?? this.expressOnlineReady,
    );
  }

  @override
  List<Object?> get props => [
    loading,
    updatingCartItemId,
    removingCartItemId,
    addingSuggestedProductId,
    cart,
    cartSummary,
    errorMessage,
    updatingAddress,
    isExpressDelivery,
    selectedDeliveryDate,
    applyingCoupon,
    applyingCouponId,
    placingOrder,
    placeOrderSuccess,
    placeOrderMessage,
    quotationRfqId,
    siteOfferPopup,
    expressQuote,
    expressQuoteLoading,
    expressQuoteUnavailable,
    expressUnavailableMessage,
    shiprocketExpressSelected,
    expressCheckoutConfirmation,
    expressOnlineReady,
  ];
}
