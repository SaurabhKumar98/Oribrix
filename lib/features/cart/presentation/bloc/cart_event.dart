import 'package:equatable/equatable.dart';

abstract class CartEvent extends Equatable {
  const CartEvent();

  @override
  List<Object?> get props => [];
}

class CartInitialLoaded extends CartEvent {
  final String? rfqId;

  const CartInitialLoaded({this.rfqId});

  @override
  List<Object?> get props => [rfqId];
}

class CartQuantityIncreased extends CartEvent {
  final String productId;

  const CartQuantityIncreased(this.productId);

  @override
  List<Object?> get props => [productId];
}

class CartQuantityDecreased extends CartEvent {
  final String productId;

  const CartQuantityDecreased(this.productId);

  @override
  List<Object?> get props => [productId];
}

class CartItemRemoved extends CartEvent {
  final String cartItemId;

  const CartItemRemoved(this.cartItemId);

  @override
  List<Object?> get props => [cartItemId];
}

class CartSuggestedProductAdded extends CartEvent {
  final String productId;
  final int quantity;

  const CartSuggestedProductAdded({
    required this.productId,
    required this.quantity,
  });

  @override
  List<Object?> get props => [productId, quantity];
}

class DeliverySlotChanged extends CartEvent {
  final int index;

  const DeliverySlotChanged(this.index);

  @override
  List<Object?> get props => [index];
}

class UpdateCartInstructions extends CartEvent {
  final String? addressId;
  final String? siteId;
  final bool? isExpressOpted;
  final bool? isReferralApplied;
  final bool? isGSTSelected;
  final String? appliedCouponId;
  final bool clearAppliedCoupon;

  const UpdateCartInstructions({
    this.addressId,
    this.siteId,
    this.isExpressOpted,
    this.isReferralApplied,
    this.isGSTSelected,
    this.appliedCouponId,
    this.clearAppliedCoupon = false,
  });

  @override
  List<Object?> get props => [
    addressId,
    siteId,
    isExpressOpted,
    isReferralApplied,
    isGSTSelected,
    appliedCouponId,
    clearAppliedCoupon,
  ];
}

class ClearSiteOfferPopup extends CartEvent {
  const ClearSiteOfferPopup();
}

class SelectExpressDelivery extends CartEvent {}

class SelectScheduledDelivery extends CartEvent {
  final DateTime date;

  SelectScheduledDelivery(this.date);

  @override
  List<Object?> get props => [date];
}

class ApplyCoupon extends CartEvent {
  final String appliedCouponId;

  const ApplyCoupon({required this.appliedCouponId});

  @override
  List<Object?> get props => [appliedCouponId];
}

class RemoveCoupon extends CartEvent {
  const RemoveCoupon();
}

class PlaceOrder extends CartEvent {
  final String paymentMethod;
  final String? deliveryDate;
  final String? notes;
  final bool shiprocketExpress;
  final bool acceptUpdatedQuote;
  final String? acknowledgedQuoteId;

  const PlaceOrder({
    required this.paymentMethod,
    this.deliveryDate,
    this.notes,
    this.shiprocketExpress = false,
    this.acceptUpdatedQuote = false,
    this.acknowledgedQuoteId,
  });

  @override
  List<Object?> get props => [
    paymentMethod,
    deliveryDate,
    notes,
    shiprocketExpress,
    acceptUpdatedQuote,
    acknowledgedQuoteId,
  ];
}

class PrepareShiprocketExpressCheckout extends CartEvent {
  final String paymentMethod;
  final String? notes;
  final bool acceptUpdatedQuote;
  final String? acknowledgedQuoteId;

  const PrepareShiprocketExpressCheckout({
    required this.paymentMethod,
    this.notes,
    this.acceptUpdatedQuote = false,
    this.acknowledgedQuoteId,
  });

  @override
  List<Object?> get props => [
    paymentMethod,
    notes,
    acceptUpdatedQuote,
    acknowledgedQuoteId,
  ];
}

class SelectShiprocketExpress extends CartEvent {
  const SelectShiprocketExpress();
}

class ClearShiprocketExpress extends CartEvent {
  const ClearShiprocketExpress();
}

class RefreshExpressQuote extends CartEvent {
  const RefreshExpressQuote();
}

class ClearExpressCheckoutPrompt extends CartEvent {
  const ClearExpressCheckoutPrompt();
}

class ClearExpressUnavailableMessage extends CartEvent {
  const ClearExpressUnavailableMessage();
}

class ClearErrorMessage extends CartEvent {
  const ClearErrorMessage();
}

class CartSummaryRequested extends CartEvent {
  const CartSummaryRequested();
}
