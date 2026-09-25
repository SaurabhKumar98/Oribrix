import 'package:equatable/equatable.dart';

abstract class CartEvent extends Equatable {
  const CartEvent();

  @override
  List<Object?> get props => [];
}

class CartInitialLoaded extends CartEvent {
  const CartInitialLoaded();
}

class CartQuantityIncreased extends CartEvent {
  final String productId;

  const CartQuantityIncreased(this.productId);
}

class CartQuantityDecreased extends CartEvent {
  final String productId;

  const CartQuantityDecreased(this.productId);
}

class CartItemRemoved extends CartEvent {
  final String cartItemId;

  const CartItemRemoved(this.cartItemId);

  @override
  List<Object?> get props => [cartItemId];
}

class DeliverySlotChanged extends CartEvent {
  final int index;

  const DeliverySlotChanged(this.index);

  @override
  List<Object?> get props => [index];
}

class UpdateCartInstructions extends CartEvent {
  final String? addressId;
  final bool? isExpressOpted;
  final bool? isReferralApplied;
  final bool? isGSTSelected;

  const UpdateCartInstructions({
    this.addressId,
    this.isExpressOpted,
    this.isReferralApplied,
    this.isGSTSelected,
  });

  @override
  List<Object?> get props => [
    addressId,
    isExpressOpted,
    isReferralApplied,
    isGSTSelected,
  ];
}

class SelectExpressDelivery extends CartEvent {}

class SelectScheduledDelivery extends CartEvent {
  final DateTime date;

  SelectScheduledDelivery(this.date);
}

class ApplyCoupon extends CartEvent {
  final String appliedCouponId;

  const ApplyCoupon({required this.appliedCouponId});

  @override
  List<Object?> get props => [appliedCouponId];
}

class PlaceOrder extends CartEvent {
  final String paymentMethod;
  final DateTime? deliveryDate;
  final String? notes;

  const PlaceOrder({
    required this.paymentMethod,
    this.deliveryDate,
    this.notes,
  });
}

class ClearErrorMessage extends CartEvent {
  const ClearErrorMessage();
}

class CartSummaryRequested extends CartEvent {
  const CartSummaryRequested();
}
