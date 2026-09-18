import 'package:equatable/equatable.dart';
import 'package:housizy/features/cart/domain/models/cart_response_model.dart';
import 'package:housizy/features/cart/domain/models/cart_summary_model.dart';

class CartState extends Equatable {
  final bool loading;
  final String? updatingCartItemId;
  final String? removingCartItemId;

  final CartDataModel? cart;
  final CartSummaryModel? cartSummary;
  final String? errorMessage;

  final bool updatingAddress;

  final bool isExpressDelivery;
  final DateTime? selectedDeliveryDate;

  final bool applyingCoupon;

  final bool placingOrder;
  final bool placeOrderSuccess;
  final String? placeOrderMessage;
  CartState({
    this.loading = false,
    this.updatingCartItemId,
    this.removingCartItemId,
    this.cart,
    this.cartSummary,
    this.errorMessage,
    this.updatingAddress = false,
    this.isExpressDelivery = true,

    this.applyingCoupon = false,

    this.placingOrder = false,
    this.placeOrderSuccess = false,
    this.placeOrderMessage,
    DateTime? selectedDeliveryDate,
  }) : selectedDeliveryDate = selectedDeliveryDate ?? DateTime.now();

  CartState copyWith({
    bool? loading,

    String? updatingCartItemId,
    bool clearUpdatingCartItem = false,

    String? removingCartItemId,
    bool clearRemovingCartItem = false,

    CartDataModel? cart,
    CartSummaryModel? cartSummary,

    String? errorMessage,
    bool clearError = false,

    bool? updatingAddress,

    bool? isExpressDelivery,
    DateTime? selectedDeliveryDate,

    bool? applyingCoupon,

    bool? placingOrder,
    bool? placeOrderSuccess,
    String? placeOrderMessage,
  }) {
    return CartState(
      loading: loading ?? this.loading,

      updatingCartItemId: clearUpdatingCartItem
          ? null
          : updatingCartItemId ?? this.updatingCartItemId,

      removingCartItemId: clearRemovingCartItem
          ? null
          : removingCartItemId ?? this.removingCartItemId,

      cart: cart ?? this.cart,

      cartSummary: cartSummary ?? this.cartSummary,

      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,

      updatingAddress: updatingAddress ?? this.updatingAddress,

      isExpressDelivery: isExpressDelivery ?? this.isExpressDelivery,

      selectedDeliveryDate: selectedDeliveryDate ?? this.selectedDeliveryDate,

      applyingCoupon: applyingCoupon ?? this.applyingCoupon,

      placingOrder: placingOrder ?? this.placingOrder,

      placeOrderSuccess: placeOrderSuccess ?? this.placeOrderSuccess,

      placeOrderMessage: placeOrderMessage ?? this.placeOrderMessage,
    );
  }

  @override
  List<Object?> get props => [
    loading,
    updatingCartItemId,
    removingCartItemId,
    cart,
    cartSummary,
    errorMessage,
    updatingAddress,
    isExpressDelivery,
    selectedDeliveryDate,

    applyingCoupon,

    placingOrder,
    placeOrderSuccess,
    placeOrderMessage,
  ];
}
