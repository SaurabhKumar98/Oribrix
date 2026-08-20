import 'package:equatable/equatable.dart';

abstract class ReorderHistoryEvent extends Equatable {
  const ReorderHistoryEvent();

  @override
  List<Object> get props => [];
}

class LoadReorderHistory extends ReorderHistoryEvent {
  const LoadReorderHistory();
}

class ReOrder extends ReorderHistoryEvent {
  final String orderId;
  ReOrder(this.orderId);
}

class ReOrdersLoadMore extends ReorderHistoryEvent {
  const ReOrdersLoadMore();
}
