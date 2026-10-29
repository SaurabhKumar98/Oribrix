import 'package:equatable/equatable.dart';

abstract class DiscoverProductsEvent extends Equatable {
  const DiscoverProductsEvent();

  @override
  List<Object?> get props => [];
}

class DiscoverSubCategoriesLoaded extends DiscoverProductsEvent {
  final String categoryId;

  const DiscoverSubCategoriesLoaded(this.categoryId);

  @override
  List<Object?> get props => [categoryId];
}

class DiscoverSubCategoriesLoadMore extends DiscoverProductsEvent {
  final String categoryId;

  const DiscoverSubCategoriesLoadMore(this.categoryId);

  @override
  List<Object?> get props => [categoryId];
}

class DiscoverProductsLoaded extends DiscoverProductsEvent {
  final String? subCategoryId;
  final String? categoryId;
  final List<String>? brands;
  final int? minPrice;
  final int? maxPrice;
  final int? rating;
  final bool? expressDelivery;
  final String? sortBy;

  const DiscoverProductsLoaded({
    this.subCategoryId,
    this.categoryId,
    this.brands,
    this.minPrice,
    this.maxPrice,
    this.rating,
    this.expressDelivery,
    this.sortBy,
  });

  @override
  List<Object?> get props => [
    subCategoryId,
    categoryId,
    brands,
    minPrice,
    maxPrice,
    rating,
    expressDelivery,
    sortBy,
  ];
}

class DiscoverSubCategorySelected extends DiscoverProductsEvent {
  final int selectedIndex;
  final String? subCategoryId;
  final String? categoryId;
  final List<String>? brands;
  final int? minPrice;
  final int? maxPrice;
  final int? rating;
  final bool? expressDelivery;
  final String? sortBy;

  const DiscoverSubCategorySelected({
    required this.selectedIndex,
    this.subCategoryId,
    this.categoryId,
    this.brands,
    this.minPrice,
    this.maxPrice,
    this.rating,
    this.expressDelivery,
    this.sortBy,
  });

  @override
  List<Object?> get props => [
    selectedIndex,
    subCategoryId,
    categoryId,
    brands,
    minPrice,
    maxPrice,
    rating,
    expressDelivery,
    sortBy,
  ];
}

class DiscoverProductsLoadMore extends DiscoverProductsEvent {
  final String categoryId;
  final String? subCategoryId;
  final List<String>? brands;
  final int? minPrice;
  final int? maxPrice;
  final int? rating;
  final bool? expressDelivery;
  final String? sortBy;

  const DiscoverProductsLoadMore({
    required this.categoryId,
    this.subCategoryId,
    this.brands,
    this.minPrice,
    this.maxPrice,
    this.rating,
    this.expressDelivery,
    this.sortBy,
  });

  @override
  List<Object?> get props => [
    categoryId,
    subCategoryId,
    brands,
    minPrice,
    maxPrice,
    rating,
    expressDelivery,
    sortBy,
  ];
}

class DiscoverProductItemCountUpdated extends DiscoverProductsEvent {
  final String productId;
  final int itemCount;

  const DiscoverProductItemCountUpdated({
    required this.productId,
    required this.itemCount,
  });

  @override
  List<Object?> get props => [productId, itemCount];
}