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

class DiscoverProductsLoaded extends DiscoverProductsEvent {
  final String? subCategoryId;
  final String? categoryId;

  const DiscoverProductsLoaded({this.subCategoryId, this.categoryId});

  @override
  List<Object?> get props => [subCategoryId, categoryId];
}

class DiscoverSubCategorySelected extends DiscoverProductsEvent {
  final int selectedIndex;
  final String? subCategoryId;
  final String? categoryId;

  const DiscoverSubCategorySelected({
    required this.selectedIndex,
    this.subCategoryId,
    this.categoryId,
  });

  @override
  List<Object?> get props => [selectedIndex, subCategoryId, categoryId];
}

class DiscoverProductsLoadMore extends DiscoverProductsEvent {
  final String categoryId;
  final String? subCategoryId;

  const DiscoverProductsLoadMore({
    required this.categoryId,
    this.subCategoryId,
  });

  @override
  List<Object?> get props => [categoryId, subCategoryId];
}
