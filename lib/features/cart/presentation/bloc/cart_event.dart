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
  final String cartItemId;

  const CartQuantityIncreased(this.cartItemId);
}

class CartQuantityDecreased extends CartEvent {
  final String cartItemId;

  const CartQuantityDecreased(this.cartItemId);
}

class DeliverySlotChanged extends CartEvent {
  final int index;

  const DeliverySlotChanged(this.index);

  @override
  List<Object?> get props => [index];
}
