import 'package:equatable/equatable.dart';

abstract class OrdersEvent extends Equatable {
  const OrdersEvent();

  @override
  List<Object?> get props => [];
}

class OrdersInitialLoaded extends OrdersEvent {
  const OrdersInitialLoaded();
}

class OrdersTabChanged extends OrdersEvent {
  final int index;

  const OrdersTabChanged(this.index);

  @override
  List<Object?> get props => [index];
}
