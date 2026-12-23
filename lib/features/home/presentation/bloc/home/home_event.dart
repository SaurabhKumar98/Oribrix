import 'package:equatable/equatable.dart';

abstract class HomeEvent extends Equatable {
  const HomeEvent();

  @override
  List<Object?> get props => [];
}

class HomeInitialLoaded extends HomeEvent {
  const HomeInitialLoaded();
}

class HomeRefreshed extends HomeEvent {
  const HomeRefreshed();
}

class HomeRmcLoadMore extends HomeEvent {
  const HomeRmcLoadMore();
}

class HomeFeedLoadMore extends HomeEvent {
  const HomeFeedLoadMore();
}

/// Re-merge live cart quantities onto home product cards (no full home reload).
class HomeCartQuantitiesSynced extends HomeEvent {
  const HomeCartQuantitiesSynced();
}

class HomeMessagesCleared extends HomeEvent {
  const HomeMessagesCleared();
}

class HomeCategorySelected extends HomeEvent {
  final String categoryId;

  const HomeCategorySelected(this.categoryId);

  @override
  List<Object?> get props => [categoryId];
}

class TrendingProductSelected extends HomeEvent {
  final String vendorProductId;

  const TrendingProductSelected(this.vendorProductId);

  @override
  List<Object?> get props => [vendorProductId];
}

class BestSellersInitialLoaded extends HomeEvent {
  const BestSellersInitialLoaded();
}

class BestSellersLoadMore extends HomeEvent {
  const BestSellersLoadMore();
}

class BroadCastInitialLoaded extends HomeEvent {
  const BroadCastInitialLoaded();
}

class HomeCategoryWiseProductsLoaded extends HomeEvent {
  const HomeCategoryWiseProductsLoaded();
}

class HomeCategoryWiseProductsLoadMore extends HomeEvent {
  const HomeCategoryWiseProductsLoadMore();
}

class HomeProductItemCountUpdated extends HomeEvent {
  final String productId;
  final int itemCount;

  const HomeProductItemCountUpdated({
    required this.productId,
    required this.itemCount,
  });

  @override
  List<Object?> get props => [productId, itemCount];
}

class BestSellerItemCountUpdated extends HomeEvent {
  final String productId;
  final int itemCount;

  const BestSellerItemCountUpdated({
    required this.productId,
    required this.itemCount,
  });

  @override
  List<Object?> get props => [productId, itemCount];
}
class HomeTrendingLoadMore extends HomeEvent {
  const HomeTrendingLoadMore();
}

class HomeCategoriesLoadMore extends HomeEvent {
  const HomeCategoriesLoadMore();
}
