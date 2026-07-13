import 'package:housizy/features/orders/domain/models/reorder_history/reorder_order_model.dart';

abstract class ReorderHistoryRepository {
  Future<List<ReorderOrderModel>> getReorderHistory();
}
