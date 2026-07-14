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

  const DiscoverProductsLoaded({
    this.subCategoryId,
  });

  @override
  List<Object?> get props => [subCategoryId];
}

class DiscoverSubCategorySelected extends DiscoverProductsEvent {
  final int selectedIndex;
  final String? subCategoryId;

  const DiscoverSubCategorySelected({
    required this.selectedIndex,
    this.subCategoryId,
  });

  @override
  List<Object?> get props => [
        selectedIndex,
        subCategoryId,
      ];
}