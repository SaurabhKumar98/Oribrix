import 'package:equatable/equatable.dart';

abstract class ProductDetailsEvent extends Equatable {
  const ProductDetailsEvent();

  @override
  List<Object?> get props => [];
}

class ProductDetailsLoaded extends ProductDetailsEvent {
  final String productId;

  const ProductDetailsLoaded(this.productId);

  @override
  List<Object?> get props => [productId];
}

class ProductAddToCartPressed extends ProductDetailsEvent {
  const ProductAddToCartPressed();
}

class ProductQuantityChanged extends ProductDetailsEvent {
  final int quantity;

  const ProductQuantityChanged({required this.quantity});

  @override
  List<Object?> get props => [quantity];
}

class ProductCartUpdated extends ProductDetailsEvent {
  final int cartCount;
  final int itemCount;

  const ProductCartUpdated({required this.cartCount, required this.itemCount});

  @override
  List<Object?> get props => [cartCount, itemCount];
}

class ProductImageChanged extends ProductDetailsEvent {
  final int index;

  const ProductImageChanged({required this.index});

  @override
  List<Object?> get props => [index];
}

class ProductTabChanged extends ProductDetailsEvent {
  final int index;

  const ProductTabChanged({required this.index});

  @override
  List<Object?> get props => [index];
}

class ProductReviewsLoaded extends ProductDetailsEvent {
  final String productId;

  const ProductReviewsLoaded({required this.productId});

  @override
  List<Object?> get props => [productId];
}

class ProductReviewsLoadMore extends ProductDetailsEvent {
  final String productId;

  const ProductReviewsLoadMore({required this.productId});

  @override
  List<Object?> get props => [productId];
}

class BrandWiseProductsInitialLoaded extends ProductDetailsEvent {
  final String brandId;

  const BrandWiseProductsInitialLoaded({required this.brandId});

  @override
  List<Object?> get props => [brandId];
}

class BrandWiseProductsLoadMore extends ProductDetailsEvent {
  final String brandId;
  const BrandWiseProductsLoadMore({required this.brandId});

  @override
  List<Object?> get props => [brandId];
}

class ProductBrandWiseSearchChanged extends ProductDetailsEvent {
  final String query;
  final String brandId;

  const ProductBrandWiseSearchChanged({
    required this.brandId,
    required this.query,
  });

  @override
  List<Object?> get props => [query, brandId];
}
