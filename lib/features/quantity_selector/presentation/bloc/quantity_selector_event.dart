import 'package:equatable/equatable.dart';

sealed class QuantitySelectorEvent extends Equatable {
  const QuantitySelectorEvent();

  @override
  List<Object?> get props => [];
}

class QuantityInitialized extends QuantitySelectorEvent {
  final String productId;
  final int quantity;

  const QuantityInitialized({required this.productId, required this.quantity});

  @override
  List<Object?> get props => [productId, quantity];
}

class QuantityAddPressed extends QuantitySelectorEvent {
  final String productId;

  const QuantityAddPressed({required this.productId});

  @override
  List<Object?> get props => [productId];
}

class QuantityIncrementPressed extends QuantitySelectorEvent {
  final String productId;
  final int currentQuantity;

  const QuantityIncrementPressed({
    required this.productId,
    required this.currentQuantity,
  });

  @override
  List<Object?> get props => [productId, currentQuantity];
}

class QuantityDecrementPressed extends QuantitySelectorEvent {
  final String productId;
  final int currentQuantity;

  const QuantityDecrementPressed({
    required this.productId,
    required this.currentQuantity,
  });

  @override
  List<Object?> get props => [productId, currentQuantity];
}

class QuantityChanged extends QuantitySelectorEvent {
  final String productId;
  final int quantity;

  const QuantityChanged({required this.productId, required this.quantity});

  @override
  List<Object?> get props => [productId, quantity];
}
