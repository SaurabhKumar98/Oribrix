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

class DiscoverSearchChanged extends DiscoverEvent {
  final String query;

  const DiscoverSearchChanged(this.query);

  @override
  List<Object?> get props => [query];
}

class DiscoverLoadMore extends DiscoverEvent {
  const DiscoverLoadMore();
}
