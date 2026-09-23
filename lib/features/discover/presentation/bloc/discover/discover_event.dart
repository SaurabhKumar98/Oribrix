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

  const DiscoverRightLoaded({required this.categoryId});

  @override
  List<Object?> get props => [categoryId];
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

class DiscoverLoadMoreRight extends DiscoverEvent {
  final String categoryId;

  const DiscoverLoadMoreRight({required this.categoryId});

  @override
  List<Object?> get props => [categoryId];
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
