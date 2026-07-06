import 'package:equatable/equatable.dart';

abstract class DiscoverProductsEvent extends Equatable {
  const DiscoverProductsEvent();

  @override
  List<Object?> get props => [];
}

class DiscoverProductsLoaded extends DiscoverProductsEvent {
  final String category;

  const DiscoverProductsLoaded(this.category);

  @override
  List<Object?> get props => [category];
}
