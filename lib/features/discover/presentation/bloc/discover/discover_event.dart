import 'package:equatable/equatable.dart';

abstract class DiscoverEvent extends Equatable {
  const DiscoverEvent();

  @override
  List<Object?> get props => [];
}

class DiscoverInitialLoaded extends DiscoverEvent {
  const DiscoverInitialLoaded();
}

class DiscoverCategorySelected extends DiscoverEvent {
  final int index;

  const DiscoverCategorySelected(this.index);

  @override
  List<Object?> get props => [index];
}

class DiscoverRightLoaded extends DiscoverEvent {
  final String categoryId;
  final List<String>? brands;
  final int? minPrice;
  final int? maxPrice;
  final int? rating;
  final bool? expressDelivery;
  final String? search;
  final String? sortBy;

  const DiscoverRightLoaded({
    required this.categoryId,
    this.brands,
    this.minPrice,
    this.maxPrice,
    this.rating,
    this.expressDelivery,
    this.search,
    this.sortBy,
  });

  @override
  List<Object?> get props => [
    categoryId,
    brands,
    minPrice,
    maxPrice,
    rating,
    expressDelivery,
    search,
    sortBy,
  ];
}

class DiscoverLoadMoreRight extends DiscoverEvent {
  final String categoryId;
  final List<String>? brands;
  final int? minPrice;
  final int? maxPrice;
  final int? rating;
  final bool? expressDelivery;
  final String? search;
  final String? sortBy;

  const DiscoverLoadMoreRight({
    required this.categoryId,
    this.brands,
    this.minPrice,
    this.maxPrice,
    this.rating,
    this.expressDelivery,
    this.search,
    this.sortBy,
  });

  @override
  List<Object?> get props => [
    categoryId,
    brands,
    minPrice,
    maxPrice,
    rating,
    expressDelivery,
    search,
    sortBy,
  ];
}

class DiscoverRightItemSelected extends DiscoverEvent {
  final int index;

  const DiscoverRightItemSelected(this.index);

  @override
  List<Object?> get props => [index];
}

class DiscoverSearchChanged extends DiscoverEvent {
  final String query;

  const DiscoverSearchChanged(this.query);

  @override
  List<Object?> get props => [query];
}

class DiscoverLoadMoreLeft extends DiscoverEvent {
  const DiscoverLoadMoreLeft();
}

class DiscoverRightItemCountUpdated extends DiscoverEvent {
  final String productId;
  final int itemCount;

  const DiscoverRightItemCountUpdated({
    required this.productId,
    required this.itemCount,
  });

  @override
  List<Object?> get props => [productId, itemCount];
}
