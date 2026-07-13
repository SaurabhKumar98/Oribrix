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
  final int id;

  const CartQuantityIncreased(this.id);

  @override
  List<Object?> get props => [id];
}

class CartQuantityDecreased extends CartEvent {
  final int id;

  const CartQuantityDecreased(this.id);

  @override
  List<Object?> get props => [id];
}

class DeliverySlotChanged extends CartEvent {
  final int index;

  const DeliverySlotChanged(this.index);

  @override
  List<Object?> get props => [index];
}
