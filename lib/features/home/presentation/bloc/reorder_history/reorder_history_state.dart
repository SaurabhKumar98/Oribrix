import 'package:housizy/features/home/domain/models/reorder_history/reorder_order_model.dart';

class ReorderHistoryState {
  final List<ReorderOrderModel> orders;
  const ReorderHistoryState({this.orders = const []});
  ReorderHistoryState copyWith({List<ReorderOrderModel>? orders}) {
    return ReorderHistoryState(orders: orders ?? this.orders);
  }
}
