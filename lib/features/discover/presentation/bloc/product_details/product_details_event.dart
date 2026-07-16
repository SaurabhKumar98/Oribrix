import 'package:equatable/equatable.dart';

abstract class ProductDetailsEvent extends Equatable {
  const ProductDetailsEvent();
  @override
  List<Object?> get props => [];
}

class ProductDetailsLoaded extends ProductDetailsEvent {
  final String productName;
  const ProductDetailsLoaded(this.productName);
  @override
  List<Object?> get props => [productName];
}

class ProductAddToCartPressed extends ProductDetailsEvent {
  const ProductAddToCartPressed();
}

class ProductQuantityChanged extends ProductDetailsEvent {
  final int quantity;
  const ProductQuantityChanged(this.quantity);
  @override
  List<Object?> get props => [quantity];
}

class ProductImageChanged extends ProductDetailsEvent {
  final int index;
  const ProductImageChanged(this.index);
  @override
  List<Object?> get props => [index];
}

class ProductTabChanged extends ProductDetailsEvent {
  final int index;
  const ProductTabChanged(this.index);
  @override
  List<Object?> get props => [index];
}
